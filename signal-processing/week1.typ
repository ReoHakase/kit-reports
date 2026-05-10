#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 プロジェクト実習II",
  title: "信号処理 第1週レポート",
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

= 目的

#h(1em)ディジタル信号処理による映像・画像の圧縮符号化に関する基礎的な考え⽅やスキルを習得することを⽬的とする。

= Scilab 実習 1

様々な間引き率で本スクリプトを実⾏し，実⾏
結果から，以下の各ポイントについて詳細に考察
しなさい．ポイント④を除き，サンプル画像以外
の画像を⽤いた結果を考察に含めてもよい．

① UV 成分の間引きによって処理画像の画質に
どのような悪影響が⽣じるか

② 悪影響は画像中のどのような部分で特に顕
著に⾒られるか

③ ①②が⽣じる理由

④ サンプル画像 balloons.png を⽤いてスク
リプトを実⾏すると，U,V 成分のヒストグラ
ムは鋭いピークを⽰すが，Y 成分のヒストグ
ラムには鋭いピークが⽣じない．これは画像
中のどのような性質が原因と推測できるか．

#sourcecode[```scilab
// image_yuv    2020/05/04
//

// atomsInstall("IPCV");

if ~exists("imread", "n") then
    disp("Loading IPCV…");
    atomsLoad("IPCV");
end

clear;          // Clear all variables
// xdel(winsid()); // Delete all the remaining graphic windows
close(winsid()); // Delete all the remaining graphic windows

// Fill mean value for tiled M(row) x N(column) blocks
function y=mean_MxNblock(x, M,N)
    [height, width] = size(x);
    num_br = fix(height/M); num_bc = fix(width/N);  // number of block row and coloumn

    for br=1:num_br
        for bc=1:num_bc
            y1 = mean(double(x(M*(br-1)+1:M*br, N*(bc-1)+1:N*bc)));
            y(M*(br-1)+1:M*br, N*(bc-1)+1:N*bc) = y1;
        end
    end
endfunction

// Parameters
bw = 8;                     // block width
bh = 8;                     // block height
hist_ymax = 10000;          // Max y value of histogram

// Image load
im_in_rgb  = imread("grad.png");
[height,width,channel] = size(im_in_rgb);
disp("Image: [Height,Width,Channel]="+sci2exp([height,width,channel]));

// Processes
im_in_yuv = rgb2ycbcr(im_in_rgb);
im_in_y = im_in_yuv(:,:,3);
im_in_u = im_in_yuv(:,:,1);   // Cb: B-Y
im_in_v = im_in_yuv(:,:,2);   // Cr: R-Y

im_out_y = im_in_y(1:bh*fix(height/bh), 1:bw*fix(width/bw));    // trucation in 8th multiple
im_out_u = uint8(mean_MxNblock(im_in_u, bh, bw));
im_out_v = uint8(mean_MxNblock(im_in_v, bh, bw));
im_out_yuv = cat(3, im_out_u, im_out_v, im_out_y);

im_out_rgb = ycbcr2rgb(im_out_yuv);

// Display images
f1=gcf();                                       // 0th graphic window for image preview
drawlater();
subplot(241);imshow(im_in_rgb);title("Original");
subplot(242);imshow(im_in_y);title("Original:Y");
subplot(243);imshow(im_in_u);title("Original:U");
subplot(244);imshow(im_in_v);title("Original:V");
subplot(245);imshow(im_out_rgb);title("Processed");
subplot(246);imshow(im_out_y);title("Processed:Y");
subplot(247);imshow(im_out_u);title("Processed:U");
subplot(248);imshow(im_out_v);title("Processed:V");
drawnow();

// Display histograms
a=gda();                                       // handle to default axes, It will be duplicated for new axes later.
a.box = "on";                                       // Configuration to enclose histogram in a box
a.tight_limits = "on"                               // Each axis exactly fits with the min/max values
a.auto_clear = "on"                                 // Erase previous histogram before re-drawing
a.grid = [1,1, -1];                                 // Enable to draw grids for x, y axes.
a.x_ticks = tlist(["ticks","locations","labels"], (0:32:256)',string(0:32:256)');           // x tics
a.y_ticks = tlist(["ticks","locations","labels"], (0:1000:10000)',string(0:1000:10000)');   // y tics

f2=scf();                                       // 1st graphic window for histogram
drawlater();
subplot(231);histplot(256, double(im_in_y), normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("Original:Y");
subplot(232);histplot(256, double(im_in_u), normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("Original:U");
subplot(233);histplot(256, double(im_in_v), normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("Original:V");
subplot(234);histplot(256, double(im_out_y), normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("Negative:Y");
subplot(235);histplot(256, double(im_out_u), normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("Negative:U");
subplot(236);histplot(256, double(im_out_v), normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("Negative:V");
drawnow();

disp("Finished.")
// EOF

```]

== $"BW"="BH"=4$ の場合

#figure(
  caption: [$"BW"="BH"=4$ の場合のYUV変換とブロック化の結果 (`balloons.png`)],
  image("figs/1-bw4bh4.png", width: 100%),
)<Balloons4>

#figure(
  caption: [$"BW"="BH"=4$ の場合のYUV変換後の分布 (`balloons.png`)],
  image("figs/1-bw4bh4-chart.png", width: 100%),
)<Balloons4Chart>

== $"BW"="BH"=8$ の場合

#figure(
  caption: [$"BW"="BH"=8$ の場合のYUV変換とブロック化の結果 (`balloons.png`)],
  image("figs/1-bw8bh8.png", width: 100%),
)<Balloons8>

#figure(
  caption: [$"BW"="BH"=8$ の場合のYUV変換後の分布 (`balloons.png`)],
  image("figs/1-bw8bh8-chart.png", width: 100%),
)<Balloons8Chart>

== $"BW"="BH"=12$ の場合

#figure(
  caption: [$"BW"="BH"=12$ の場合のYUV変換とブロック化の結果 (`balloons.png`)],
  image("figs/1-bw12bh12.png", width: 100%),
)<Balloons12>

#figure(
  caption: [$"BW"="BH"=12$ の場合のYUV変換後の分布 (`balloons.png`)],
  image("figs/1-bw12bh12-chart.png", width: 100%),
)<Balloons12Chart>

== $"BW"="BH"=16$ の場合

#figure(
  caption: [$"BW"="BH"=16$ の場合のYUV変換とブロック化の結果 (`balloons.png`)],
  image("figs/1-bw16bh16.png", width: 100%),
)<Balloons16>

#figure(
  caption: [$"BW"="BH"=16$ の場合のYUV変換後の分布 (`balloons.png`)],
  image("figs/1-bw16bh16-chart.png", width: 100%),
)<Balloons16Chart>

== 考察

=== ① UV 成分の間引きが画質へ及ぼす悪影響

UV (色差) 成分をブロック平均で 4 → 8 → 12 → 16 画素へと粗くすると，彩度が低下し，さらにブロック境界に沿って色ずれとモザイク様のブロック化の残骸が現れる。

- BW = BH = 4：肉眼ではほぼ無視できるレベル。
- BW = BH = 8：赤や青の高彩度領域でわずかな色ぼけ。
- BW = BH = 12, 16：彩度低下がヒストグラム上で確認できる，ブロック境界が手がかりとなる格子模様が現れる。

=== ② 悪影響が特に顕著な画素領域

- 高彩度かつ高周波の領域：例として `balloons.png` の風船の縁部分では，ブロック化による色平均が境界の両側の色を混合し，にじみが強調される。
- 隣り合って配置された補色領域：平均化で補色が打ち消し合い，彩度が局所的に消える。(黄色と青の風船の間がグレーっぽくなっている)

=== ③ ①・②が生じる理由

ブロック内平均はローパスフィルタを掛けた後と同義であり，高周波色成分が失われるから。ブロック境界で誤差が整列するためブロッキングが知覚される。

=== ④ `balloons.png` で U,V のヒストグラムが鋭いピークを示し，Y は示さない理由

この画像は赤・青・黄色など原色に近い単色領域と、背景部の無彩色の領域に二分できる。このうち、単色領域は比較的鮮やかな色相であるため、UVは64,192あたりに偏っている。また、無彩色は128あたりに偏っている。そのため、UVのヒストグラムでは、128に大きなピーク、64,192に小さなピークが現れる。

- U,V：同一値が多数集中 → 尖鋭なピーク
- Y：照明勾配やハイライトが混在し，輝度は連続分布 → 滑らかなヒストグラム

となる。ピークは彩度＝高+小に偏り、輝度＝低~中を中心に均等に分布するという被写体の特性を反映している。

= 画像製作1

Scilab 実習を踏まえて，下記全ての条件を満た
す画像を製作せよ．候補画像と選定過程，選定画
像の処理結果をレポートに含めなさい．

(1) 初期設定の間引き率(縦横共に 8 画素)で UV
成分を間引いてもサンプル画像より画質の
悪影響が視覚的に⽬⽴たない

(2) YUV 全てのヒストグラムが極端に偏らず，鋭
いピークも⽰さない 

== 候補1 もつ鍋 (`pot.png`)

上記の結果から、異なる色相同士が隣り合う境界線でブロックが顕著に見られたことから、極端な色相の変化が見られない画像を選んだ。しかし、彩度の低い領域が多く、UVが128付近に偏ってしまった。

#figure(
  caption: [候補1 もつ鍋 (`pot.png`)],
  image("pot.png", width: 50%),
)<Pot>

#figure(
  caption: [候補1 もつ鍋 (`pot.png`)のYUV変換とブロック化の結果],
  image("figs/2-pot.png", width: 100%),
)<PotBlock>

#figure(
  caption: [候補1 もつ鍋 (`pot.png`)のYUV変換後の分布],
  image("figs/2-pot-chart.png", width: 100%),
)<PotChart>

== 候補2 竹下通り (`street.png`)

上記の結果から、比較的彩度のある背景(青空)を持つ画像を選んだ。しかし、まだ彩度の低い領域が多く、UVが128付近に偏ってしまった。ただ、青空部分により先ほどより一極集中しなくなった。

#figure(
  caption: [候補2 竹下通り (`street.png`)],
  image("street.png", width: 50%),
)<Street>

#figure(
  caption: [候補2 竹下通り (`street.png`)のYUV変換とブロック化の結果],
  image("figs/2-street.png", width: 100%),
)<StreetBlock>

#figure(
  caption: [候補2 竹下通り (`street.png`)のYUV変換後の分布],
  image("figs/2-street-chart.png", width: 100%),
)<StreetChart>

== 候補3 HSLグラデーション (`grad.png`)

上記の結果から、さまざまな色相を持ち、境界線が目立たないような画像 -- HSLグラデーションを持つ画像を選んだ。ただ、上と下が必ず無彩色になる設計だったので、いまだにUVが128付近に偏ってしまった。

#figure(
  caption: [候補3 HSLグラデーション (`grad.png`)],
  image("grad.png", width: 50%),
)<Grad>

#figure(
  caption: [候補3 HSLグラデーション (`grad.png`)のYUV変換とブロック化の結果],
  image("figs/2-grad.png", width: 100%),
)<GradBlock>

#figure(
  caption: [候補3 HSLグラデーション (`grad.png`)のYUV変換後の分布],
  image("figs/2-grad-chart.png", width: 100%),
)<GradChart>

== 候補4 HSL極座標グラデーション (`polargrad.png`)

上記の結果から、上下が無彩色に固定されない極座標形式のグラデーションにした。これはYUV全てが概ね均等に分布していた。

#figure(
  caption: [候補4 HSL極座標グラデーション (`polargrad.png`)],
  image("polargrad.png", width: 50%),
)<PolarGrad>

#figure(
  caption: [候補4 HSL極座標グラデーション (`polargrad.png`)のYUV変換とブロック化の結果],
  image("figs/2-polargrad.png", width: 100%),
)<PolarGradBlock>

#figure(
  caption: [候補4 HSL極座標グラデーション (`polargrad.png`)のYUV変換後の分布],
  image("figs/2-polargrad-chart.png", width: 100%),
)<PolarGradChart>

= 演習問題 1

YUV 画像のネガポジ反転の操作
を導出しなさい．輝度値 Y, ⾊差値 U, V の変換式
をそれぞれ導出すること． 

*RGB → YUV* と *YUV → RGB* の線形変換行列 (式 (5), (6)) を用いる。
RGB ネガポジ反転は
   
   $R^* = 255-R, quad G^* = 255-G, quad B^* = 255-B$
   
   と書ける。
その後、$R^*,G^*,B^*$ を再び YUV 変換に掛け，元の $Y,U,V$ で表す。

== 輝度 $Y$

$
Y^* &= 0.299 R^* + 0.587 G^* + 0.114 B^* \
    &= 0.299(255-R)+0.587(255-G)+0.114(255-B) \
    &= 255(0.299+0.587+0.114) - Y = 255 - Y
$

== 色差 $U$

まずオフセット除去: $U' = U-128$。
式 (5) より

$U' = -0.169R - 0.331 G + 0.500 B$

ネガポジ画像では

$
U'^* &= -0.169 R^* -0.331 G^* +0.500 B^* \
     &= -0.169(255-R) -0.331(255-G) +0.500(255-B) \
     &= (-0.169-0.331+0.500)255 - U' = -U'
$

よって

$U^* = U'^*+128 = -U' +128 = -(U-128)+128 = 256 - U$

== 色差 $V$

同様に $V' = V-128$ と置き，式 (5):

$V' = 0.500 R -0.419 G -0.081 B.$

$
V'^* &= 0.500 R^* -0.419 G^* -0.081 B^* \
     &= 0.500(255-R) -0.419(255-G) -0.081(255-B) \
     &= (0.500-0.419-0.081)255 - V' = -V'
$

したがって

$V^* = V'^*+128 = -V' +128 = 256 - V$

== YUV 空間でのネガポジ反転式

#align(center)[
#rect(
  stroke: 1pt,
  inset: 8pt,
  $
  Y^* &= 255 - Y, \
  U^* &= 256 - U, \
  V^* &= 256 - V.
  $
)
]

- $Y$ は RGB と同じく 255 からの減算（ビット反転と等価）。
- $U, V$ はオフセット 128 を中心に符号反転するため 256 からの減算 になる。

= 附録

== `grad.png`の生成用コード

#sourcecode[```py
import numpy as np
from PIL import Image
import colorsys

W, H = 480, 480

img = np.zeros((H, W, 3), dtype=np.uint8)

for y in range(H):
    lightness = y / (H - 1)
    for x in range(W):
        hue = x / (W - 1)
        r, g, b = colorsys.hls_to_rgb(hue, lightness, 1.0)
        img[y, x] = (int(r * 255), int(g * 255), int(b * 255))

out_path = "grad.png"
Image.fromarray(img).save(out_path)

out_path
```]

== `polargrad.png`の生成用コード

#sourcecode[```py
import numpy as np
from PIL import Image
import colorsys

W, H = 480, 480
cx, cy = (W - 1) / 2, (H - 1) / 2

img = np.zeros((H, W, 3), dtype=np.uint8)

R_max = np.hypot(cx, cy)

for y in range(H):
    for x in range(W):
        dx = x - cx
        dy = cy - y
        r = np.hypot(dx, dy)
        hue = (np.arctan2(dy, dx) % (2 * np.pi)) / (2 * np.pi)
        lightness = r / R_max
        saturation = 1.0

        lightness = min(max(lightness, 0.0), 1.0)

        r_rgb, g_rgb, b_rgb = colorsys.hls_to_rgb(hue, lightness, saturation)
        img[y, x] = (int(r_rgb * 255), int(g_rgb * 255), int(b_rgb * 255))

out_path = "polargrad.png"
Image.fromarray(img).save(out_path)

out_path
```]