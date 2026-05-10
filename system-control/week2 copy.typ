#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 プロジェクト実習II",
  title: "システム・制御 第1週・第2週レポート",
  dates: ("2025年4月18日 (金)"),
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

= 目的

様々な問題や事象を工学的に取り扱うとき，それらを
システムとして捉えて取り扱うという考え方は重要であ
る。また，制御はシステムの代表的な応用例の一つとし
て知られている。そこで本実習では，システムの最適化，
設計，解析，性能評価などの各手順を経験し，システム工
学的なセンスを養う。また，これを通じて，システムと制
御におけるいくつかの手法を体得する。
具体的には，まず線形最適化，システム，制御に関する
基礎的な実習を行う。次に，ベンチマーク的な問題であ
る倒立振子制御システムの設計を通して，より実践的な
実習を行う。これらを通して，上記の目的を達成する。

= 9.1.2

== 問1

1入力2出力の非線形システムを考える。

$
dot(x_1) = x_2 + u_1\
dot(x_2) = 6 sin(x_1) - 5 x_2\
y_1 = x_1\
y_2 = x_2
$

これの平衡状態$bold(x^*)=vec(x_1^*,x_2^*)$について、$0 <= x_1^* < 2 pi$とするとき、

$
dot(x_1^*) = x_2^* + u_1^* = 0\
dot(x_2^*) = 6 sin(x_1^*) - 5 x_2^* = 0\
$

従って、

$
bold(x^*)=vec(pi, 0),vec(0,0)
$

この時、この非線形システムのシミュレーターは @912-1 のようになる。

また、2つの平衡状態を初期値として実行した結果は @912-1-pi0 と @912-1-00 のようになる。
平衡状態を初期値としているため、計算通りどちらも変化がなく安定していることが示せた。

#figure(
  image("figs/912-1.png",width: 70%),
  caption: [非線形システムのブロック線図]
)<912-1>

#figure(
  image("figs/912-1-graph-pi0.png",width: 70%),
  caption: [$(x_1,x_2)=(pi,0)$を初期値とした時のシミュレーション結果]
)<912-1-pi0>

#figure(
  image("figs/912-1-graph00.png",width: 70%),
  caption: [$(x_1,x_2)=(0,0)$を初期値とした時のシミュレーション結果]
)<912-1-00>

== 問2

非線形システムを平衡状態のまわりで近似した線形システムを平衡状態ごとに求めた。
右辺を $f_2$，すなわち $f_2 = 6 sin x_1 − 5x_2$ とし，$f_2$ を
線形に近似したものを $g_2, h_2$ とするとき、Scilab を用いて、$f_2, g_2, h_2$ のグラフ
を描いた。

=== $f_2=6 sin(Delta x_1)-5 Delta x_2$

グラフは @912-2-f2 のように、傾いたsin波のような形をしていた。
そのことから、平衡状態になる$x_1^*$は$pi,0$の他にも無数にあることが視覚的に示せた。

#sourcecode[```
delta_x1 = [-10:0.1:10];
delta_x2 = [-10:0.1:10];
delta_x1_m = delta_x1'*ones(1,length(delta_x2));
delta_x2_m = ones(length(delta_x1),1)*delta_x2;
f2=6*sin(delta_x1_m)-5*delta_x2_m;
g2=6*delta_x1_m-5*delta_x2_m;
h2=-6*delta_x1_m-5*delta_x2_m;
clf;
plot3d(delta_x1,delta_x2,f2)
```]

#figure(
  image("figs/912-2-f2.png",width: 70%),
  caption: [$Delta x_1, Delta x_2$に対する$f_2$のグラフ]
)<912-2-f2>

=== $g_2=6 Delta x_1-5 Delta x_2$ ($(x_1,x_2)=(0,0)$周りでの線形近似)

グラフは @912-2-g2 のように、$f_2$ のグラフの$(0,0)$を原点として、$(0,0)$での傾きを持つ平面となっていた。

#sourcecode[```
...前略...
plot3d(delta_x1,delta_x2,g2)
```]

#figure(
  image("figs/912-2-g2.png",width: 70%),
  caption: [$Delta x_1, Delta x_2$に対する$g_2$のグラフ]
)<912-2-g2> 

=== $h_2=-6 Delta x_1-5 Delta x_2$ ($(x_1,x_2)=(pi,0)$周りでの線形近似)

グラフは @912-2-h2 のように、$f_2$ のグラフの$(pi,0)$を原点として、$(pi,0)$での傾きを持つ平面となっていた。$g_2$ とは$x_1$の係数の符号が逆になっている。

#sourcecode[```
...前略...
plot3d(delta_x1,delta_x2,h2)
```]

#figure(
  image("figs/912-2-h2.png",width: 70%),
  caption: [$Delta x_1, Delta x_2$に対する$h_2$のグラフ]
)<912-2-h2>

== 問3

=== $u_1(t) = 5 sin t + 2 sin 10 t, x_1(0) = 1, x_2(0) = 0$の場合

#figure(
  image("figs/912-3-1.png",width: 70%),
  caption: [$u_1(t) = 5 sin t + 2 sin 10 t, x_1(0) = 1, x_2(0) = 0$の場合のシミュレーションのブロック線図]
)<912-3-1>

#figure(
  image("figs/912-3-1-graph.png",width: 70%),
  caption: [$u_1(t) = 5 sin t + 2 sin 10 t, x_1(0) = 1, x_2(0) = 0$の場合のシミュレーションのグラフ]
)<912-3-1-graph>

=== $u_1(t) = 5 sin t$と$u_1(t) = 2 sin 10 t$の結果の和の場合

#figure(
  image("figs/912-3-2.png",width: 70%),
  caption: [$u_1(t) = 5 sin t$と$u_1(t) = 2 sin 10 t$の結果の和の場合のシミュレーションのブロック線図]
)<912-3-2>

#figure(
  image("figs/912-3-2-graph.png",width: 70%),
  caption: [$u_1(t) = 5 sin t$と$u_1(t) = 2 sin 10 t$の結果の和の場合の場合のシミュレーションのグラフ]
)<912-3-2-graph>

=== $bold(x^*)=vec(pi,0)$周りで線形化した場合

#figure(
  image("figs/912-3-3.png",width: 70%),
  caption: [$bold(x^*)=vec(pi,0)$周りで線形化した場合のシミュレーションのブロック線図]
)<912-3-3>

#figure(
  image("figs/912-3-3-graph.png",width: 70%),
  caption: [$bold(x^*)=vec(pi,0)$周りで線形化した場合のシミュレーションのグラフ]
)<912-3-3-graph>

=== 考察

線形システムでは、2通りの入力$u_1(t)$と$u_2(t)$について、
$
y(u_1(t)+u_2(t))=y(u_1(t))+y(u_2(t))
$
という性質が成り立つ。

対して、非線形システムでは、これは必ずしも満たされない。

実際、@912-3-1-graph と @912-3-2-graph を見ると、$u_1(t) = 5 sin t$と$u_1(t) = 2 sin 10 t$の結果の和の場合のグラフは、$u_1(t) = 5 sin t + 2 sin 10 t$の場合のグラフと一致していない。

また、@912-3-1-graph と @912-3-3-graph を見ると、非線形の前者では入力の低周波$omega_1 = 1 "[rad/s]"$と高周波$omega_2 = 10 "[rad/s]"$の周波数の成分が両方出力に現れているのに対し、後者では低周波$omega_1 = 1 "[rad/s]"$の成分のみが出力に現れている。

== 問4

各線形システムの行列 A の固有値を求めることにより内部安定性を調べた。
次に、線形システムのそれぞれに対して $u_1=0$ としたシミュレータをxcosで作成し、初期値を $Delta x_1(0) = 1, Delta x_2(0) = 0$ としたシミュレーションを行った。


=== $bold(x^*)=vec(pi,0)$周りで線形化した場合

行列Aの固有値は全て負の値を取る。

$
A = mat(0, 1; -6, -5), det(s I-A)=0 arrow s=-2,-3
$

#figure(
  image("figs/912-4-pi0.png",width: 70%),
  caption: [$bold(x^*)=vec(pi,0)$周りで線形化した場合のシミュレーションのブロック線図]
)<912-4-pi0>

#figure(
  image("figs/912-4-pi0-graph.png",width: 70%),
  caption: [$bold(x^*)=vec(pi,0)$周りで線形化した場合のシミュレーションのグラフ]
)<912-4-pi0-graph>

=== $bold(x^*)=vec(0,0)$周りで線形化した場合

行列Aの固有値は正の値が含まれる。

$
A = mat(0, 1; 6, -5), det(s I-A)=0 arrow s=-6,1
$

#figure(
  image("figs/912-4-00.png",width: 70%),
  caption: [$bold(x^*)=vec(0,0)$周りで線形化した場合のシミュレーションのブロック線図]
)<912-4-00>

#figure(
  image("figs/912-4-00-graph.png",width: 70%),
  caption: [$bold(x^*)=vec(0,0)$周りで線形化した場合のシミュレーションのグラフ]
)<912-4-00-graph>

=== 考察

行列Aの固有値が全て負の値を取る場合、線形システムは内部安定であるため、 @912-4-pi0-graph のように、平衡状態に収束する。

行列Aの固有値が正の値を取る場合、線形システムは内部不安定であるため、 @912-4-00-graph のように、発散してしまう。

== 問5

問1で作成した非線形システムのシミュレータで初期値を $x_1(0) = 1, x_2(0) = 0$ としたシミュレーションを行った。

#figure(
  image("figs/912-5.png",width: 70%),
  caption: [問5のシミュレーションのグラフ]
)<912-5>

@912-5 のグラフを見ると、$(x_1,x_2) arrow (pi,0)$に収束していることがわかる。この非線形システムは2つの平衡状態
$
bold(x^*)=vec(pi, 0),vec(0,0)
$
が存在するが、前者の$(pi,0)$周りの線形化システムは内部安定であり、後者の$(0,0)$周りの線形化システムは内部不安定である。

このことから、今回のシミュレーションでは、内部安定な平衡状態$(pi,0)$に収束したものと考えられる。



