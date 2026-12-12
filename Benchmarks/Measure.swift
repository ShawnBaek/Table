import Dispatch
import Foundation

@main
struct Measure {
    static func report(_ message: String) {
        FileHandle.standardError.write(Data((message + "\n").utf8))
    }

    static func measure(_ label: String, samples: Int = 51, _ operation: () -> String) {
        let expected = operation()
        for _ in 0..<5 { precondition(operation() == expected) }
        var times = [UInt64]()
        for _ in 0..<samples {
            let start = DispatchTime.now().uptimeNanoseconds
            let output = operation()
            let elapsed = DispatchTime.now().uptimeNanoseconds - start
            precondition(output == expected)
            times.append(elapsed)
        }
        times.sort()
        let median = Double(times[samples / 2]) / 1000
        let p95 = Double(times[(95 * samples + 99) / 100 - 1]) / 1000
        report("\(label),\(samples),\(expected.utf8.count),\(median),\(p95)")
    }

    static func main() {
        let ascii = (0..<100).map { ["GET", "/items/\($0)", "200", "\($0)ms"] }
        let mixed = (0..<100).map { ["서울", "東京", "Hello \($0)", "🇸🇬"] }
        let large = (0..<100).map { row in (0..<100).map { "Cell\(row)x\($0)" } }
        report("operation,samples,returned_bytes,median_us,p95_us")
        for (label, rows) in [
            ("ascii-1x4", [ascii[0]]), ("ascii-100x4", ascii),
            ("mixed-100x4", mixed), ("ascii-100x100", large)
        ] {
            measure("print-" + label) { print(table: rows, style: .unicode) }
            #if TABLE_CURRENT
            measure("render-" + label) { TableRenderer.render(rows, style: .unicode) }
            #endif
        }
        #if TABLE_CURRENT
        let records = (0..<100).map { (id: $0, city: "東京", kana: "ｶﾞｲﾄﾞ", flag: "🇸🇬") }
        measure("print-tuples-100x4") { print(table: records, style: .unicode) }
        #endif
    }
}
