public enum TableSpacing: Sendable {
    case fillProportionally
    case fillEqually
}

/// Table border style
public enum TableStyle: Sendable {
    /// ASCII characters: + - |
    case ascii
    /// Unicode box-drawing characters: ┌ ─ ┐ │ └ ┘ ├ ┤ ┬ ┴ ┼
    case unicode
}

/// Position of a horizontal line in the table
private enum LinePosition {
    case top
    case middle
    case bottom
}

/// Box-drawing characters for table rendering
private struct BoxCharacters {
    let horizontal: Character
    let vertical: Character
    let topLeft: Character
    let topRight: Character
    let bottomLeft: Character
    let bottomRight: Character
    let leftT: Character
    let rightT: Character
    let topT: Character
    let bottomT: Character
    let cross: Character

    static let ascii = BoxCharacters(
        horizontal: "-",
        vertical: "|",
        topLeft: "+",
        topRight: "+",
        bottomLeft: "+",
        bottomRight: "+",
        leftT: "+",
        rightT: "+",
        topT: "+",
        bottomT: "+",
        cross: "+"
    )

    static let unicode = BoxCharacters(
        horizontal: "─",
        vertical: "│",
        topLeft: "┌",
        topRight: "┐",
        bottomLeft: "└",
        bottomRight: "┘",
        leftT: "├",
        rightT: "┤",
        topT: "┬",
        bottomT: "┴",
        cross: "┼"
    )

    static func characters(for style: TableStyle) -> BoxCharacters {
        switch style {
        case .ascii: return .ascii
        case .unicode: return .unicode
        }
    }

    func leftCorner(for position: LinePosition) -> Character {
        switch position {
        case .top: return topLeft
        case .middle: return leftT
        case .bottom: return bottomLeft
        }
    }

    func rightCorner(for position: LinePosition) -> Character {
        switch position {
        case .top: return topRight
        case .middle: return rightT
        case .bottom: return bottomRight
        }
    }

    func junction(for position: LinePosition) -> Character {
        switch position {
        case .top: return topT
        case .middle: return cross
        case .bottom: return bottomT
        }
    }
}

/// Horizontal alignment within the measured column.
public enum TableAlignment: Sendable {
    case leading, center, trailing
}

/// Formats a table without printing it or sending a log event.
public enum TableRenderer {
    /// Each nonempty table ends with a newline. Spacing pads each side of a cell
    /// and is clamped to 0...256 spaces.
    public static func render(
        _ data: Any,
        header: [String]? = nil,
        distribution: TableSpacing = .fillProportionally,
        alignment: TableAlignment = .leading,
        spacing: Int = 1,
        style: TableStyle = .ascii
    ) -> String {
        let input = TableRows(data, header: header)
        guard let count = input.rows.map(\.count).max(), count > 0 else { return "" }
        let columns = max(count, input.header?.count ?? 0)
        var widths = Array(repeating: 0, count: columns)
        func measure(_ row: [String]) -> [Cell] {
            row.enumerated().map { index, value in
                let cell = Cell(value)
                widths[index] = max(widths[index], cell.width)
                return cell
            }
        }

        let titles = input.header.map(measure)
        let rows = input.rows.map(measure)
        if distribution == .fillEqually {
            widths = Array(repeating: widths.max() ?? 0, count: columns)
        }
        let box = BoxCharacters.characters(for: style)
        let inset = min(max(0, spacing), 256)
        let segments = widths.map { String(repeating: box.horizontal, count: $0 + 2 * inset) }
        func border(_ position: LinePosition) -> String {
            String(box.leftCorner(for: position))
                + segments.joined(separator: String(box.junction(for: position)))
                + String(box.rightCorner(for: position)) + "\n"
        }
        func line(_ cells: [Cell]) -> String {
            var output = String(box.vertical)
            for (index, width) in widths.enumerated() {
                let cell = index < cells.count ? cells[index] : Cell("")
                let extra = max(0, width - cell.width)
                let left = switch alignment {
                case .leading: 0
                case .center: extra / 2
                case .trailing: extra
                }
                output += String(repeating: " ", count: inset + left)
                output += cell.text
                output += String(repeating: " ", count: inset + extra - left)
                output.append(box.vertical)
            }
            return output + "\n"
        }

        var result = border(.top)
        if let titles, !titles.isEmpty {
            result += line(titles)
            result += border(.middle)
        }
        for row in rows { result += line(row) }
        result += border(.bottom)
        return result
    }

    private struct Cell {
        let text: String
        let width: Int

        init(_ value: String) {
            if value.utf8.allSatisfy({ (32...126).contains($0) }) {
                text = value
                width = value.utf8.count
            } else {
                text = value.tableText
                width = text.displayWidth
            }
        }
    }
}
