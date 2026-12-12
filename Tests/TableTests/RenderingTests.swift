import Testing
@testable import Table

struct RenderingTests {
    @Test func namedTuplesUseLabelsAndPreserveColumnOrder() {
        let rows = [(name: "한", count: 7), (name: "A", count: 10)]
        #expect(TableRenderer.render(rows) == """
        +------+-------+
        | name | count |
        +------+-------+
        | 한   | 7     |
        | A    | 10    |
        +------+-------+

        """)
        let tuple = TableRenderer.render(("A", 3), header: ["ID", "N"])
        #expect(tuple.contains("| ID | N |"))
        #expect(tuple.contains("| A  | 3 |"))
    }

    @Test func optionalAndEnumCellsUseReadableDescriptions() {
        enum Result { case success, failure(Int) }
        struct Entry: Decodable { let name: String?; let id: Int }
        let entries = [Entry(name: nil, id: 4), Entry(name: "Ada", id: 5)]
        let output = TableRenderer.render(entries)
        #expect(output.contains("| name | id |"))
        #expect(output.contains("| nil  | 4  |"))
        #expect(output.contains("| Ada  | 5  |"))
        #expect(TableRenderer.render([Result.success, .failure(7)]).contains("| success | failure(7) |"))
        #expect(TableRenderer.render([1, nil, 3]).contains("| 1 | nil | 3 |"))
    }

    @Test func inheritedFieldsAndCodableModels() {
        class Base { let id = 42 }
        final class Item: Base { let quantity = 1 }
        struct Product: Codable { let sku: String; let count: Int }
        #expect(TableRenderer.render(Item()).contains("| quantity | id |"))
        #expect(TableRenderer.render([Product(sku: "L", count: 4)]).contains("| sku | count |"))
    }

    @Test func typedDictionaryAndCharacters() {
        let values = ["東京": 12]
        #expect(TableRenderer.render(values).contains("| 東京 | 12 |"))
        let characters: [Character] = ["A", "한", "あ", "👩🏽‍💻"]
        #expect(TableRenderer.render(characters).contains("| A | 한 | あ | 👩🏽‍💻 |"))
        #expect(TableRenderer.render([characters, ["B"]]).contains("| B |    |    |    |"))
    }

    @Test func typedDictionaryKeepsItsOriginalIterationOrder() {
        let dictionary = Dictionary(uniqueKeysWithValues: (0..<20).map { ("key-\($0)", $0) })
        let expected = dictionary.map { [$0.key, String($0.value)] }
        #expect(TableRenderer.render(dictionary) == TableRenderer.render(expected))
    }

    @Test(arguments: [
        ("カﾞ", 3), ("Aﾞ", 2), ("カﾟ", 3), ("Aﾟ", 2),
        ("ｶﾀｶﾅ", 4), ("カタカナ", 8), ("ｶﾞ", 2), ("ﾊﾟ", 2), ("ハ\u{309A}", 2),
        ("ｶﾞｲﾄﾞ", 5), ("ガイド", 6), ("ABC 123", 7), ("ＡＢＣ　１２３", 14),
        ("｡｢｣､･", 5), ("。 「」", 7), ("𠮷", 2), ("👩🏽‍💻", 2), ("🇰🇷", 2),
        ("e\u{301}", 1), ("\u{301}", 0), ("a\u{200B}b", 2)
    ])
    func terminalWidth(text: String, expected: Int) {
        #expect(text.displayWidth == expected)
    }

    @Test func mixedKanaAndFullwidthDigitsKeepTheNextColumnAligned() {
        let text = TableRenderer.render([["ｶﾞｲﾄﾞ", "123"], ["ガイド", "１２３"], ["ｶﾞガ", "AＢ"]], style: .unicode)
        #expect(text == """
        ┌────────┬────────┐
        │ ｶﾞｲﾄﾞ  │ 123    │
        │ ガイド │ １２３ │
        │ ｶﾞガ   │ AＢ    │
        └────────┴────────┘

        """)
    }

    @Test func spacingAlignmentAndLongHeaderUseOneWidthPerColumn() {
        let value = TableRenderer.render([1, 23], header: ["long", "x"],
                                         distribution: .fillEqually, alignment: .center, spacing: 0)
        #expect(value == "+----+----+\n|long| x  |\n+----+----+\n| 1  | 23 |\n+----+----+\n")
        #expect(TableRenderer.render([1], header: ["abc"], alignment: .trailing, spacing: 2)
            .contains("|    1  |"))
        #expect(TableRenderer.render([1], spacing: -1) == "+-+\n|1|\n+-+\n")
    }

    @Test func malformedHeadersAndControlsCannotBreakTheGrid() {
        let output = TableRenderer.render([["x\r\ny", "a\tb"], ["\u{1B}[0m", ""]], header: ["a\nb"])
        #expect(output.contains("x\\r\\ny"))
        #expect(output.contains("a\\tb"))
        #expect(output.contains("a\\nb"))
        #expect(output.contains("\\u{1b}[0m"))
        #expect(Set(output.split(separator: "\n").map { String($0).displayWidth }).count == 1)
        #expect(TableRenderer.render([1], header: ["A", "B"]).contains("| 1 |   |"))
        #expect(TableRenderer.render([[String]](), header: ["A"]).isEmpty)
    }

    @Test func streamReceivesExactlyTheReturnedText() {
        var output = ""
        let result = print(table: [true, false], alignment: .center, terminator: "END", stream: &output)
        #expect(output == result)
        #expect(output.hasSuffix("+------+-------+\nEND"))
        let original = print(table:header:distribution:style:terminator:)
        #expect(original([1], nil, .fillEqually, .ascii, "") == "+---+\n| 1 |\n+---+\n")
    }
}
