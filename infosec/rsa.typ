#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 情報セキュリティ",
  title: "【課題3】RSA暗号の数値例",
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 (2025年度3年次編入生) 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

#set par(first-line-indent: (amount: 1em, all: true))

= RSA暗号の具体例（M＝127）

== 素数 (p,q) の決定

学生番号の下３桁：(505)

- $a = 505 mod 10 = 5$
- $b = 505 mod 11 = 10$

表より

$
p = P_a = P_5 = 53, quad q = Q_b = Q_(10) = 97
$

== 公開鍵 ((n,e)) と秘密鍵 (d) の導出

1. 合同演算の法

$
n = p q = 53 times 97 = 5141
$

2. オイラー関数

$
phi(n) = (p-1)(q-1) = 52 times 96 = 4992
$

3. 公開指数 (e) の選択

$gcd(e, phi(n)) = 1$ を満たす小さい整数として

$
e = 5
$

を選ぶ（$4992$ は $5$ の倍数ではないので互いに素）。

4. 秘密指数 (d) の計算（拡張ユークリッドの互除法）

$
5 d equiv 1 ("mod" 4992)
$

を満たす $d$ を求める。

ユークリッドの互除法：

$
4992 &= 5 times 998 + 2 \
5 &= 2 times 2 + 1 \
2 &= 1 times 2 + 0
$

これを逆向きにたどる：

$
1 &= 5 - 2 times 2 \
&= 5 - (4992 - 5 times 998) times 2 \
&= 5 - 2 times 4992 + 5 times 1996 \
&= 5 times 1997 - 2 times 4992
$

よって

$
5 times 1997 equiv 1 ("mod" 4992)
$

となり、

$
d = 1997
$

を得る。

以上より、

- 公開鍵：$(n, e) = (5141, 5)$
- 秘密鍵：$d = 1997$

== 平文 (M=127) の暗号化

暗号文 $C$ は

$
C equiv M^e ("mod" n) = 127^5 ("mod" 5141)
$

冪剰余を段階的に計算する。

まず

$
127^2 &= 16129 \
16129 &= 5141 times 3 + 706
$

したがって

$
127^2 equiv 706 ("mod" 5141)
$

つぎに

$
127^4 &equiv 706^2 ("mod" 5141)\
706^2 &= 498436 \
498436 &= 5141 times 97 + 4900
$

なので

$
127^4 &equiv 4900 ("mod" 5141)
$

最後に

$
127^5 &equiv 127^4 * 127 equiv 4900 times 127 ("mod" 5141) \
4900 times 127 &= 622300 \
622300 &= 5141 times 121 + 239
$

よって

$
C equiv 239 ("mod" 5141)
$

*暗号文*

$
C = 239
$

== 暗号文 (C=239) の復号（通常の方法）

復号は

$
M' equiv C^d ("mod" n) = 239^1997 ("mod" 5141)
$

指数 $d$ の２進表示：

$
1997 = (11111001101)_2 = 1024 + 512 + 256 + 128 + 64 + 8 + 4 + 1
$

繰り返し２乗法で

$
C^(2^k) ("mod" 5141) quad (k=0, dots, 10)
$

を計算すると（C言語での`int`を使った計算）：

#figure(
  caption: [繰り返し２乗法による計算結果],
  table(
    columns: 2,
    align: center,
    [指数], [$239^("指数") equiv ("結果") ("mod" 5141)$],
    [1], [$239^1 equiv 239$],
    [2], [$239^2 equiv 239^2 equiv 570$],
    [4], [$239^4 equiv 570^2 equiv 1017$],
    [8], [$239^8 equiv 1017^2 equiv 948$],
    [16], [$239^16 equiv 948^2 equiv 4170$],
    [32], [$239^32 equiv 4170^2 equiv 2038$],
    [64], [$239^64 equiv 2038^2 equiv 4657$],
    [128], [$239^128 equiv 4657^2 equiv 2911$],
    [256], [$239^256 equiv 2911^2 equiv 1553$],
    [512], [$239^512 equiv 1553^2 equiv 680$],
    [1024], [$239^1024 equiv 680^2 equiv 4851$],
  )
)<RepeatSquareTable>

したがって

$
M' &equiv 239^1997 \
&equiv 239^1024 times 239^512 times 239^256 times 239^128 times 239^64 times 239^8 times 239^4 times 239^1 ("mod" 5141) \
&equiv 4851 times 680 times 1553 times 2911 times 4657 times 948 times 1017 times 239 ("mod" 5141)
$

これを順に掛けて法 $5141$ で簡約すると、

$
M' equiv 127 ("mod" 5141)
$

よって復号結果は

$
M' = 127
$

となり，元の平文 $M$ が正しく復元される。

= 中国剰余定理を用いた復号 (C=101)

同じ鍵 $(n, e, d)$ を用い，暗号文

$
C = 101
$

を復号する。ただし，法 $p$ および法 $q$ で別々に計算し，中国剰余定理（CRT）で結合する。

== 縮小指数 (d_p, d_q) の計算

RSA の性質より，

$
d_p equiv d ("mod" p-1), quad d_q equiv d ("mod" q-1)
$

- $p-1 = 52$ に対して：

$
d_p = 1997 mod 52 = 21
$

- $q-1 = 96$ に対して：

$
d_q = 1997 mod 96 = 77
$

よって

$
d_p = 21, quad d_q = 77
$

== 法 (p) と法 (q) での復号

=== (i) 法 (p=53) の計算

まず

$
C mod p = 101 mod 53 = 48
$

求めるのは

$
M_p equiv C^(d_p) equiv 48^21 ("mod" 53)
$

繰り返し２乗法：

#figure(
  caption: [法 $p=53$ での繰り返し２乗法の計算結果],
  table(
    columns: 2,
    align: center,
    [指数], [$48^("指数") equiv ("結果") ("mod" 53)$],
    [1], [$48^1 equiv 48$],
    [2], [$48^2 equiv 48^2 equiv 25$],
    [4], [$48^4 equiv 25^2 equiv 42$],
    [8], [$48^8 equiv 42^2 equiv 15$],
    [16], [$48^16 equiv 15^2 equiv 13$],
  )
)<ModPTable>

指数 $21 = 16 + 4 + 1$ なので，

$
48^21 &equiv 48^16 * 48^4 * 48^1 \
&equiv 13 times 42 times 48 ("mod" 53)
$

計算：

$
13 times 42 &= 546 equiv 16 ("mod" 53) \
16 times 48 &= 768 equiv 26 ("mod" 53)
$

（$53 times 10 = 530$, $546-530=16$；$53 times 14 = 742$, $768-742=26$）

したがって

$
M_p equiv 26 ("mod" 53)
$

=== (ii) 法 (q=97) の計算

$
C mod q = 101 mod 97 = 4
$

求めるのは

$
M_q equiv 4^77 ("mod" 97)
$

同様に繰り返し２乗法：

#figure(
  caption: [法 $q=97$ での繰り返し２乗法の計算結果],
  table(
    columns: 2,
    align: center,
    [指数], [$4^("指数") equiv ("結果") ("mod" 97)$],
    [1], [$4^1 equiv 4$],
    [2], [$4^2 equiv 4^2 equiv 16$],
    [4], [$4^4 equiv 16^2 equiv 62$],
    [8], [$4^8 equiv 62^2 equiv 61$],
    [16], [$4^16 equiv 61^2 equiv 35$],
    [32], [$4^32 equiv 35^2 equiv 61$],
    [64], [$4^64 equiv 61^2 equiv 35$],
  )
)<ModQTable>

指数 $77 = 64 + 8 + 4 + 1$ より，

$
4^77 &equiv 4^64 * 4^8 * 4^4 * 4^1 equiv 35 times 61 times 62 times 4 ("mod" 97) \
35 times 61 &= 2135 equiv 1 ("mod" 97)
$

（$97 times 22 = 2134$, $2135-2134=1$）

したがって

$
4^77 &equiv 1 times 62 times 4 equiv 248 ("mod" 97) \
248 &= 97 times 2 + 54
$

より

$
M_q equiv 54 ("mod" 97)
$

== 中国剰余定理による結合

ここまでで

$
M equiv 26 ("mod" 53), quad M equiv 54 ("mod" 97)
$

と分かったので，これを満たす $M$ を $0 <= M < 5141$ の範囲で求める。

まず

$
M = 26 + 53k quad (k in ZZ)
$

とおく。これを第二の合同式に代入する：

$
26 + 53k equiv 54 ("mod" 97)
$

$
53k equiv 28 ("mod" 97)
$

ここで $53$ の逆元を法 $97$ で求める。

$
53 times 11 &= 583 \
97 times 6 &= 582 \
53 times 11 - 97 times 6 &= 1
$

したがって

$
53^(-1) equiv 11 ("mod" 97)
$

両辺に $11$ を掛ける：

$
k &equiv 11 times 28 ("mod" 97) \
11 times 28 &= 308 \
308 &= 97 times 3 + 17 \
k &equiv 17 ("mod" 97)
$

最小の非負解として $k=17$ をとると，

$
M = 26 + 53 times 17 = 26 + 901 = 927
$

確認：

$
927 mod 53 = 26, quad 927 mod 97 = 54
$

となり，両方の条件を満たす。

よって復号結果は

$
M = 927
$

= C言語での`int`を使った計



@CProgram の通りに、C言語で計算を行い結果 @CProgramResult を確かめた。

#figure(
  caption: [C言語での`int`を使った計算用のソースコード],
  sourcefile(read("rsa.c"), file:"rsa.c")
)<CProgram>

#figure(
  caption: [C言語での`int`を使った計算用のソースコードの実行結果],
  sourcecode(```
$ ./rsa.out  
=== RSA パラメータの計算 ===
学籍番号                        : 23122505
下3桁 (ID % 1000)               : 505
a = 下3桁 % 10                  : 5
b = 下3桁 % 11                  : 10
p = P[a]                        : 53
q = Q[b]                        : 97
n = p * q                       : 5141
phi = (p-1)(q-1)                : 4992
公開指数 e                      : 5
秘密指数 d                      : 1997

=== (1) 教科書 RSA による M = 127 の暗号化と復号 ===
平文 M                          : 127
暗号文 C1 = M^e mod n           : 239
復号結果 M_dec = C1^d mod n     : 127

=== (2) C = 101 の CRT を用いた復号 ===
暗号文 C2                       : 101
dp = d mod (p-1)                : 21
dq = d mod (q-1)                : 77
Mp = C2^dp mod p                : 26
Mq = C2^dq mod q                : 54
p の逆元 (p^{-1} mod q)         : 11
CRT で求めた係数 t              : 17
CRT による復号結果 M2           : 927
  ```),
)<CProgramResult>