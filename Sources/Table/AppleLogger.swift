#if canImport(os)
import os

/// Extension to add table logging capabilities to os.Logger
@available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, *)
public extension Logger {
    /// Emits a single unified log entry. Keep dynamic content private by default.
    func log(
        level: OSLogType = .default,
        table data: Any,
        header: [String]? = nil,
        distribution: TableSpacing = .fillProportionally,
        alignment: TableAlignment = .leading,
        spacing: Int = 1,
        style: TableStyle = .unicode
    ) {
        let output = TableRenderer.render(data, header: header, distribution: distribution,
                                          alignment: alignment, spacing: spacing, style: style)
        guard !output.isEmpty else { return }
        self.log(level: level, "\n\(output.dropLast().description)")
    }

    /// Log a table with data
    /// - Parameters:
    ///   - table: The data to display in table format
    ///   - header: Optional header row
    ///   - distribution: Column spacing distribution
    ///   - style: Table border style
    ///   - level: Log level (default: .info)
    func table(
        _ data: Any,
        header: [String]? = nil,
        distribution: TableSpacing = .fillProportionally,
        style: TableStyle = .unicode,
        level: OSLogType = .info
    ) {
        log(level: level, table: data, header: header, distribution: distribution, style: style)
    }

    /// Log 1D array of strings as a table
    func table(
        _ data: [String],
        header: [String]? = nil,
        distribution: TableSpacing = .fillProportionally,
        style: TableStyle = .unicode,
        level: OSLogType = .info
    ) {
        log(level: level, table: data, header: header, distribution: distribution, style: style)
    }

    /// Log 1D array of integers as a table
    func table(
        _ data: [Int],
        header: [String]? = nil,
        distribution: TableSpacing = .fillProportionally,
        style: TableStyle = .unicode,
        level: OSLogType = .info
    ) {
        log(level: level, table: data, header: header, distribution: distribution, style: style)
    }

    /// Log 1D array of doubles as a table
    func table(
        _ data: [Double],
        header: [String]? = nil,
        distribution: TableSpacing = .fillProportionally,
        style: TableStyle = .unicode,
        level: OSLogType = .info
    ) {
        log(level: level, table: data, header: header, distribution: distribution, style: style)
    }

    /// Log 2D array of strings as a table
    func table(
        _ data: [[String]],
        header: [String]? = nil,
        distribution: TableSpacing = .fillProportionally,
        style: TableStyle = .unicode,
        level: OSLogType = .info
    ) {
        log(level: level, table: data, header: header, distribution: distribution, style: style)
    }

    /// Log 2D array of integers as a table
    func table(
        _ data: [[Int]],
        header: [String]? = nil,
        distribution: TableSpacing = .fillProportionally,
        style: TableStyle = .unicode,
        level: OSLogType = .info
    ) {
        log(level: level, table: data, header: header, distribution: distribution, style: style)
    }

    /// Log 2D array of doubles as a table
    func table(
        _ data: [[Double]],
        header: [String]? = nil,
        distribution: TableSpacing = .fillProportionally,
        style: TableStyle = .unicode,
        level: OSLogType = .info
    ) {
        log(level: level, table: data, header: header, distribution: distribution, style: style)
    }

    /// Log dictionary as a table
    func table(
        _ data: [AnyHashable: Any],
        header: [String]? = nil,
        distribution: TableSpacing = .fillProportionally,
        style: TableStyle = .unicode,
        level: OSLogType = .info
    ) {
        log(level: level, table: data, header: header, distribution: distribution, style: style)
    }
}
#endif
