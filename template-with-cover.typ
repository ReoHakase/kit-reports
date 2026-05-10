#import "@preview/codelst:2.0.2": sourcecode, sourcefile, lineref, code-frame
#import "@preview/cetz:0.4.2"

// The project function defines how your document looks.
// It takes your content and some metadata and formats it.
// Go ahead and customize it to your liking!
#let project(
  subject: "",
  title: "",
  version: "1",
  authors: (),
  // 表紙用パラメータ
  cover: (
    group: "",
    class-id: "", // 班
    student-id: "", // 報告者学生番号
    date: none,
    weather: "",
    temperature: "",
    humidity: "",
  ),
  body,
) = {
  // 基本的な組版設定
  set document(author: authors.map(a => a.name), title: title)
  set page(
    numbering: "1", 
    number-align: center, 
    margin: (
      x: 20mm,
      y: 15mm,
    ),
    paper: "a4",
    header: align(right)[
      #text("第" + version + "版")
    ],
  )
  set text(font: ("Libertinus Serif", "Noto Serif CJK JP"), lang: "ja", size: 10.5pt)
  // show regex("[\p{scx:Han}\p{scx:Hira}\p{scx:Kana}]"): set text(font: "Noto Serif CJK JP")
  set heading(numbering: "1.1.")
  show bibliography: set heading(numbering: "1.")

  // 数式の設定
  set math.equation(numbering: "(1)")

  // 表（codelstのコードブロック内のテーブルには適用しないよう、figure(kind: table)内でのみ適用）
  show figure.where(kind: table): it => {
    set figure.caption(position: top)
    set block(breakable: true)
    show table.cell.where(y: 0): strong
    set table(
      row-gutter: (2pt, auto),
      stroke: (x, y) => if y == 0 {
        (x: none, y: 0.5pt)
      } else if y == 1 {
        (x: none, top: 0.5pt)
      } else {
        (x: none, top: 0pt, bottom: 0.5pt)
      },
      align: (x, y) => (
        if x > 0 { left + top }
        else { left + top }
      )
    )
    it
  }

  // コード
  show figure.where(kind: raw): set block(breakable: true)
  show raw: set text(font: ("GeistMono NF", "Noto Sans CJK JP"), ligatures: false) // $ typst fonts で識別子を検索

  // --- 表紙の生成 ---
  {
    // 表紙用の設定
    set par(first-line-indent: 0pt, justify: false)
    set text(size: 10.5pt)
    set page(header: none, numbering: none) // 表紙にはヘッダーとページ番号を表示しない

    let uline(len, content) = box(
      width: len,
      stroke: (bottom: 0.5pt),
      outset: (bottom: 2pt),
      align(center, content)
    )
    let checkbox(checked: false) = box(
      width: 10pt, height: 10pt, stroke: 0.5pt, radius: 0pt,
      align(center + horizon)[
        #if checked {
          text(size: 12pt)[✓]
        }
      ]
    )

    align(center)[
      #text(16pt, weight: "bold")[プロジェクト実習 II・III 報告書]
      #v(1em)
      グループ: #uline(12em, cover.at("group", default: ""))
    ]

    v(1em)

    text(weight: "bold")[実験題目]
    uline(1fr, title)
    v(0.2em)
    line(length: 100%, stroke: 0.5pt)

    v(1.5em)

    // 著者情報の整理
    let reporter = authors.at(0, default: (:))
    let co_authors = authors.slice(1)
    // 共同実験者の枠は4人分用意されている
    let co_author_rows = ()
    for i in range(4) {
      let ca = if i < co_authors.len() { co_authors.at(i) } else { (:) }
      co_author_rows.push([
        学生番号 #uline(8em, ca.at("student-id", default: "")) #h(2em) 氏名 #uline(1fr, ca.at("name", default: ""))
      ])
    }

    // 報告者の学生番号は cover パラメータを優先
    let reporter_id = if cover.at("student-id", default: "") != "" {
      cover.at("student-id")
    } else {
      reporter.at("student-id", default: "")
    }

    grid(
      columns: (auto, 1fr),
      column-gutter: 1em,
      row-gutter: 1em,
      [報告者],
      [
        第 #uline(3em, cover.at("class-id", default: cover.at("group", default: ""))) 班 #h(2em)
        学生番号 #uline(8em, reporter_id) #h(2em)
        氏名 #uline(1fr, reporter.at("name", default: "")) \
        #v(0.5em)
        メールアドレス #uline(1fr, reporter.at("email", default: ""))
      ],
      [共同実験者],
      [
        #stack(dir: ttb, spacing: 0.5em, ..co_author_rows)
      ]
    )

    v(1.5em)
    
    let date = cover.at("date", default: none)
    let d_year = if date != none { str(date.year()) } else { "" }
    let d_month = if date != none { str(date.month()) } else { "" }
    let d_day = if date != none { str(date.day()) } else { "" }

    grid(
      columns: (auto, auto, auto, auto, auto, auto, auto, auto),
      gutter: 1em,
      [実験実施日],
      [#uline(3em, d_year) 年 #uline(2em, d_month) 月 #uline(2em, d_day) 日],
      [天候], [#uline(4em, cover.at("weather", default: ""))],
      [温度], [#uline(3em, cover.at("temperature", default: "")) ℃],
      [湿度], [#uline(3em, cover.at("humidity", default: "")) %]
    )

    v(1.5em)

    grid(
      columns: (auto, 1fr),
      column-gutter: 1em,
      row-gutter: 1.2em,
      [報告書提出],
      [
        (第1回目) #uline(3em, "") 年 #uline(2em, "") 月 #uline(2em, "") 日 #h(1em) $arrow.r.double$ #h(1em) 受理 / 要再提出 \
        (第2回目) #uline(3em, "") 年 #uline(2em, "") 月 #uline(2em, "") 日 #h(1em) $arrow.r.double$ #h(1em) 受理 / 要再提出
      ],
      [報告書受理日],
      [
        (最終) #h(1.6em) #uline(3em, "") 年 #uline(2em, "") 月 #uline(2em, "") 日
      ]
    )

    v(2em)

    [*報告書提出者の自己チェック欄 (できていれば□にチェックせよ)*]

    v(0.5em)
    grid(
      columns: (1fr, 1fr),
      row-gutter: 0.8em,
      [#checkbox(checked: true) 実験結果は示されているか?],
      [#checkbox(checked: true) 図表の書き方・まとめ方は適切か?],
      [#checkbox(checked: true) 考察は十分になされているか?],
      [#checkbox(checked: true) 演習問題はできているか?],
      [#checkbox(checked: true) レポートとしての体裁は適切か?]
    )

    v(1em)

    block(width: 100%, inset: 0pt)[
      *[注意]* \
      #h(1em) ・ 自己チェック欄が未記入のレポートは内容を見ずに返却する \
      #h(1em) ・ 自己チェック欄と内容に相違があるものは、その程度に応じて減点する
    ]

    v(1em)

    table(
      columns: (1fr, 1fr),
      rows: (auto, 1fr),
      inset: 8pt,
      stroke: 0.5pt,
      align: left + top,
      [*[報告書に対する教員の所見]*], [*[所見に対する報告者の回答]*],
      block(height: 220pt)[
        #checkbox() 図表の体裁に不備がある \
        ( #h(1fr) ) \
        #v(1em)
        #checkbox() 実験結果のまとめ方が適切でない \
        ( #h(1fr) ) \
        #v(1em)
        #checkbox() 結果に対する考察が不足している \
        ( #h(1fr) ) \
        #v(1em)
        #checkbox() 演習問題が解答されていない \
        ( #h(1fr) ) \
        #v(1em)
        #checkbox() レポートとしての体裁が整っていない \
        ( #h(1fr) ) \
        #v(1fr)
        #align(right)[裏面に続く]
      ],
      block(height: 220pt)[
        #v(1fr)
        #align(right)[裏面に続く]
      ]
    )
    
    pagebreak()
  }

  // --- ここから本文 ---

  // 実験題目（本文用）
  align(center)[
    #block(text(1em, subject))
    #block(text(weight: 700, 1.5em, title))
    #v(1em, weak: true)
  ]

  // 著者（本文用）
  pad(
    top: 0.5em,
    x: 2em,
    grid(
      columns: (1fr,) * calc.min(3, authors.len()),
      gutter: 1em,
      ..authors.map(author => align(center)[
        *#author.name*#footnote([#author.org -- #author.email])\
        #author.org
      ]),
    ),
  )

  // 本文
  set par(justify: true)

  body
}

// 引用ブロック
#let quoteblock(content) = block(
  fill: rgb("#f9f9f9"),
  stroke: 0.5pt + gray,
  inset: 10pt,
  radius: 6pt,
  width: 100%,
  content
)
