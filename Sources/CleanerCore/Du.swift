import Foundation

enum Du {
    struct Entry: Sendable, Equatable {
        var path: String
        var bytes: Int64
    }

    struct Listing: Sendable {
        var entries: [Entry]
        var stderr: String
        var status: Int32

        func permissionDenied() -> Bool {
            let text = stderr.lowercased()
            return text.contains("permission denied") || text.contains("operation not permitted")
        }
    }

    static func parse(_ output: String) -> [Entry] {
        output.split(whereSeparator: \.isNewline).compactMap { line in
            parseLine(String(line))
        }
    }

    static func size(of url: URL) -> Int64? {
        let listing = run(arguments: ["-k", "-x", "-s", "--", url.path])
        return listing.entries.first?.bytes
    }

    static func listing(of url: URL, depth: Int) -> Listing {
        run(arguments: ["-k", "-x", "-d", String(depth), "--", url.path])
    }

    static func sizes(of urls: [URL]) -> Listing {
        guard !urls.isEmpty else { return Listing(entries: [], stderr: "", status: 0) }
        var entries: [Entry] = []
        var stderr = ""
        var status: Int32 = 0
        var index = 0
        while index < urls.count {
            let end = min(index + 40, urls.count)
            let slice = urls[index..<end].map(\.path)
            let listing = run(arguments: ["-k", "-x", "-s", "--"] + slice)
            entries.append(contentsOf: listing.entries)
            if !listing.stderr.isEmpty {
                stderr += listing.stderr + "\n"
            }
            if listing.status != 0 { status = listing.status }
            index = end
        }
        return Listing(entries: entries, stderr: stderr, status: status)
    }

    static func children(of root: URL, in listing: Listing) -> [Entry] {
        let rootPath = standardized(root)
        return listing.entries.filter { standardized(URL(fileURLWithPath: $0.path)) != rootPath }
    }

    static func total(of root: URL, in listing: Listing) -> Int64? {
        let rootPath = standardized(root)
        if let match = listing.entries.first(where: { standardized(URL(fileURLWithPath: $0.path)) == rootPath }) {
            return match.bytes
        }
        if listing.entries.count == 1 { return listing.entries[0].bytes }
        return nil
    }

    private static func run(arguments: [String]) -> Listing {
        let output = ProcessRunner.run("/usr/bin/du", arguments)
        return Listing(entries: parse(output.stdout), stderr: output.stderr, status: output.status)
    }

    private static func parseLine(_ line: String) -> Entry? {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return nil }
        let sizePart: String
        let pathPart: String
        if let tab = trimmed.firstIndex(of: "\t") {
            sizePart = String(trimmed[..<tab])
            pathPart = String(trimmed[trimmed.index(after: tab)...])
        } else {
            let pieces = trimmed.split(maxSplits: 1, whereSeparator: { $0 == " " || $0 == "\t" })
            guard pieces.count == 2 else { return nil }
            sizePart = String(pieces[0])
            pathPart = String(pieces[1])
        }
        guard let blocks = Int64(sizePart.trimmingCharacters(in: .whitespaces)), !pathPart.isEmpty else {
            return nil
        }
        return Entry(path: pathPart, bytes: blocks * 1024)
    }
}

func standardized(_ url: URL) -> String {
    var path = url.standardizedFileURL.path
    if path.count > 1, path.hasSuffix("/") {
        path.removeLast()
    }
    return path
}
