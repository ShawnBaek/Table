struct TableRows {
    let header: [String]?
    let rows: [[String]]

    init(_ data: Any, header: [String]?) {
        // Avoid boxing and describing every cell in a preformatted grid.
        if let grid = data as? [[String]] {
            self.header = header
            rows = grid
            return
        }
        if let row = data as? [String] {
            self.header = header
            rows = row.isEmpty ? [] : [row]
            return
        }
        let input = Self.unwrap(data)
        if let dictionary = input as? any DictionaryRows {
            self.header = header
            rows = dictionary.tableRows
            return
        }

        let items = input as? [Any] ?? [input]
        guard !items.isEmpty else {
            self.header = nil
            rows = []
            return
        }

        // Keep flat arrays horizontal. Nested arrays, tuples and records each
        // supply a row. A custom header replaces inferred field names.
        var inferred: [String]?
        var consistentLabels = true
        var records = [[String]]()
        var values = [String]()
        for item in items {
            let value = Self.unwrap(item)
            if let cells = value as? [Any] {
                if inferred != nil { consistentLabels = false }
                records.append(cells.map(Self.text))
            } else if let fields = Self.fields(of: value) {
                if records.isEmpty { inferred = fields.names }
                if inferred != fields.names { consistentLabels = false }
                records.append(fields.cells)
            } else {
                values.append(Self.text(value))
            }
        }
        if records.isEmpty {
            rows = [values]
        } else if values.isEmpty {
            rows = records
        } else {
            // A mixed flat array has no common schema. Preserve input order.
            rows = [items.map(Self.text)]
            inferred = nil
        }
        self.header = header ?? (consistentLabels ? inferred : nil)
    }

    private static func fields(of value: Any) -> (names: [String]?, cells: [String])? {
        if value is any CustomStringConvertible { return nil }
        let mirror = Mirror(reflecting: value)
        switch mirror.displayStyle {
        case .tuple, .struct, .class: break
        default: return nil
        }
        var names = [String]()
        var cells = [String]()
        var hasLabel = false
        var current: Mirror? = mirror
        while let record = current {
            for (label, field) in record.children {
                if let label, !label.hasPrefix(".") {
                    names.append(label)
                    hasLabel = true
                } else {
                    names.append(String(names.count))
                }
                cells.append(text(field))
            }
            current = record.superclassMirror
        }
        return cells.isEmpty ? nil : (hasLabel ? names : nil, cells)
    }

    private static func unwrap(_ value: Any) -> Any {
        var value = value
        while let optional = value as? any OptionalValue {
            guard let wrapped = optional.unwrapped else { return "nil" }
            value = wrapped
        }
        return value
    }

    fileprivate static func text(_ value: Any) -> String {
        String(describing: unwrap(value))
    }
}

private protocol OptionalValue {
    var unwrapped: Any? { get }
}

extension Optional: OptionalValue {
    fileprivate var unwrapped: Any? { map { $0 as Any } }
}

// Iterate the original storage. Casting a dictionary to [AnyHashable: Any]
// can rehash its keys and change the order the caller sees.
private protocol DictionaryRows {
    var tableRows: [[String]] { get }
}

extension Dictionary: DictionaryRows {
    fileprivate var tableRows: [[String]] {
        map { [TableRows.text($0.key), TableRows.text($0.value)] }
    }
}
