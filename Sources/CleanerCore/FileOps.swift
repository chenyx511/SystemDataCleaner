import Foundation

enum FileOps {
    static func exists(_ url: URL) -> Bool {
        FileManager.default.fileExists(atPath: url.path)
    }

    static func isDirectory(_ url: URL) -> Bool {
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir) else { return false }
        return isDir.boolValue
    }

    static func children(of url: URL) -> [URL] {
        guard let urls = try? FileManager.default.contentsOfDirectory(
            at: url,
            includingPropertiesForKeys: [.isDirectoryKey, .isSymbolicLinkKey],
            options: [.skipsHiddenFiles]
        ) else {
            return []
        }
        return urls
    }

    static func removeContents(of directory: URL) throws -> Int {
        guard isDirectory(directory) else { return 0 }
        let items = try FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil,
            options: []
        )
        var count = 0
        for item in items {
            try FileManager.default.removeItem(at: item)
            count += 1
        }
        return count
    }

    static func removeItem(at url: URL) throws {
        try FileManager.default.removeItem(at: url)
    }

    static func emptyTrash() throws {
        let home = FileManager.default.homeDirectoryForCurrentUser
        let trash = home.appendingPathComponent(".Trash", isDirectory: true)
        _ = try removeContents(of: trash)
    }
}
