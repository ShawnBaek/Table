import Logging
import Foundation
import TableLogging
import Testing

private final class CapturedLogs: @unchecked Sendable {
    private let lock = NSLock()
    private var events: [LogEvent] = []

    func append(_ event: LogEvent) {
        lock.withLock { events.append(event) }
    }

    var all: [LogEvent] {
        lock.withLock { events }
    }
}

private struct CapturingLogHandler: LogHandler {
    let capturedLogs: CapturedLogs
    var logLevel: Logger.Level
    var metadata: Logger.Metadata = [:]

    subscript(metadataKey key: String) -> Logger.Metadata.Value? {
        get { self.metadata[key] }
        set { self.metadata[key] = newValue }
    }

    func log(event: LogEvent) {
        capturedLogs.append(event)
    }
}

private func makeLogger(
    capturedLogs: CapturedLogs,
    logLevel: Logger.Level = .trace
) -> Logger {
    Logger(label: "TableLoggingTests") { _ in
        CapturingLogHandler(capturedLogs: capturedLogs, logLevel: logLevel)
    }
}

struct TableLoggingTests {
    @Test func logsRenderedTableWithMetadataAndCustomLocation() throws {
        let capturedLogs = CapturedLogs()
        let logger = makeLogger(capturedLogs: capturedLogs)

        logger.log(
            level: .notice,
            table: [["Ada", "42"]],
            header: ["Name", "Score"],
            metadata: ["request-id": "abc-123"],
            source: "TableLoggingTests",
            file: "CustomFile.swift",
            function: "customLocation()",
            line: 42
        )

        let events = capturedLogs.all
        try #require(events.count == 1)
        #expect(events[0].level == .notice)
        #expect(events[0].metadata?["request-id"] == "abc-123")
        #expect(events[0].source == "TableLoggingTests")
        #expect(events[0].file == "CustomFile.swift")
        #expect(events[0].function == "customLocation()")
        #expect(events[0].line == 42)
        #expect(events[0].message.description.hasPrefix("\n"))
        #expect(events[0].message.description.contains("Ada"))
        #expect(!events[0].message.description.hasSuffix("\n"))
    }

    @Test func preservesDefaultCallerLocation() throws {
        let capturedLogs = CapturedLogs()
        let logger = makeLogger(capturedLogs: capturedLogs)

        let expectedLine: UInt = #line + 1
        logger.log(level: .info, table: ["row"])

        let event = try #require(capturedLogs.all.first)
        #expect(event.source == "TableLoggingTests")
        #expect(event.file == #fileID)
        #expect(event.function.contains("preservesDefaultCallerLocation"))
        #expect(event.line == expectedLine)
    }

    @Test func doesNotEvaluateTableForDisabledLevel() {
        let capturedLogs = CapturedLogs()
        let logger = makeLogger(capturedLogs: capturedLogs, logLevel: .info)
        var evaluated = false

        func rows() -> [[String]] {
            evaluated = true
            return [["unreachable"]]
        }

        logger.log(level: .debug, table: rows())

        #expect(!evaluated)
        #expect(capturedLogs.all.isEmpty)
    }
}
