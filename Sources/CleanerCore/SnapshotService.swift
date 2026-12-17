import Foundation

enum SnapshotService {
    static func listLocalDates() -> [String] {
        let output = ProcessRunner.run("/usr/bin/tmutil", ["listlocalsnapshots", "/"])
        guard output.status == 0 else { return [] }
        return output.stdout
            .split(whereSeparator: \.isNewline)
            .map(String.init)
            .compactMap(extractDate)
    }

    static func deleteAllLocal() -> (ok: Bool, message: String) {
        let output = ProcessRunner.run("/usr/bin/tmutil", ["deletelocalsnapshots", "/"])
        if output.status == 0 {
            return (true, output.stdout.trimmingCharacters(in: .whitespacesAndNewlines))
        }
        let err = output.stderr.trimmingCharacters(in: .whitespacesAndNewlines)
        return (false, err.isEmpty ? "删除本地快照失败" : err)
    }

    private static func extractDate(_ line: String) -> String? {
        // e.g. com.apple.TimeMachine.2024-01-01-120000.local
        let marker = "com.apple.TimeMachine."
        guard let range = line.range(of: marker) else { return nil }
        var rest = String(line[range.upperBound...])
        if rest.hasSuffix(".local") {
            rest = String(rest.dropLast(".local".count))
        }
        return rest.isEmpty ? nil : rest
    }
}
