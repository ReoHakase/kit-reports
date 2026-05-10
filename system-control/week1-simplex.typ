#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 プロジェクト実習II",
  title: "システム・制御 第1週レポート",
  dates: ("2025年4月11日 (金)"),
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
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
