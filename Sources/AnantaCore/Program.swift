import Foundation

enum Program {
    struct TimedOut: Error {}

    /// Runs a program to its end with the output in a file. Not a pipe: Wine leaves a server behind that would hold it open.
    @discardableResult
    static func run(_ tool: URL, _ arguments: [String], environment: [String: String]? = nil, folder: URL? = nil,
                    log: URL? = nil, within seconds: Double) async throws -> Int32 {
        let process = try start(tool, arguments, environment: environment, folder: folder, log: log)
        let deadline = ContinuousClock.now + .seconds(seconds)
        while process.isRunning {
            if ContinuousClock.now >= deadline {
                kill(process.processIdentifier, SIGKILL)
                process.waitUntilExit()
                throw TimedOut()
            }
            try? await Task.sleep(for: .milliseconds(50))
        }
        return process.terminationStatus
    }

    static func start(_ tool: URL, _ arguments: [String], environment: [String: String]?, folder: URL?, log: URL?) throws -> Process {
        let process = Process()
        process.executableURL = tool
        process.arguments = arguments
        process.environment = environment
        process.currentDirectoryURL = folder
        process.standardInput = FileHandle.nullDevice
        if let log {
            try FileManager.default.createDirectory(at: log.deletingLastPathComponent(), withIntermediateDirectories: true)
            FileManager.default.createFile(atPath: log.path, contents: nil)   // a new log for every run
            let handle = try FileHandle(forWritingTo: log)
            process.standardOutput = handle; process.standardError = handle
        } else {
            process.standardOutput = FileHandle.nullDevice; process.standardError = FileHandle.nullDevice
        }
        try process.run()
        return process
    }

    /// The command lines of all processes. Only for matching: they can hold login tokens, so never log or show them.
    static func commandLines() throws -> [String] {
        let process = Process(), pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: "/bin/ps")
        process.arguments = ["-axww", "-o", "command="]
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        try process.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else { throw LauncherError("실행 중인 프로그램을 확인하지 못했어요.") }
        return String(decoding: data, as: UTF8.self).split(separator: "\n").map(String.init)
    }
}
