#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 プロジェクト実習II",
  title: "システム・制御 第1週・第2週レポート",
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


= 練習問題

== 練習問題1

#sourcecode[```
--> A1=[1 2 3; 4 5 6]

 A1 = [2x3 double]

   1.   2.   3.
   4.   5.   6.

--> A1(2,:)=2*A1(1,:)

 A1 = [2x3 double]

   1.   2.   3.
   2.   4.   6.
```]

== 練習問題2

#sourcecode[```
--> w=[3 8 6 2 10]

 w = [1x5 double]

   3.   8.   6.   2.   10.

--> sizeofw=size(w)

 sizeofw = [1x2 double]

   1.   5.

--> [_,A2]=max(w(1:sizeofw(2)-1))

 A2 = 

   2.
```]

== 練習問題3

#sourcecode[```
--> A=[0 0; 0 1]

 A = [2x2 double]

   0.   0.
   0.   1.

--> B=[2 0; 0 3]

 B = [2x2 double]

   2.   0.
   0.   3.

--> Q=diag([1 1])

 Q = [2x2 double]

   1.   0.
   0.   1.

--> R=Q

 R = [2x2 double]

   1.   0.
   0.   1.

--> B2=B*inv(R)*B'

 B2 = [2x2 double]

   4.   0.
   0.   9.

--> ricatti(A,B2,Q,'c')

未定義の変数: ricatti

--> riccati(A,B2,Q,'c')

 ans = [2x2 double]

   0.5   0.       
   0.    0.4624753

--> A3=riccati(A,B2,Q,'c')

 A3 = [2x2 double]

   0.5   0.       
   0.    0.4624753
```]

== 練習問題4

#sourcecode[```
--> x1=[-5:0.1:5];

--> x2=[-5:0.1:5];

--> x1m=x1'*ones(1,length(x2));

--> x2m=ones(length(x1),1)*x2;

--> y=exp(x1m)+exp(x2m);

--> plot3d(x1,x2,y)
```]

#image(
  "figs/exp.png",
)

== 練習問題5

#image(
  "figs/system.png",
)

#image(
  "figs/chart.png",
  width: 90%
)


= 線形最適化 (テキスト9.1.1)

== 問1

以下の標準形で与えられる線形計画問題を解く。

$
min f = -x_1-2x_2\
s.t. x_1+3x_2+x_3 = 9\
2x_1+x_2+x_4 = 8\
x_1, x_2, x_3, x_4 >= 0
$

このとき、タブロー$T$は以下のようになる。

$
T := mat(-1, -2, 0, 0, 0; 1, 3, 1, 0, 9; 2, 1, 0, 1, 8)
$

=== ソースコード

#sourcecode[```matlab
// 初期のタブローを設定
T = [-1 -2 0 0 0; 1 3 1 0 9; 2 1 0 1 8]
sizeT = size(T);
while min( T(1,1:sizeT(2)-1) ) < 0 do
// ... あとは問2と同じ ...
```]

=== 実行結果

下記の通り、最適解は $x_1 = 3, x_2 = 2$ となった。

#sourcecode[```
 T = [3x5 double]
  -0.3333333   0.   0.6666667   0.   6.
   0.3333333   1.   0.3333333   0.   3.
   1.6666667   0.  -0.3333333   1.   5.
 T = [3x5 double]
   0.   0.   0.6   0.2   7.
   0.   1.   0.4  -0.2   2.
   1.   0.  -0.2   0.6   3.
```]

なお、実行可能解$(x_1,x_2,x_3,x_4)$は、各タブロー$T$の更新で$(0,0,9,8) arrow.r (0,3,0,5) arrow.r (3,2,0,0)$のように遷移した。

== 問2

以下の標準形で与えられる線形計画問題を解く。

$
min f = -2x_1-x_2\
s.t. x_1+5x_2+x_3 = 50\
3x_1+4x_2+x_4 = 60\
2x_1+3x_2+x_5 = 34\
x_1+x_2+x_6 = 14\
5x_1+x_2+x_7 = 50\
x_1, x_2, x_3, x_4, x_5, x_6, x_7 >= 0
$

このとき、タブロー$T$は以下のようになる。

$
T := mat(-2, -1, 0, 0, 0, 0, 0, 0; 1, 5, 1, 0, 0, 0, 0, 50; 3, 4, 0, 1, 0, 0, 0, 60; 2, 3, 0, 0, 1, 0, 0, 34; 1, 1, 0, 0, 0, 1, 0, 14; 5, 1, 0, 0, 0, 0, 1, 50)
$

=== ソースコード

#sourcecode[```matlab
// 初期のタブローを設定
T=[-2 -1 0 0 0 0 0 0; 1 5 1 0 0 0 0 50; 3 4 0 1 0 0 0 60; 2 3 0 0 1 0 0 34; 1 1 0 0 0 1 0 14; 5 1 0 0 0 0 1 50]
sizeT = size(T);
while min( T(1,1:sizeT(2)-1) ) < 0 do
// まず j* を求める．
[jstar_value,jstar_index]=min(T(1,:)); // ループの条件から、必ず負の数になる

// 次に i* を求める．
b_column = T(2:sizeT(1),sizeT(2));
jstar_column = T(2:sizeT(1),jstar_index);
quotient_b_column = b_column;
for k=1:sizeT(1)-1 do
    quotient_b_column(k) = quotient_b_column(k) / jstar_column(k);
end
istar_value=0;
istar_index=0;
[asc_quotient_b_column_value,asc_quotient_b_column_index]=gsort(quotient_b_column,'g','i');
for k=1:size(quotient_b_column,1) do
    if asc_quotient_b_column_value(k) > 0 then
        istar_value=asc_quotient_b_column_value(k);
        istar_index=asc_quotient_b_column_index(k);
        break
    end
end
istar_index=istar_index+1; // b_columnはTの先頭行を含まないため
// 最後にタブローを更新する
T_istarjstar = T(istar_index,jstar_index);
for k=1:sizeT(2) do
    T(istar_index,k) = T(istar_index,k)/T_istarjstar; // i*行の各要素をT_i*j*で割る
end
prev_T=T;
for i=1:sizeT(1) do
    if i==istar_index then
        // 何もしない
    else
        for j=1:sizeT(2) do
            T(i,j)=prev_T(i,j)-prev_T(istar_index,j)*prev_T(i,jstar_index);
        end
    end
end
T // 更新したタブローを表示
end
```]

=== 実行結果

下記の通り、最適解は $x_1 = 9, x_2 = 5$ となった。

#sourcecode[```
 T = [6x8 double]
   0.  -0.6   0.   0.   0.   0.   0.4   20.
   0.   4.8   1.   0.   0.   0.  -0.2   40.
   0.   3.4   0.   1.   0.   0.  -0.6   30.
   0.   2.6   0.   0.   1.   0.  -0.4   14.
   0.   0.8   0.   0.   0.   1.  -0.2   4. 
   1.   0.2   0.   0.   0.   0.   0.2   10.
 T = [6x8 double]
   0.   0.   0.   0.   0.   0.75   0.25   23.
   0.   0.   1.   0.   0.  -6.     1.     16.
   0.   0.   0.   1.   0.  -4.25   0.25   13.
   0.   0.   0.   0.   1.  -3.25   0.25   1. 
   0.   1.   0.   0.   0.   1.25  -0.25   5. 
   1.   0.   0.   0.   0.  -0.25   0.25   9. 
```]

なお、実行可能解$(x_1,x_2,x_3,x_4,x_5,x_6,x_7)$は、各タブロー$T$の更新で$(0,0,50,60,34,14,50) arrow.r (10,0,40,50,34,4,0) arrow.r (9,5,0,0,0,0,0)$のように遷移した。
また、実行可能解は@Region2 のように、実行可能領域の頂点を結ぶ線分上を移動した。

#figure(
  image("figs/region2.png", width: 50%),
  caption: "問2の実行可能領域と解の遷移",
)<Region2>


== 問3

問2と同じ線形計画問題を解く。
ただし、非基底変数から基底変数に変更する決定変数を、最
適解とならない要因となった負の数の中の最小値ではなく、2番目に小さい負の数 -- 負の数が
1 つしかない場合は，その 1 つしかない負の数を選ぶように変更して解く。

=== ソースコード

#sourcecode[```matlab
// 初期のタブローを設定
T=[-2 -1 0 0 0 0 0 0; 1 5 1 0 0 0 0 50; 3 4 0 1 0 0 0 60; 2 3 0 0 1 0 0 34; 1 1 0 0 0 1 0 14; 5 1 0 0 0 0 1 50]
sizeT = size(T);
while min( T(1,1:sizeT(2)-1) ) < 0 do
// まず j* を求める．
top_row=T(1,:);

[asc_top_row_value,asc_top_row_index]=gsort(top_row,'g','i');
jstar_value = asc_top_row_value(1); // ループの条件から、必ず負の数になる
jstar_index = asc_top_row_index(1);
if asc_top_row_value(2) < 0 then
    jstar_value = asc_top_row_value(2);
    jstar_index = asc_top_row_index(2);
end

// 次に i* を求める．
b_column = T(2:sizeT(1),sizeT(2));
jstar_column = T(2:sizeT(1),jstar_index);
quotient_b_column = b_column;
for k=1:sizeT(1)-1 do
    quotient_b_column(k) = quotient_b_column(k) / jstar_column(k);
end
istar_value=0;
istar_index=0;
[asc_quotient_b_column_value,asc_quotient_b_column_index]=gsort(quotient_b_column,'g','i');
for k=1:size(quotient_b_column,1) do
    if asc_quotient_b_column_value(k) > 0 then
        istar_value=asc_quotient_b_column_value(k);
        istar_index=asc_quotient_b_column_index(k);
        break
    end
end
istar_index=istar_index+1; // b_columnはTの先頭行を含まないため
// 最後にタブローを更新する
T_istarjstar = T(istar_index,jstar_index);
for k=1:sizeT(2) do
    T(istar_index,k) = T(istar_index,k)/T_istarjstar; // i*行の各要素をT_i*j*で割る
end
prev_T=T;
for i=1:sizeT(1) do
    if i==istar_index then
        // 何もしない
    else
        for j=1:sizeT(2) do
            T(i,j)=prev_T(i,j)-prev_T(istar_index,j)*prev_T(i,jstar_index);
        end
    end
end
T // 更新したタブローを表示
end
```]

=== 実行結果

#sourcecode[```
 T = [6x8 double]
  -1.8   0.   0.2   0.   0.   0.   0.   10.
   0.2   1.   0.2   0.   0.   0.   0.   10.
   2.2   0.  -0.8   1.   0.   0.   0.   20.
   1.4   0.  -0.6   0.   1.   0.   0.   4. 
   0.8   0.  -0.2   0.   0.   1.   0.   4. 
   4.8   0.  -0.2   0.   0.   0.   1.   40.
 T = [6x8 double]
   0.   0.  -0.5714286   0.   1.2857143   0.   0.   15.142857
   0.   1.   0.2857143   0.  -0.1428571   0.   0.   9.4285714
   0.   0.   0.1428571   1.  -1.5714286   0.   0.   13.714286
   1.   0.  -0.4285714   0.   0.7142857   0.   0.   2.8571429
   0.   0.   0.1428571   0.  -0.5714286   1.   0.   1.7142857
   0.   0.   1.8571429   0.  -3.4285714   0.   1.   26.285714
 T = [6x8 double]
   0.   0.   0.   0.  -1.   4.    0.   22.
   0.   1.   0.   0.   1.  -2.    0.   6. 
   0.   0.   0.   1.  -1.  -1.    0.   12.
   1.   0.   0.   0.  -1.   3.    0.   8. 
   0.   0.   1.   0.  -4.   7.    0.   12.
   0.   0.   0.   0.   4.  -13.   1.   4. 
 T = [6x8 double]
   0.   0.   0.   0.   0.   0.75   0.25   23.
   0.   1.   0.   0.   0.   1.25  -0.25   5. 
   0.   0.   0.   1.   0.  -4.25   0.25   13.
   1.   0.   0.   0.   0.  -0.25   0.25   9. 
   0.   0.   1.   0.   0.  -6.     1.     16.
   0.   0.   0.   0.   1.  -3.25   0.25   1.
```]

なお、実行可能解$(x_1,x_2,x_3,x_4,x_5,x_6,x_7)$は、各タブロー$T$の更新で

$
vec(0,0,50,60,34,14,50)^T arrow.r vec(0,10,0,20,4,4,40)^T arrow.r vec(2.8571,9.4286,0,13.7143,0,1.7143,26.2857)^T arrow.r vec(8,6,12,12,0,0,4)^T arrow.r vec(9,5,0,0,0,0,0)^T
$

のように遷移した。
また、実行可能解は@Region2 のように、実行可能領域の頂点を結ぶ線分上を移動した。


#figure(
  image("figs/region3.png", width: 50%),
  caption: "問3の実行可能領域と解の遷移",
)<Region3>

== 考察

@Region2 と@Region3 から、シンプレックス法が実行可能領域の凸多角形の頂点を探索していることが確認できた。

また、問2と問3の実行可能解の遷移を比較すると、今回の標準形に対しては、問2の解法の方が解の遷移が少なく、より早く最適解に到達していることが示せた。その際、$x_1x_2$平面で、実行可能領域の多角形を初期解から最適解まで、頂点をそれぞれ異なる周り方 -- 問2は反時計回り、問3は時計回りで辿っていることがわかった。

この結果に対する理由として、
- シンプレックス法では、各更新で目的関数$f$が必ず減少する方向に解が更新されること
  - 過去に取った解に戻らない
- 基底変数が2つ($x_1,x_2$)であるため、2次元の実行可能領域の頂点に隣り合う頂点は2つしかないこと
  - 初期解から最適解への道は2つしかない
が考えられる。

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

=== $u_1(t) = 5 sin t$と$u_2(t) = 2 sin 10 t$の結果の和の場合

#figure(
  image("figs/912-3-2.png",width: 70%),
  caption: [$u_1(t) = 5 sin t$と$u_2(t) = 2 sin 10 t$の結果の和の場合のシミュレーションのブロック線図]
)<912-3-2>

#figure(
  image("figs/912-3-2-graph.png",width: 70%),
  caption: [$u_1(t) = 5 sin t$と$u_2(t) = 2 sin 10 t$の結果の和の場合のシミュレーションのグラフ]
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

=== $bold(x^*)=vec(pi,0)$周りで線形化した、$u_1(t) = 5 sin t$と$u_2(t) = 2 sin 10 t$の結果の和の場合

#figure(
  image("figs/912-3-4.png",width: 70%),
  caption: [$bold(x^*)=vec(pi,0)$周りで線形化した、$u_1(t) = 5 sin t$と$u_2(t) = 2 sin 10 t$の結果の和の場合のシミュレーションのブロック線図]
)<912-3-4>

#figure(
  image("figs/912-3-4-graph.png",width: 70%),
  caption: [$bold(x^*)=vec(pi,0)$周りで線形化した、$u_1(t) = 5 sin t$と$u_2(t) = 2 sin 10 t$の結果の和の場合のシミュレーションのグラフ]
)<912-3-4-graph>

=== 考察

線形システムでは、2通りの入力$u_1(t)$と$u_2(t)$について、
$
y(u_1(t)+u_2(t))=y(u_1(t))+y(u_2(t))
$
という性質が成り立つ。

実際、@912-3-3-graph と @912-3-4-graph を見ると、$bold(x^*)=vec(pi,0)$周りで線形化した場合のグラフは、線形化済みの$u_1(t) = 5 sin t$と$u_2(t) = 2 sin 10 t$の結果の和の場合のグラフと一致していた。

対して、非線形システムでは、これは必ずしも満たされない。

実際、@912-3-1-graph と @912-3-2-graph を見ると、$u_1(t) = 5 sin t$と$u_1(t) = 2 sin 10 t$の結果の和の場合のグラフは、$u_1(t) = 5 sin t + 2 sin 10 t$の場合のグラフと一致していなかった。

また、@912-3-1-graph と @912-3-3-graph を見ると、非線形の前者では入力の低周波$omega_1 = 1 "[rad/s]"$と高周波$omega_2 = 10 "[rad/s]"$の周波数の成分が両方出力に現れているのに対し、後者では低周波$omega_1 = 1 "[rad/s]"$の成分のみが出力に現れていた。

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



