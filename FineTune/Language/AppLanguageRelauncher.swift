import AppKit

@MainActor
struct AppLanguageRelauncher {
    let startHelper: () throws -> Void
    let terminate: () -> Void

    init(startHelper: @escaping () throws -> Void, terminate: @escaping () -> Void) {
        self.startHelper = startHelper
        self.terminate = terminate
    }

    init(bundle: Bundle = .main) {
        startHelper = {
            guard let helper = bundle.url(forResource: "LanguageRelaunch", withExtension: "sh"),
                  FileManager.default.isReadableFile(atPath: helper.path),
                  bundle.bundleURL.pathExtension == "app" else {
                throw CocoaError(.fileNoSuchFile)
            }
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/bin/sh")
            process.arguments = [helper.path, String(ProcessInfo.processInfo.processIdentifier), bundle.bundleURL.path]
            process.standardInput = FileHandle.nullDevice
            process.standardOutput = FileHandle.nullDevice
            process.standardError = FileHandle.nullDevice
            try process.run()
        }
        terminate = { NSApplication.shared.terminate(nil) }
    }

    func restart() throws {
        // A missing/unlaunchable helper must leave audio and the current app running.
        try startHelper()
        terminate()
    }
}
