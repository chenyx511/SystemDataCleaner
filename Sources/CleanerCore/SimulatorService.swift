import Foundation

enum SimulatorService {
    static func deleteUnavailable() -> (ok: Bool, message: String) {
        let xcrun = "/usr/bin/xcrun"
        guard FileOps.exists(URL(fileURLWithPath: xcrun)) else {
            return (false, "未找到 xcrun")
        }
        let output = ProcessRunner.run(xcrun, ["simctl", "delete", "unavailable"])
        if output.status == 0 {
            let text = output.stdout.trimmingCharacters(in: .whitespacesAndNewlines)
            return (true, text.isEmpty ? "已删除不可用模拟器" : text)
        }
        let err = output.stderr.trimmingCharacters(in: .whitespacesAndNewlines)
        return (false, err.isEmpty ? "删除不可用模拟器失败" : err)
    }
}
