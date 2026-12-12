import Table

let cities = [
    (city: "서울", code: "SEL", localTime: "09:00"),
    (city: "東京", code: "TYO", localTime: "09:00"),
    (city: "Singapore", code: "SIN", localTime: "08:00"),
]

print(table: cities, style: .unicode)
print(table: [
    ["Halfwidth", "ｶﾞｲﾄﾞ", "ABC 123"],
    ["Fullwidth", "ガイド", "ＡＢＣ １２３"],
    ["Mixed", "東京 Tokyo", "서울 Seoul"],
    ["Emoji", "👋 🎉", "☕ 🚀"],
], header: ["Text", "Sample", "More"], style: .unicode)
