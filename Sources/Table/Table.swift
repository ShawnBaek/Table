//  Table.swift
//  Created by BaekSungwook on 3/5/20.

/// Prints a table and returns the text written, including the final newline.
@discardableResult public func print(
    table data: Any,
    header: [String]? = nil,
    distribution: TableSpacing = .fillProportionally,
    style: TableStyle = .ascii,
    terminator: String = ""
) -> String {
    print(table: data, header: header, distribution: distribution, alignment: .leading,
          spacing: 1, style: style, terminator: terminator)
}

/// Prints a table with cell alignment and horizontal padding.
@discardableResult public func print(
    table data: Any,
    header: [String]? = nil,
    distribution: TableSpacing = .fillProportionally,
    alignment: TableAlignment = .leading,
    spacing: Int = 1,
    style: TableStyle = .ascii,
    terminator: String = ""
) -> String {
    let result = TableRenderer.render(data, header: header, distribution: distribution,
                                      alignment: alignment, spacing: spacing, style: style) + terminator
    Swift.print(result, terminator: "")
    return result
}

/// Writes the table to the supplied stream instead of standard output.
@discardableResult public func print<Stream: TextOutputStream>(
    table data: Any,
    header: [String]? = nil,
    distribution: TableSpacing = .fillProportionally,
    style: TableStyle = .ascii,
    terminator: String = "",
    stream: inout Stream
) -> String {
    print(table: data, header: header, distribution: distribution, alignment: .leading,
          spacing: 1, style: style, terminator: terminator, stream: &stream)
}

/// Writes a table with cell alignment and horizontal padding to the supplied stream.
@discardableResult public func print<Stream: TextOutputStream>(
    table data: Any,
    header: [String]? = nil,
    distribution: TableSpacing = .fillProportionally,
    alignment: TableAlignment = .leading,
    spacing: Int = 1,
    style: TableStyle = .ascii,
    terminator: String = "",
    stream: inout Stream
) -> String {
    let result = TableRenderer.render(data, header: header, distribution: distribution,
                                      alignment: alignment, spacing: spacing, style: style) + terminator
    stream.write(result)
    return result
}
