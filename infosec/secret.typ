#import "../template.typ": *

#show: project.with(
  subject: "2025年度 情報セキュリティ",
  title: "【課題４】秘密分散プロトコル",
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 (2025年度3年次編入生) 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

#set par(first-line-indent: (amount: 1em, all: true))

= 課題

素数 $p = 31$ 上の有限体において、以下の3次多項式を用いて分散された秘密情報 $s$ を復元する。

$
f(x) = s + a x + b x^2 + c x^3 space (mod space 31)
$

ここで秘密情報は $s = f(0)$ である。与えられた分散情報の表を用い、以下の2段階で値を求め、その整合性を確認する。

+ 学籍番号により指定された $x$ の組み合わせでの導出
+ 任意に選んだ $x$ の組み合わせでの検証

== (1) 指定された x の値による導出

=== 計算に使用する座標の決定

学籍番号の下3桁 $m = 505$ を用い、以下の手順で $x$ を決定する。基準値は $505 equiv 25 space (mod space 30)$ である。

この基準値に基づき $x$ を計算し、対応する $y$ を表から読み取ると、以下の4点が得られる。

#figure(
  caption: [指定された座標の決定],
  table(
    columns: 4,
    align: center,
    table.header([番号], [計算式], [$x$ の値], [$y$ の値]),
    [1], [$x = ((25 + 0) mod 30) + 1 = 26$], [26], [7],
    [2], [$x = ((25 + 7) mod 30) + 1 = 3$], [3], [27],
    [3], [$x = ((25 + 11) mod 30) + 1 = 7$], [7], [1],
    [4], [$x = ((25 + 17) mod 30) + 1 = 13$], [13], [5],
  )
)<CoordinateTable>

=== ラグランジュ補間による計算

秘密情報 $s$ は、ラグランジュ補間公式を用いて各点の寄与を合計することで求められる。ラグランジュ補間公式は以下の通りである。

$
s = sum_(j=1)^4 y_j L_j(0) space (mod space 31)
$

ここで、$L_j(0)$ はラグランジュ基底多項式の $x = 0$ での値であり、以下のように定義される。

$
L_j(0) = frac(-x_1, x_j - x_1) times frac(-x_2, x_j - x_2) times ... times frac(-x_(j-1), x_j - x_(j-1)) times frac(-x_(j+1), x_j - x_(j+1)) times ... times frac(-x_4, x_j - x_4)
$

ただし、$k != j$ である。より簡潔に表現すると、以下のようになる。

$
s = sum_(j=1)^4 y_j times frac(-x_1, x_j - x_1) times frac(-x_2, x_j - x_2) times frac(-x_3, x_j - x_3) times frac(-x_4, x_j - x_4) space (mod space 31)
$

ただし、各項において $k = j$ の場合は除く。

各項の計算過程は以下の通りである。

*① $x = 26, y = 7$ の項*

$
"係数" &= frac(-3 times (-7) times (-13), (26-3)(26-7)(26-13))\
&= frac(-273, 5681) equiv frac(6, 8) space (mod space 31) = 6 times 8^(-1) = 6 times 4 = 24\
"寄与" &= 7 times 24 = 168 equiv 13 space (mod space 31)
$

*② $x = 3, y = 27$ の項*

$
"係数" &= frac(-26 times (-7) times (-13), (3-26)(3-7)(3-13))\
&= frac(-2366, -920) equiv frac(21, 10) space (mod space 31) = 21 times 10^(-1) = 21 times 28 = 588 equiv 30 space (mod space 31)\
"寄与" &= 27 times 30 = 810 equiv 4 space (mod space 31)
$

*③ $x = 7, y = 1$ の項*

$
"係数" &= frac(-26 times (-3) times (-13), (7-26)(7-3)(7-13))\
&= frac(-1014, 456) equiv frac(9, 22) space (mod space 31) = 9 times 22^(-1) = 9 times 24 = 216 equiv 30 space (mod space 31)\
"寄与" &= 1 times 30 = 30 equiv 30 space (mod space 31)
$

*④ $x = 13, y = 5$ の項*

$
"係数" &= frac(-26 times (-3) times (-7), (13-26)(13-3)(13-7))\
&= frac(-546, -780) equiv frac(12, 26) space (mod space 31) = 12 times 26^(-1) = 12 times 6 = 72 equiv 10 space (mod space 31)\
"寄与" &= 5 times 10 = 50 equiv 19 space (mod space 31)
$

合計の計算は以下の通りである。

$
s = 13 + 4 + 30 + 19 = 66 equiv 4 space (mod space 31)
$

よって、(1) の解は $s = 4$ である。

== (2) 異なる x の組み合わせによる検証

計算結果の正しさを確認するため、他の $x$ の値を用いて再計算を行う。以下の座標を選択した。

#figure(
  caption: [検証用座標],
  table(
    columns: 2,
    align: center,
    table.header([$x$], [$y$]),
    [1], [10],
    [2], [26],
    [4], [19],
    [5], [8],
  )
)<VerificationTable>

同様の手順で各項を計算する。

*① $x = 1$ の項*

$
"係数" &= frac(-2 times (-4) times (-5), (1-2)(1-4)(1-5))\
&= frac(-40, -12) equiv frac(22, 19) space (mod space 31) = 22 times 18 = 396 equiv 24 space (mod space 31)\
"寄与" &= 10 times 24 = 240 equiv 23 space (mod space 31)
$

*② $x = 2$ の項*

$
"係数" &= frac(-1 times (-4) times (-5), (2-1)(2-4)(2-5))\
&= frac(-20, 6) equiv frac(11, 6) space (mod space 31) = 11 times 26 = 286 equiv 7 space (mod space 31)\
"寄与" &= 26 times 7 = 182 equiv 27 space (mod space 31)
$

*③ $x = 4$ の項*

$
"係数" &= frac(-1 times (-2) times (-5), (4-1)(4-2)(4-5))\
&= frac(-10, -6) equiv frac(21, 25) space (mod space 31) = 21 times 5 = 105 equiv 12 space (mod space 31)\
"寄与" &= 19 times 12 = 228 equiv 11 space (mod space 31)
$

*④ $x = 5$ の項*

$
"係数" &= frac(-1 times (-2) times (-4), (5-1)(5-2)(5-4))\
&= frac(-8, 12) equiv frac(23, 12) space (mod space 31) = 23 times 13 = 299 equiv 20 space (mod space 31)\
"寄与" &= 8 times 20 = 160 equiv 5 space (mod space 31)
$

合計の計算は以下の通りである。

$
s = 23 + 27 + 11 + 5 = 66 equiv 4 space (mod space 31)
$

この結果は (1) で導出した値と一致する。

== 結論

学籍番号により指定された条件、および任意の条件の双方において計算結果が一致した。以上より、求める秘密情報は以下の通りである。

*答え：$s = 4$*
