<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme-design/cover-dark.png">
  <img src="docs/readme-design/cover.png" width="936" alt="Table — English, Korean and Japanese in three columns">
</picture>

**Print a table in the Swift console.**

When I practice coding interview questions, I want to see the result right away. Table prints arrays and dictionaries in columns, much like `console.table` in JavaScript.

<p><a href="#install">Install</a> · <a href="#designed-to-feel-like-swift">Examples</a> · <a href="#halfwidth-and-fullwidth-characters">Unicode</a> · <a href="#logging">Logger</a> · <a href="#how-it-works">How it works</a></p>

## Try it in a playground

Add the package, then paste this into a Swift file.

```swift
import Table

print(
    table: [["1", "Hello"], ["2", "World"]],
    header: ["ID", "Word"],
    style: .unicode
)
```

```text
┌────┬───────┐
│ ID │ Word  │
├────┼───────┤
│ 1  │ Hello │
│ 2  │ World │
└────┴───────┘
```

Leave out `style` to print ASCII borders. Table supports Korean, Chinese, Japanese [halfwidth and fullwidth characters](#halfwidth-and-fullwidth-characters), and emoji.

## Requirements

- Swift 6.1+
- Linux, macOS 11+, iOS 14+, tvOS 14+ or watchOS 7+

## Install

In Xcode, choose **File → Add Package Dependencies** and paste the URL below. Choose **Up to Next Major Version** from `2.2.0` and add the **Table** product.

```text
https://github.com/ShawnBaek/Table.git
```

In `Package.swift`, add the package and link the product to your target.

```swift
// Package dependencies
.package(url: "https://github.com/ShawnBaek/Table.git", from: "2.2.0")

// Target dependencies
.product(name: "Table", package: "Table")
```

From a checkout, run `swift run TableDemo` to try the [examples](Examples/TableDemo/main.swift) and compare the [console output](Examples/output.txt).

## Designed to feel like Swift

Add `table:` to `print` or `logger.log`. Named tuples supply the column headers.

```diff
- print(cities)
+ print(table: cities)
```

```swift
import Table

let cities = [
    (city: "서울", code: "SEL", localTime: "09:00"),
    (city: "東京", code: "TYO", localTime: "09:00"),
    (city: "Singapore", code: "SIN", localTime: "08:00"),
]

print(table: cities, style: .unicode)
```

## Usage

Use the values you already have. You don’t need to adopt a protocol.

```swift
print(table: [2, 3, 5, 7])
print(table: [[1, 2], [3, 4]], header: ["x", "y"])
print(table: ["GET": 200, "POST": 201], header: ["Method", "Status"])
print(table: (name: "Shawn", city: "Singapore"))

struct Flight: Codable {
    let code: String
    let gate: Int?
}

print(table: [Flight(code: "SQ", gate: 7), Flight(code: "KE", gate: nil)])
```

| Input | Output |
| --- | --- |
| Flat array, including `[Character]` | One horizontal row |
| Nested arrays | One row per array. Missing cells stay blank. |
| Dictionary | Key and value columns in iteration order |
| Tuples | One column per element. Named elements supply headers. |
| Structs and classes | Stored properties, including inherited fields |
| Optionals and enums | The wrapped value or `nil`, and the case with its associated values |

Use rows of the same shape. A custom `header` replaces the inferred labels. Values with a custom string description use that description. Table reflects model fields, including those of `Encodable` and `Decodable` types. It does not run your encoder or apply `CodingKeys`.

**Choose the fields you log.** Reflection can include private properties. Project sensitive models into safe tuples first, for example `flights.map { (code: $0.code, gate: $0.gate) }`.

## Inspired by Auto Layout

If you’ve used `UIStackView`, the layout options should feel familiar.

| UIKit concept | How Table uses it |
| --- | --- |
| `intrinsicContentSize` | Measure the visible width of the header and cells. |
| `.fillProportionally` | Fit each column to its widest value. This is the default. |
| `.fillEqually` | Give every column the width of the widest value in the table. |
| `spacing` | Pad each side of a cell with spaces. The default is 1, clamped to 0–256. |
| `alignment` | Place text at the leading edge, in the center or at the trailing edge. |

```swift
print(table: [1, 200], distribution: .fillEqually, alignment: .center, spacing: 1)
```

```text
+-----+-----+
|  1  | 200 |
+-----+-----+
```

The table grows to fit the data. It doesn’t stretch to fill the terminal. Use `.leading`, `.center` or `.trailing` for alignment and `.ascii` or `.unicode` for borders.

## Halfwidth and fullwidth characters

Japanese **半角** and **全角** text can share a column. `ｶﾞ` uses a halfwidth kana and a spacing sound mark. `ガ` uses one fullwidth kana. Table gives each two terminal columns.

```swift
print(table: [
    ["Halfwidth", "ｶﾞｲﾄﾞ", "ABC 123"],
    ["Fullwidth", "ガイド", "ＡＢＣ １２３"],
    ["Mixed", "東京 Tokyo", "서울 Seoul"],
    ["Emoji", "👋 🎉", "☕ 🚀"],
], header: ["Text", "Sample", "More"], style: .unicode)
```

<img src="Images/table-terminal.png" width="640" alt="The columns line up across halfwidth and fullwidth Japanese, mixed Korean and Japanese text with English, and emoji.">

Captured in macOS Terminal with SF Mono. [View the plain-text output](Examples/output.txt#L8-L15).

Table uses [Unicode East Asian Width](https://www.unicode.org/reports/tr11/) and measures emoji sequences as a unit. Ambiguous characters default to one column. Fonts, bidirectional text and terminal settings can affect the final alignment. For example, xterm.js’s experimental grapheme mode treats `ｶﾞ` as one column. Some terminals split joined emoji into multiple glyphs. Control characters such as tabs and line breaks appear as escaped text.

## Logging

### Apple platforms

```swift
import os
import Table

let logger = Logger(subsystem: "com.example.app", category: "Flights")
logger.log(level: .debug, table: cities)
```

Existing `logger.table(cities)` calls still work. Both use Unicode borders and send one entry to the unified log without printing another copy to stdout. The system may redact or truncate the message.

### Swift on Server

Add the **TableLogging** product to a target that already uses [swift-log](https://github.com/apple/swift-log) 1.11 or later in the 1.x series. The core **Table** target does not import Logging.

```swift
.product(name: "TableLogging", package: "Table")
```

```swift
import Logging
import TableLogging

let logger = Logger(label: "com.example.api")
let requests = [(route: "/cities", status: 200, ms: 12)]
logger.log(level: .info, table: requests, metadata: ["request-id": "abc"])
```

When the log level is disabled, the table expression is skipped. Keep searchable values in metadata. Use tables for small diagnostic snapshots.

## Rendering without printing

```swift
let text = TableRenderer.render(cities, style: .unicode)
var buffer = ""
print(table: cities, style: .unicode, stream: &buffer)
assert(buffer == text)
```

Nonempty tables end in a newline. The stream receives exactly the returned text, including any extra `terminator`.

## How it works

<p align="center">
  <img src="Images/architecture.svg" width="600" alt="Print and both loggers call TableRenderer.render. It uses TableRows and Cell to measure the grid, then returns a string to the caller.">
</p>

### Follow one call

Run [`TableDemo`](Examples/TableDemo/main.swift#L3-L9) and follow the first row of `print(table: cities, style: .unicode)` through the source.

| Component | What goes in | What comes out |
| --- | --- | --- |
| [`print(table:)`](Sources/Table/Table.swift#L4-L30) | An array of named tuples and `.unicode` | A call to `TableRenderer.render` with the data and layout options |
| [`TableRows.init`](Sources/Table/Rows.swift#L5-L60) | `(city: "서울", code: "SEL", localTime: "09:00")` and the other cities | Header labels from the tuple fields and a first row of `["서울", "SEL", "09:00"]` |
| [`TableRenderer.Cell`](Sources/Table/Layout.swift#L165-L178) | Each header and cell | Text and its width in terminal columns. [`displayWidth`](Sources/Table/DisplayWidth.swift) measures `서울` as 4. Printable ASCII takes one column per byte. |
| Grid assembly inside [`TableRenderer.render`](Sources/Table/Layout.swift#L124-L163) | Measured cells and the widest value in each column | One [formatted string](Examples/output.txt#L1-L7) with borders, padding and a final newline |

`print` writes the string to stdout or your stream and returns it. Call `TableRenderer.render` directly to skip the write. [Apple’s Logger](Sources/Table/AppleLogger.swift#L7-L21) and [swift-log](Sources/TableLogging/TableLogging.swift#L8-L35) use the same renderer and send each nonempty table as one log event.

### Why measure display width?

Take a column with just `ｶﾞｲﾄﾞ` and `ガイド`. The halfwidth spelling takes **5 columns**, including two sound marks. The fullwidth spelling takes **6**. With the default alignment, Table adds one extra space after `ｶﾞｲﾄﾞ` so both right borders line up.

### Where it could improve

Even when you pass a `TextOutputStream`, Table keeps the measured cells and builds the full string before writing it. That makes it easy to return exactly what was printed. For large tables, a separate API could measure column widths first, then write one row at a time without building the full output string.

## Performance

Time per `print(table:style:)` call in microseconds (µs), with Unicode borders and stdout redirected to `/dev/null`. This includes formatting and writing to stdout. It excludes terminal painting and log delivery.

| Input | 2.1.1 median | 2.2.0 median | 2.2.0 P95 |
| --- | ---: | ---: | ---: |
| ASCII, 1 × 4 | 12.38 | 3.58 | 5.38 |
| ASCII, 100 × 4 | 706.08 | 134.46 | 209.71 |
| Korean, Japanese, English and flags, 100 × 4 | 732.83 | 298.75 | 336.54 |
| ASCII, 100 × 100 | 24,225.46 | 2,101.08 | 2,378.25 |
| Named tuples, 100 × 4 | — | 672.38 | 780.29 |

Swift 6.1.3, Linux arm64, Docker with two CPUs, `-O`. Each column shows the median of three runs of 51 timed calls per case. Latency varied across runs, especially at P95. [Raw measurements](Benchmarks/linux-arm64.csv) include render-only timings and the baseline P95.

To reproduce, fetch the `2.1.1` tag and run [`Benchmarks/run.sh`](Benchmarks/run.sh) from the repository root. The script omits the old Apple logger and its import so the original print code can run on Linux.

Run `swift test` for the layout and logging tests. See the [MIT license](LICENSE) and [Unicode data license](Unicode-LICENSE.txt).
