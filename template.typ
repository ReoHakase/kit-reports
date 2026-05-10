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

  // 実験題目
  align(center)[
    #block(text(1em, subject))
    #block(text(weight: 700, 1.5em, title))
    #v(1em, weak: true)
  ]

  // 著者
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