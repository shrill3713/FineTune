import copy
import hashlib
import json
from pathlib import Path
import sys
import tempfile
import unittest

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'scripts'))
from publish_release_notes import publish_new_release, validate_assets
from check_docs_translations import Repository
from render_release_notes import render

class FakeGitHub:
    def __init__(self,doc,assets):
        self.doc=doc;self.events=[];self.corrupt_draft=False
        self.sources={doc['tag']:doc['binarySource'],doc['assetSourceTag']:doc['binarySource']}
        self.releases={doc['assetSourceTag']:{'assets':assets,'body':'Original preview notes',
            'tagName':doc['assetSourceTag'],'isDraft':False,'isPrerelease':True,'name':'Preview', 'url':'https://example.com/preview'}}
    def release(self,tag):return copy.deepcopy(self.releases[tag])
    def tag_source(self,tag):return self.sources[tag]
    def require_absent(self,tag):
        if tag in self.releases:raise ValueError('Release already exists')
    def create_draft(self,doc,notes):
        self.events.append('create')
        self.releases[doc['tag']]={'assets':[],'body':notes.read_text(),'tagName':doc['tag'],
            'isDraft':True,'isPrerelease':False,'name':doc['title'],'url':'https://example.com/stable'}
    def upload(self,tag,paths):
        self.events.append('upload')
        self.releases[tag]['assets']=asset_metadata(paths)
        if self.corrupt_draft:self.releases[tag]['body']='Incomplete notes'
    def publish(self,tag,latest):
        self.events.append('publish');self.releases[tag]['isDraft']=False
    def latest(self):return self.doc['tag']


def asset_metadata(paths):
    return [{'name':p.name,'size':p.stat().st_size,'digest':'sha256:'+hashlib.sha256(p.read_bytes()).hexdigest(),
             'apiUrl':'https://api.example.com/assets/'+p.name} for p in paths]


class ReleasePublicationTests(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory();self.directory=Path(self.temp.name)
        self.doc={'tag':'v1.9.1-scroll','assetSourceTag':'v1.9.1-scroll-preview.14','title':'FineTune Scroll 1.9.1','binarySource':'d'*40}
        name='FineTune-Scroll-1.9.1-preview.14-universal.dmg'
        data=b'original signed download fixture'
        digest=hashlib.sha256(data).hexdigest()
        (self.directory/name).write_bytes(data)
        self.manifest={'asset':name,'sha256':digest,'sourceCommit':'d'*40,'sourceDirty':False,
                       'signed':True,'notarized':False,'architecture':'universal'}
        (self.directory/'manifest.json').write_text(json.dumps(self.manifest))
        (self.directory/'SHA256SUMS.txt').write_text(digest+'  '+name+'\n')
        self.paths=sorted(self.directory.iterdir())
        self.github=FakeGitHub(self.doc,asset_metadata(self.paths))
    def tearDown(self):self.temp.cleanup()
    def publish(self,body='Complete multilingual notes'):
        return publish_new_release(self.github,self.doc,body,self.directory,latest=True)
    def update_reference(self):
        self.github.releases[self.doc['assetSourceTag']]['assets']=asset_metadata(self.paths)

    def test_original_assets_pass(self):
        self.assertEqual(len(validate_assets(self.doc,self.directory,self.github.release(self.doc['assetSourceTag'])['assets'])),3)
    def test_altered_download_rejected_before_remote_mutation(self):
        (self.directory/self.manifest['asset']).write_bytes(b'changed download')
        with self.assertRaisesRegex(ValueError,'original published bytes'):self.publish()
        self.assertEqual(self.github.events,[])
    def test_missing_asset_rejected_before_remote_mutation(self):
        (self.directory/'SHA256SUMS.txt').unlink()
        with self.assertRaisesRegex(ValueError,'exactly'):self.publish()
        self.assertEqual(self.github.events,[])
    def test_wrong_manifest_source_rejected_before_remote_mutation(self):
        self.manifest['sourceCommit']='a'*40
        (self.directory/'manifest.json').write_text(json.dumps(self.manifest));self.update_reference()
        with self.assertRaisesRegex(ValueError,'exact clean binary source'):self.publish()
        self.assertEqual(self.github.events,[])
    def test_wrong_tag_source_rejected_before_remote_mutation(self):
        self.github.sources[self.doc['tag']]='a'*40
        with self.assertRaisesRegex(ValueError,'exact binary source'):self.publish()
        self.assertEqual(self.github.events,[])
    def test_existing_release_is_not_overwritten(self):
        self.github.releases[self.doc['tag']]=self.github.release(self.doc['assetSourceTag'])
        with self.assertRaisesRegex(ValueError,'already exists'):self.publish()
        self.assertEqual(self.github.events,[])
    def test_incomplete_draft_is_never_published(self):
        self.github.corrupt_draft=True
        with self.assertRaisesRegex(ValueError,'Draft verification failed'):self.publish()
        self.assertEqual(self.github.events,['create','upload'])
        self.assertTrue(self.github.release(self.doc['tag'])['isDraft'])
    def test_all_languages_and_assets_publish_together_preserving_preview(self):
        original=self.github.release(self.doc['assetSourceTag'])
        body=render(Repository(ROOT),'1.9.1-scroll')
        self.assertEqual(body.count('name="notes-languages"'),6)
        self.assertNotIn('runner allocation',body)
        self.assertEqual(self.publish(body),'https://example.com/stable')
        self.assertEqual(self.github.events,['create','upload','publish'])
        self.assertEqual(self.github.release(self.doc['tag'])['body'],body)
        self.assertEqual(self.github.release(self.doc['assetSourceTag']),original)

if __name__=='__main__':unittest.main()
