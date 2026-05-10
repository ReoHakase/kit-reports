#import "../template.typ": *

#show: project.with(
  subject: "2025年度 プロジェクト実習III",
  title: "パターン認識 第1, 2週レポート",
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 (2025年度3年次編入生) 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
  version: "1",
)

#set par(first-line-indent: (amount: 1em, all: true))

#pagebreak()

// Reset for the form page
#set par(first-line-indent: 0pt, justify: false)
#set text(size: 10.5pt)

#let uline(len) = box(width: len, line(start: (0pt, 0.85em), length: 100%, stroke: 0.5pt))
#let checkbox = box(width: 10pt, height: 10pt, stroke: 0.5pt, radius: 0pt)

#align(center)[
  #text(16pt, weight: "bold")[プロジェクト実習 II・III 報告書]
  #v(1em)
  グループ: #uline(12em)
]

#v(1em)

#text(weight: "bold")[実験題目]
#uline(1fr)
#v(0.2em)
#line(length: 100%, stroke: 0.5pt)

#v(1.5em)

#grid(
  columns: (auto, 1fr),
  column-gutter: 1em,
  row-gutter: 1em,
  [報告者],
  [
    第 #uline(3em) 班 #h(2em)
    学生番号 #uline(8em) #h(2em)
    氏名 #uline(1fr) \
    #v(0.5em)
    メールアドレス #uline(1fr)
  ],
  [共同実験者],
  [
    学生番号 #uline(8em) #h(2em) 氏名 #uline(1fr) \
    #v(0.5em)
    学生番号 #uline(8em) #h(2em) 氏名 #uline(1fr) \
    #v(0.5em)
    学生番号 #uline(8em) #h(2em) 氏名 #uline(1fr) \
    #v(0.5em)
    学生番号 #uline(8em) #h(2em) 氏名 #uline(1fr)
  ]
)

#v(1.5em)

#grid(
  columns: (auto, auto, auto, auto, auto, auto, auto, auto),
  gutter: 1em,
  [実験実施日],
  [#uline(3em) 年 #uline(2em) 月 #uline(2em) 日],
  [天候], [#uline(4em)],
  [温度], [#uline(3em) ℃],
  [湿度], [#uline(3em) %]
)

#v(1.5em)

#grid(
  columns: (auto, 1fr),
  column-gutter: 1em,
  row-gutter: 1.2em,
  [報告書提出],
  [
    (第1回目) #uline(3em) 年 #uline(2em) 月 #uline(2em) 日 #h(1em) $arrow.r.double$ #h(1em) 受理 / 要再提出 \
    (第2回目) #uline(3em) 年 #uline(2em) 月 #uline(2em) 日 #h(1em) $arrow.r.double$ #h(1em) 受理 / 要再提出
  ],
  [報告書受理日],
  [
    (最終) #h(1.6em) #uline(3em) 年 #uline(2em) 月 #uline(2em) 日
  ]
)

#v(2em)

*報告書提出者の自己チェック欄 (できていれば□にチェックせよ)*

#v(0.5em)
#grid(
  columns: (1fr, 1fr),
  row-gutter: 0.8em,
  [#checkbox 実験結果は示されているか?],
  [#checkbox 図表の書き方・まとめ方は適切か?],
  [#checkbox 考察は十分になされているか?],
  [#checkbox 演習問題はできているか?],
  [#checkbox レポートとしての体裁は適切か?]
)

#v(1em)

#block(width: 100%, inset: 0pt)[
  *[注意]* \
  #h(1em) ・ 自己チェック欄が未記入のレポートは内容を見ずに返却する \
  #h(1em) ・ 自己チェック欄と内容に相違があるものは、その程度に応じて減点する
]

#v(1em)

#table(
  columns: (1fr, 1fr),
  rows: (auto, 1fr),
  inset: 8pt,
  stroke: 0.5pt,
  align: left + top,
  [*[報告書に対する教員の所見]*], [*[所見に対する報告者の回答]*],
  block(height: 220pt)[
    #checkbox 図表の体裁に不備がある \
    ( #h(1fr) ) \
    #v(1em)
    #checkbox 実験結果のまとめ方が適切でない \
    ( #h(1fr) ) \
    #v(1em)
    #checkbox 結果に対する考察が不足している \
    ( #h(1fr) ) \
    #v(1em)
    #checkbox 演習問題が解答されていない \
    ( #h(1fr) ) \
    #v(1em)
    #checkbox レポートとしての体裁が整っていない \
    ( #h(1fr) ) \
    #v(1fr)
    #align(right)[裏面に続く]
  ],
  block(height: 220pt)[
    #v(1fr)
    #align(right)[裏面に続く]
  ]
)
