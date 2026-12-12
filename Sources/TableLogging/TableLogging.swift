import Logging
import Table

public extension Logger {
    /// Renders data as a table and logs it at the supplied level.
    ///
    /// The table expression is evaluated only if the logger accepts the level.
    func log(
        level: Logger.Level,
        table data: @autoclosure () -> Any,
        header: [String]? = nil,
        distribution: TableSpacing = .fillProportionally,
        alignment: TableAlignment = .leading,
        spacing: Int = 1,
        style: TableStyle = .unicode,
        metadata: @autoclosure () -> Logger.Metadata? = nil,
        source: @autoclosure () -> String? = nil,
        file: String = #fileID,
        function: String = #function,
        line: UInt = #line
    ) {
        guard logLevel <= level else { return }
        let output = TableRenderer.render(data(), header: header, distribution: distribution,
                                          alignment: alignment, spacing: spacing, style: style)
        guard !output.isEmpty else { return }
        log(
            level: level,
            "\n\(output.dropLast())",
            metadata: metadata(),
            source: source(),
            file: file,
            function: function,
            line: line
        )
    }
}
