import Foundation
import Testing
@testable import FineTune

struct UpdateManagerTests {
    @Test func projectAndDownloadsUseTheResolvedRepository() throws {
        let data = Data(#"{"id":1488402278,"html_url":"https://github.com/example/FineTune"}"#.utf8)
        let project = try UpdateManager.repositoryPage(from: data, releases: false)
        let releases = try UpdateManager.repositoryPage(from: data, releases: true)
        #expect(project.absoluteString == "https://github.com/example/FineTune")
        #expect(releases.absoluteString == "https://github.com/example/FineTune/releases")
    }

    @Test(arguments: [
        #"{"id":1,"html_url":"https://github.com/example/FineTune"}"#,
        #"{"id":1488402278,"html_url":"https://example.org/example/FineTune"}"#
    ])
    func rejectsAResponseForAnotherDestination(_ response: String) {
        #expect(throws: URLError.self) {
            try UpdateManager.repositoryPage(from: Data(response.utf8), releases: true)
        }
    }
}
