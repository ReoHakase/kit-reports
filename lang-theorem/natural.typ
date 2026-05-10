#import "../template.typ": *

#show: project.with(
  subject: "2025年度 プログラミング言語論",
  title: "課題：式の簡単化",
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

#set par(first-line-indent: (amount: 1em, all: true))


= 前提となる自然数型の演算子と等式

- $"pred" 0 = 0$
- $("succ" n) + m = "succ" (n + m)$
- $0 + n = n$
- $n > m = m < n$
- $"succ" n < "succ" m = n < m$
- $0 < 0 = "false"$

= 課題：式の簡単化

$ "succ" "pred" 0 + "succ" 0 > "succ succ" 0 $

= 解答

上記の等式を用い、以下の手順で式を変形する。

*1. 項 $"pred" 0$ の展開*

等式 $"pred" 0 = 0$ を適用する。

$ "succ" 0 + "succ" 0 > "succ succ" 0 $

*2. 加算 $+$ の展開*

左辺の加算を行う。まず、等式 $("succ" n) + m = "succ" (n + m)$ を、$n=0$、$m="succ" 0$ として適用する。

$ "succ" (0 + "succ" 0) > "succ succ" 0 $

次に、括弧内の加算について、等式 $0 + n = n$ を、$n="succ" 0$ として適用する。

$ "succ" ("succ" 0) > "succ succ" 0 $ \
$ "succ succ" 0 > "succ succ" 0 $

*3. 比較演算 $>$ の展開*

等式 $n > m = m < n$ を適用し、不等号を $<$ の形に変換する。

$ "succ succ" 0 < "succ succ" 0 $

*4. 比較演算 $<$ の簡約*

等式 $"succ" n < "succ" m = n < m$ を繰り返し適用する。

1回目：
$ "succ" 0 < "succ" 0 $

2回目：
$ 0 < 0 $

*5. 最終値の確定*

等式 $0 < 0 = "false"$ を適用する。

$ "false" $

以上より、与えられた式の結果は *false* である。
