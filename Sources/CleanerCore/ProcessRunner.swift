import Foundation

enum ProcessRunner {
    struct Output: Sendable {
        var status: Int32
        var stdout: String
        var stderr: String
    }

    static func run(_ launchPath: String, _ arguments: [String]) -> Output {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: launchPath)
        process.arguments = arguments
        let outPipe = Pipe()
        let errPipe = Pipe()
        process.standardOutput = outPipe
        process.standardError = errPipe

        do {
            try process.run()
        } catch {
            return Output(status: -1, stdout: "", stderr: error.localizedDescription)
        }

        let outQueue = DispatchQueue(label: "system-data-cleaner.stdout")
        let errQueue = DispatchQueue(label: "system-data-cleaner.stderr")
        let box = OutputBox()
        outQueue.async {
            box.stdout = outPipe.fileHandleForReading.readDataToEndOfFile()
        }
        errQueue.async {
            box.stderr = errPipe.fileHandleForReading.readDataToEndOfFile()
        }
        process.waitUntilExit()
        outQueue.sync {}
        errQueue.sync {}

        return Output(
            status: process.terminationStatus,
            stdout: String(data: box.stdout, encoding: .utf8) ?? "",
            stderr: String(data: box.stderr, encoding: .utf8) ?? ""
        )
    }
}

private final class OutputBox: @unchecked Sendable {
    var stdout = Data()
    var stderr = Data()
}
