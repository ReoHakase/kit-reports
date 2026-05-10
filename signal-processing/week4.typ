#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 プロジェクト実習II",
  title: "信号処理 第4週レポート",
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

= 目的

#h(1em)ディジタル信号処理による映像・画像の圧縮符号化に関する基礎的な考え⽅やスキルを習得することを⽬的とする。

第 4 週は， 2 次元離散コサイン変換(Discrete Cosine Transform, DCT)と周波数領域でのフィルタリングを扱う．

= 【Scilab 実習 3】 

== (1)

周波数領域でのフィルタリングは，8×8DCT
ブロックから特定の周波数成分を削減する圧縮符号化と⾒なせる．フィルタ例 LCF,
HCF について，原画像の 8×8 画素ブロック
に対するフィルタ通過後の DCT ブロックの
圧縮率を求めよ．議論を単純化するため，空
間領域の 1 画素，周波数領域の 1 成分はどち
らも 8 ビットとする．

=== LCF

低周波カットフィルター (LCF):
$ F_"LCF" := mat(
  0, 0, 1, 1, 1, 1, 1, 1;
  0, 1, 1, 1, 1, 1, 1, 1;
  1, 1, 1, 1, 1, 1, 1, 1;
  1, 1, 1, 1, 1, 1, 1, 1;
  1, 1, 1, 1, 1, 1, 1, 1;
  1, 1, 1, 1, 1, 1, 1, 1;
  1, 1, 1, 1, 1, 1, 1, 1;
  1, 1, 1, 1, 1, 1, 1, 1
) $

=== EXF

謎のフィルター (EXF):
$ F_"EXF" := mat(
  1, 1, 1, 0, 0, 0, 0, 0;
  1, 1, 1, 0, 0, 0, 0, 0;
  1, 1, 1, 0, 0, 0, 0, 0;
  1, 1, 1, 0, 0, 0, 0, 0;
  1, 1, 1, 0, 0, 0, 0, 0;
  1, 1, 1, 0, 0, 0, 0, 0;
  1, 1, 0, 0, 0, 0, 0, 0;
  1, 0, 0, 0, 0, 0, 0, 0
) $

=== HCF

高周波カットフィルター (HCF):
$ F_"HCF" := mat(
  1, 1, 1, 1, 1, 1, 1, 1;
  1, 1, 1, 1, 1, 1, 1, 0;
  1, 1, 1, 1, 1, 1, 0, 0;
  1, 1, 1, 1, 1, 0, 0, 0;
  1, 1, 1, 1, 0, 0, 0, 0;
  1, 1, 1, 0, 0, 0, 0, 0;
  1, 1, 0, 0, 0, 0, 0, 0;
  1, 0, 0, 0, 0, 0, 0, 0
) $


まず、元の空間領域の画素ブロックのビット長は、

$
  (8 times 8) times 8["bit"] = 512["bit"]
$

=== LCFの圧縮率

LCFフィルター適用後の周波数領域のブロックのビット長は、

$
  "(LCFフィルター行列中の通過を表す1の数)" times 8["bit"] = 61 times 8["bit"] = 488["bit"]
$

したがって、圧縮率は、

$
  1 - ( 488["bit"] ) / ( 512["bit"] ) = 0.046875 = 4.6875[%]
$

=== EXFの圧縮率

EXFフィルター適用後の周波数領域のブロックのビット長は、

$
  "(EXFフィルター行列中の通過を表す1の数)" times 8["bit"] = 21 times 8["bit"] = 168["bit"]
$

したがって、圧縮率は、

$
  1 - ( 168["bit"] ) / ( 512["bit"] ) = 0.671875 = 67.1875[%]
$

=== HCFの圧縮率

HCFフィルター適用後の周波数領域のブロックのビット長は、

$
  "(HCFフィルター行列中の通過を表す1の数)" times 8["bit"] = 36 times 8["bit"] = 288["bit"]
$

したがって、圧縮率は、

$
  1 - ( 288["bit"] ) / ( 512["bit"] ) = 0.4375 = 43.75[%]
$

== (2)

LCF, HCF の適⽤結果について，原画像と処
理画像の⽬視⽐較とヒストグラムの⽐較に
基づいて，画質が維持できるフィルタはどち
らかを理由を付けて説明せよ．ここでのヒス
トグラム⽐較は，画質がどの程度維持できて
いるかをヒストグラムの類似度から確認す
ることが⽬的であり，実習 2 のような画素値
の偏りは評価⽬的でないことに注意せよ。

@HCFResult, @LCFResult に、`glasses.png`にそれぞれHCF, LCFを適用した結果を示す。

HCFでは、高周波成分が削除されているため、画像がぼやけているが、全体の画素値の分布は維持されている。

LCFでは、低周波成分が削除されているため、ブロック内の平均色の情報を含む、画素値の変化の緩やかな部分が失われている。つまり、エッジのみ残したような結果となった。そのため、画素値の分布はグレーに偏り、元の分布と大きく異なるものとなった。

したがって、HCFの方が画質が維持できると判断できる。

#figure(
  image("figs/week4/hcf.png"),
  caption: "高周波カットフィルター HCF の適用結果",
)<HCFResult>

#figure(
  image("figs/week4/lcf.png"),
  caption: "低周波カットフィルター LCF の適用結果",
)<LCFResult>

#figure(
  image("figs/week4/exf.png"),
  caption: "謎のフィルター EXF の適用結果",
)<EXFResult>

== (3)

②で「画質が維持できる」と判断したフィル
タを元に，圧縮率が①で計算した値より⾼く，
かつ画質がある程度維持できる（＝ヒストグ
ラムがある程度類似する）フィルタを作成し，
その適⽤結果を⽰せ．

まず、`glasses.png`の例で、どの周波数領域の振幅の絶対値が大きい -- つまり、情報を持っているかを調べるために、 @Heatmap の通りに、DCT変換基底を用いて、DCT変換した後の、$abs(0.125 times X_(r,c))$の平均値のヒートマップを作成した。また、使用したコードを以下に示す。

#figure(
  caption: [DFT後の$8 times 8$ブロック内の$abs(0.125 times X_(r,c))$の平均値のヒートマップ (左: フィルター適用前, 右: フィルター適用後)],
  image("figs/week4/cmp_heatmap.png"),
)<Heatmap>

#sourcecode[```
// image_8x8dctfiltered_with_energy_map.sce
//
// ---------------------------------------------------------------------
// 0.  初期化
// ---------------------------------------------------------------------
clear;
close(winsid());                              // 既存の Figure を全消去

// ---------------------------------------------------------------------
// 1.  8 × 8 DCT
// ---------------------------------------------------------------------
function y = fdct_8x8block(x)
    [h, w] = size(x);
    nb_r = fix(h/8); nb_c = fix(w/8);         // number of block rows & cols
    for br = 1:nb_r
        for bc = 1:nb_c
            blk = x(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc);
            y1  = 0.125 * imdct(blk) + 128;   // forward DCT + display offset
            y1(1,1) = y1(1,1) - 128;          // keep DC as signed
            y(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc) = y1;
        end
    end
endfunction

// ---------------------------------------------------------------------
// 2.  8 × 8 iDCT
// ---------------------------------------------------------------------
function y = idct_8x8block(x)
    [h, w] = size(x);
    nb_r = fix(h/8); nb_c = fix(w/8);
    for br = 1:nb_r
        for bc = 1:nb_c
            blk = x(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc);
            blk = 8 * (double(blk) - 128);    // remove offset, scale
            blk(1,1) = blk(1,1) + 1024;       // inverse of −128 above
            y2  = imidct(blk);
            y(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc) = max(min(255,y2),0);
        end
    end
endfunction

// ---------------------------------------------------------------------
// 3.  8 × 8 ブロック係数フィルタ
// ---------------------------------------------------------------------
function y = filt_8x8block(x, f_pass)
    [h, w] = size(x);
    nb_r = fix(h/8); nb_c = fix(w/8);
    f_mask = -128 * (f_pass - 1);             // 0→+128, 1→0
    for br = 1:nb_r
        for bc = 1:nb_c
            blk = x(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc);
            y1  = f_pass .* blk + f_mask;     // pass / cut
            y(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc) = y1;
        end
    end
endfunction

// ---------------------------------------------------------------------
// 4.  フィルタ係数（1 = pass, 0 = cut）
// ---------------------------------------------------------------------
filt_CMP = [ 1 1 1 1 1 1 0 0 ; ..
             1 1 1 1 1 0 0 0 ; ..
             1 1 1 0 0 0 0 0 ; ..
             1 1 0 0 0 0 0 0 ; ..
             1 1 0 0 0 0 0 0 ; ..
             1 0 0 0 0 0 0 0 ; ..
             0 0 0 0 0 0 0 0 ; ..
             0 0 0 0 0 0 0 0 ];

// ---------------------------------------------------------------------
// 5.  画像読み込み
// ---------------------------------------------------------------------
im_in_rgb = imread("glasses.png");           // 適宜画像を差し替え
[h,w,ch]  = size(im_in_rgb);
disp("Image: [Height,Width,Channel]=" + string([h,w,ch]));

// 灰度化 & 8 の倍数で切り捨て
im_gray = rgb2gray(im_in_rgb)(1:8*fix(h/8), 1:8*fix(w/8));

// ---------------------------------------------------------------------
// 6.  パイプライン処理
// ---------------------------------------------------------------------
im_fdct = fdct_8x8block(im_gray);             // forward DCT
im_filt = filt_8x8block(im_fdct, filt_CMP);   // mask適用
im_idct = idct_8x8block(im_filt);             // inverse DCT

// ---------------------------------------------------------------------
// 7.  MAE マップ作成
// ---------------------------------------------------------------------
function E = dct_mae_map(dct_img)
    [H,W] = size(dct_img);
    nb_r = H/8; nb_c = W/8;
    E = zeros(8,8);
    for br = 1:nb_r
        for bc = 1:nb_c
            blk = dct_img(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc);
            E  = E + abs(blk - 128);          // |x−128|
        end
    end
    E = E / (nb_r*nb_c);                      // 平均絶対誤差
endfunction

mae_before = dct_mae_map(im_fdct);            // フィルタ前
mae_after  = dct_mae_map(im_filt);            // フィルタ後
mae_before(1,1) = 0; mae_after(1,1) = 0;      // DC を 0 に統一

// =====================================================================
// 8.  Figure 1 – 画像プレビュー
// =====================================================================
f1 = scf(1); clf();
f1.figure_size     = [600 900];
f1.figure_position = [ 50  50];

drawlater();
subplot(221); imshow(im_gray);          title("Grayscale");
subplot(222); imshow(uint8(im_fdct));   title("DCT");
subplot(223); imshow(uint8(im_filt));   title("Filtered DCT");
subplot(224); imshow(uint8(im_idct));   title("Reconstructed");
drawnow();

// =====================================================================
// 9.  Figure 2 – ヒストグラム
// =====================================================================
f2 = scf(2); clf();
f2.figure_size     = [600 450];
f2.figure_position = [700  50];

hist_ymax = 10000;
drawlater();
subplot(221);
histplot(256, double(im_gray(:))', style=2, rect=[0,0,256,hist_ymax]);
title("Grayscale");

subplot(222);
histplot(256, im_fdct(:)',       style=2, rect=[0,0,256,hist_ymax]);
title("DCT");

subplot(223);
histplot(256, im_filt(:)',       style=2, rect=[0,0,256,hist_ymax]);
title("Filtered DCT");

subplot(224);
histplot(256, im_idct(:)',       style=2, rect=[0,0,256,hist_ymax]);
title("Reconstructed");
drawnow();

// =====================================================================
// 10. Figure 3 – MAE before | Filter mask | MAE after | colour-bar
// =====================================================================
f3 = scf(3); clf();
f3.figure_size     = [1150 450];
f3.figure_position = [ 50 550];

// --- 補助関数：行列 → colour index
function [idx,nc] = toIndex(M)
    idx = round(M - min(M));          // 0,1,2,…
    nc  = max(idx)+1;
endfunction
[idxB,nB] = toIndex(mae_before);
[idxA,nA] = toIndex(mae_after);
nJet      = max(nB,nA);               // Jet 部分の必要色数
f3.color_map = jet(nJet+1);           // index 1 を “0” 用に確保

// プロット 1 – MAE before
subplot(1,4,1);
Matplot(idxB + 2);                    // +2 → Jet 部分へ
title("MAE before");
gca().y_ticks = tlist(["ticks","locations","labels"],(1:8)',string(8:-1:1)');

// プロット 2 – filter mask
subplot(1,4,2);
Matplot(filt_CMP + 1);                // 0→index1, 1→index2
title("Filter mask (0/1)");
gca().y_ticks = tlist(["ticks","locations","labels"],(1:8)',string(8:-1:1)');

// プロット 3 – MAE after
subplot(1,4,3);
Matplot(idxA + 2);
title("MAE after");
gca().y_ticks = tlist(["ticks","locations","labels"],(1:8)',string(8:-1:1)');

// プロット 4 – 共通 colour-bar
subplot(1,4,4);
cb = colorbar(min([mae_before(:); mae_after(:)]), max([mae_before(:); mae_after(:)]));
cb.y_label.text = "MAE";
gca().axes_visible = "off";

xgrid();

// ---------------------------------------------------------------------
disp("Finished.");
// EOF

```]

@Heatmap から、`glasses.png`の例では、ほぼ$X$が対称行列になることがわかった。また、左上に行くにつれて大きくなる歪みのない分布となっていることがわかった。したがって、左上部分で値が一定以上(水色以上の領域の4近傍)だった部分のみを残すような圧縮フィルターを設計した。

$
F_"CMP" := mat(
  1, 1, 1, 1, 1, 1, 0, 0;
  1, 1, 1, 1, 1, 0, 0, 0;
  1, 1, 1, 0, 0, 0, 0, 0;
  1, 1, 0, 0, 0, 0, 0, 0;
  1, 1, 0, 0, 0, 0, 0, 0;
  1, 0, 0, 0, 0, 0, 0, 0;
  0, 0, 0, 0, 0, 0, 0, 0;
  0, 0, 0, 0, 0, 0, 0, 0
)
$

CMPフィルター適用後の周波数領域のブロックのビット長は、

$
  "(CMPフィルター行列中の通過を表す1の数)" times 8["bit"] = 19 times 8["bit"] = 152["bit"]
$

したがって、圧縮率は、

$
  1 - ( 152["bit"] ) / ( 512["bit"] ) = 0.703125 = 70.3125[%]
$

HCFフィルターの圧縮率$43.75[%]$、謎のフィルター$67.1875[%]$よりも高い圧縮率が得られた。

@Cmp に、圧縮フィルター CMPを適用した結果を示す。画素値の分布はほぼ変化せず、特に大きな劣化は見られなかった。

#figure(
  caption: "圧縮フィルター CMP適用前後のヒートマップの比較",
  image("figs/week4/cmp.png"),
)<Cmp>

= 【画像製作 3】
Scilab 実習を踏まえて，下記条件のそれぞれを
満たす画像を製作せよ．候補画像と選定過程，選
定画像の処理結果をレポートに含めなさい

== (1)
2 次元 DCT 変換後のヒストグラムの偏りが，
サンプル画像に⽐べてずっと⼩さい，すなわ
ち DCT 変換によって期待される圧縮効果が
サンプル画像に⽐べて低い画像

まず、全ての変換基底を1つづつ使われるように、DCT変換基底ごとの$8 times 8$ブロックを敷き詰めた画像`dctgrid.png`を作成した。
@DCTGrid に、実行結果を示す。しかし、DCT後の周波数領域の画像は、$8 times 8$ブロック内で特定の1ピクセルのみが大きな値を持ち他は128にような画像となっている。そのため、図中のDCTヒストグラムは、128にピークが大きく出てしまった。ただ、全ての変換基底を1つづつ使っているため、どのようなカットフィルターを適用しても、必ず欠ける部分が出る。例では、謎のフィルターEXFを適用している。

#figure(
  caption: [`dctgrid.png`],
  image("dct_basis_grid.png", width: 30%),
)

#figure(
  image("figs/week4/dctgrid.png"),
  caption: [DCT変換基底ごとの$8 times 8$ブロックを敷き詰めた画像 `dctgrid.png` の実行結果],
)<DCTGrid>

また、全ての変換基底を全て足し合わせたような$8 times 8$のブロックを一面に敷き詰めた画像 `dctsumtiled.png` を作成した。DCTヒストグラムでは、128よりわずかに大きい129にピークが出ている。同様に、全ての変換基底を均等に使っているため、どのようなカットフィルターを適用しても、必ず劣化する部分が出る。例では、謎のフィルターEXFを適用している。@DCTBasisSumTiled に、実行結果を示す。

#figure(
  caption: [`dct_basis_sum_tiled.png`],
  image("dct_basis_sum_tiled.png", width: 80%),
)

#figure(
  image("figs/week4/dctsumtiled.png"),
  caption: [全ての変換基底を全て足し合わせたような$8 times 8$のブロックを一面に敷き詰めた画像 `dct_basis_sum_tiled.png` の実行結果],
)<DCTBasisSumTiled>

最後に、さまざまな周波数成分を含んでいると思われるホワイトノイズ画像に対して実行した。(@WhiteNoise)

#figure(
  caption: [`whitenoise.png`],
  image("white_noise_256.png", width: 80%),
)

#figure(
  image("figs/week4/whitenoise.png"),
  caption: [ホワイトノイズ画像 `whitenoise.png` の実行結果],
)<WhiteNoise>


== (2) 謎のフィルタで処理すると，画質が極端に悪化する画像

謎のフィルター$F_"EXF"$は、主に縦縞模様の中~高周波数成分をカットするフィルターである。そのため、縦縞模様を多く含む画像を選定した。

#figure(
  caption: [`building.png`],
  image("building.png", width: 80%),
)

#figure(
  image("figs/week4/building.png"),
  caption: [謎のフィルター$F_"EXF"$を画像`building.png`に適用した結果],
)<Building>

@Building に、謎のフィルター$F_"EXF"$を画像`building.png`に適用した結果を示す。ビルの窓の縦縞模様の境界が横方向にのみぼやけたことが確認できた。

#figure(
  caption: [`columns.png`],
  image("columns.png", width: 80%),
)

#figure(
  image("figs/week4/columns.png"),
  caption: [謎のフィルター$F_"EXF"$を画像`columns.png`に適用した結果],
)<Columns>

@Columns に、謎のフィルター$F_"EXF"$を細かい縦縞模様の画像`columns.png`に適用した結果を示す。ぼやけて縦線の間の隙間が埋まっていることが確認でき、大きく劣化していた。

== (3) 謎のフィルタで処理しても，画質が極端には悪化しない画像 

謎のフィルター$F_"EXF"$は、主に縦縞模様の中~高周波数成分をカットするフィルターである。そのため、縦縞模様をあまり含まない画像を選定した。

#figure(
  caption: [`sky.png`],
  image("sky.png", width: 70%),
)

#figure(
  image("figs/week4/sky.png"),
  caption: [謎のフィルター$F_"EXF"$を画像`sky.png`に適用した結果],
)<Sky>

@Sky に、謎のフィルター$F_"EXF"$を画像`sky.png`に適用した結果を示す。横軸方向の変化が緩やかな風景の画像であるため、縦縞模様の境界がぼやけることによる劣化があまり見られなかった。

#figure(
  image("figs/week4/rows.png"),
  caption: [謎のフィルター$F_"EXF"$を画像`rows.png`に適用した結果],
)<Rows>

@Rows に、謎のフィルター$F_"EXF"$を細かい横縞模様画像`rows.png`に適用した結果を示す。縦縞模様の境界がぼやけることによる劣化が全く見られなかった。

= 【演習問題 4】

8 × 8 画素ブロック $bold(x)$ の離散コサイン変換（DCT）結果 $bold(X)$ について，第 1 行 1 列成分 $X_(1,1)$ をブロック画素値 $x_(m,n)$ で表す。

テキストの式 (12) は，$N times N$ DCT 行列 $bold(C)_N$ の要素を

$
c_(k,n)= sqrt(frac(2, N)) space.thin
a_k space.thin
cos(frac(pi, 2N)(2n-1)(k-1)),
quad quad
1 lt.eq k,n lt.eq N
$

で与える。係数 $a_k$ は

$
a_k = cases(
  frac(1, sqrt(2)) & "if" k=1,
  1 & "if" k eq.not 1
)
$

によって決定され，各行ベクトル $bold(c)_k$ は $||bold(c)_k|| = 1$ となる。

空間ブロック $bold(x) in bb(R)^(N times N)$ に対して DCT 係数行列 $bold(X)$ は

$
bold(X)= bold(C)_N space.thin bold(x) space.thin bold(C)_N^(sans(T))
$

で与えられる。ここで $bold(C)_N^(sans(T))$ は $bold(C)_N$ の転置であり，$bold(C)_N^(-1)=bold(C)_N^(sans(T))$ が成り立つ。

本問題では $N=8$ とし，8 × 8 DCT 行列を $bold(C)_8$ と書く。 $k=1$ のとき $a_1=frac(1, sqrt(2))$ であるため，

$
c_(1,n)= sqrt(frac(2, 8)) dot frac(1, sqrt(2)) dot cos(0)
        =frac(1, 2sqrt(2))
        =frac(1, sqrt(8)),
quad quad 1 lt.eq n lt.eq 8.
$

したがって第 1 行ベクトル $bold(c)_1$ はすべて同一値 $1/sqrt(8)$ で構成される定数列となる。同様に $bold(C)_8^(sans(T))$ の第 1 列も $1/sqrt(8)$ で一定である。

直流成分 $X_(1,1)$ は

$
X_(1,1)
  &=sum_(m=1)^(8) sum_(n=1)^(8)
     c_(1,m) space.thin x_(m,n) space.thin c_(1,n) \
  &=frac(1, sqrt(8)) dot frac(1, sqrt(8))
     sum_(m=1)^(8) sum_(n=1)^(8) x_(m,n) \
  &=frac(1, 8) sum_(m=1)^(8) sum_(n=1)^(8) x_(m,n).
$

したがって、

  $
    X_(1,1)= frac(1, 8) sum_(m=1)^(8) sum_(n=1)^(8) x_(m,n)
  $