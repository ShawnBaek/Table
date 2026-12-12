extension String {
    /// Terminal columns, measured by extended grapheme cluster rather than scalar count.
    var displayWidth: Int { reduce(0) { $0 + $1.displayWidth } }

    /// Escape controls before measuring. Work on scalars so CRLF is handled too.
    var tableText: String {
        var result = ""
        for scalar in unicodeScalars {
            switch scalar.value {
            case 0x0A: result += "\\n"
            case 0x0D: result += "\\r"
            case 0x09: result += "\\t"
            case 0: result += "\\0"
            case 1...31, 127...159, 0x2028, 0x2029, 0x202A...0x202E, 0x2066...0x2069:
                result += "\\u{\(String(scalar.value, radix: 16))}"
            default: result.unicodeScalars.append(scalar)
            }
        }
        return result
    }
}

extension Character {
    var displayWidth: Int {
        if isASCII { return 1 }
        guard let first = unicodeScalars.first else { return 0 }

        // Halfwidth sound marks can join any base in a Swift Character.
        // Unlike combining U+3099 and U+309A, each takes a separate column.
        let marks = unicodeScalars.dropFirst().reduce(0) { count, scalar in
            count + ((scalar.value == 0xFF9E || scalar.value == 0xFF9F) ? 1 : 0)
        }
        return baseWidth(first) + marks
    }

    private func baseWidth(_ first: Unicode.Scalar) -> Int {
        if first.properties.isEmoji {
            if unicodeScalars.contains(where: { $0.value == 0xFE0E }) { return 1 }
            if first.properties.isEmojiPresentation ||
                unicodeScalars.contains(where: { $0.value == 0xFE0F || $0.value == 0x20E3 }) {
                return 2
            }
        }
        switch first.properties.generalCategory {
        case .nonspacingMark, .enclosingMark, .format: return 0
        default: return isWide(first.value) ? 2 : 1
        }
    }
}
