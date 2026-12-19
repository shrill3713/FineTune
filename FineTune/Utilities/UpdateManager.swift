import AppKit
import Combine

/// Resolve the project on demand so the app can open GitHub without embedding an account name.
@MainActor
final class UpdateManager: NSObject, ObservableObject {
    nonisolated private static let repositoryID = 1_488_402_278
    @Published private(set) var isOpeningGitHub = false

    func openGitHubPage(releases: Bool) {
        guard !isOpeningGitHub else { return }
        isOpeningGitHub = true
        Task {
            defer { isOpeningGitHub = false }
            do {
                let api = URL(string: "https://api.github.com/repositories/\(Self.repositoryID)")!
                let (data, response) = try await URLSession.shared.data(for: URLRequest(url: api, timeoutInterval: 15))
                guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                    throw URLError(.badServerResponse)
                }
                let destination = try Self.repositoryPage(from: data, releases: releases)
                guard NSWorkspace.shared.open(destination) else { throw URLError(.cannotOpenFile) }
            } catch {
                NSApp.presentError(error)
            }
        }
    }

    nonisolated static func repositoryPage(from data: Data, releases: Bool) throws -> URL {
        struct Repository: Decodable {
            let id: Int
            let html_url: URL
        }
        let repository = try JSONDecoder().decode(Repository.self, from: data)
        let url = repository.html_url
        guard repository.id == repositoryID, url.scheme == "https", url.host == "github.com",
              url.port == nil, url.user == nil, url.password == nil,
              url.query == nil, url.fragment == nil, url.pathComponents.count == 3
        else { throw URLError(.badServerResponse) }
        return releases ? url.appendingPathComponent("releases") : url
    }
}
