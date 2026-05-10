#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 プロジェクト実習II",
  title: "信号処理 第3週レポート",
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

= 目的

#h(1em)ディジタル信号処理による映像・画像の圧縮符号化に関する基礎的な考え⽅やスキルを習得することを⽬的とする。

第 3 週は，画素符号化技術の最も基本的な差分パルス符号変調(Differential PCM,DPCM) を取り上げる。

= 【Scilab 実習 2】 

スクリプト中に指定された画像ファイルを用いて各スクリプトを実行し、以下の各ポイントについて詳細に考察しなさい、なお、video1.png は video.avi の 1 フレーム目を抜き出したものであり、両スクリプトは共通の動画像を処理していると考えればよい。

`image_intraspc.sce`、`video_interspc.sce` スクリプトを実行し、以下の結果が得られた。

#figure(
  caption: [`video1.png`のフレーム内予測符号化画像],
  image("figs/week3/image-intraspc.png", width: 60%)
)

#figure(
  caption: [`video1.png`のフレーム内予測符号化画像のヒストグラム],
  image("figs/week3/image-intraspc-chart.png", width: 60%)
)

#figure(
  caption: [`video.avi`のフレーム間予測符号化画像とヒストグラム (最終フレーム)],
  image("figs/week3/video-interspc.png", width: 60%)
)

== ① 

フレーム内予測符号化画像とフレーム間予
測符号化画像のヒストグラムを⽐較し、期待
できる圧縮効果はどちらがどの程度⼤きい
か推測しなさい。

`video.avi`と`video1.png`に対しては、動画内で動く箇所が少なかったためか、フレーム間予測符号化画像の方がフレーム内予測符号化画像よりも圧縮効果が大きくなった。 -- フレーム予測では概ね$<16$に収まっているのに対し、フレーム内予測では$<64$になっている。

== ②

各予測符号化について、予測誤差が⼤きくなるのは画像中のどのような部分か、各予測符号化の性質を踏まえて詳しく説明せよ。

=== フレーム内予測符号化

フレーム内予測符号化では、一つ前(左)の画素値からの差分を符号化対象にする。そのため、周囲との色の変化が極端なところ -- コントラストが高い境界で、予測誤差が大きくなる。つまり、高周波成分が多い画像では予測誤差が大きくなる。

例えば、`video1.png`では、背景の道路の舗装のグレーの部分では予測誤差が小さくなっている。対して、駐車場の白い線と、様々な色の車のエッジでは予測誤差が大きくなっている。

=== フレーム間予測符号化

フレーム間予測符号化では、前のフレームの画素値からの差分を符号化対象にする。そのため、動く前との色の変化が極端なところ -- 速く動いている被写体や激しく明暗が切り替わる領域で、予測誤差が大きくなる。

例えば、`video.avi`では、背景の道路の舗装と駐車してある車は動いていないため、予測誤差が0になっている。対して、動く車では予測誤差が大きくなっている。

= 【画像製作 2】

Scilab 実習を踏まえて，下記条件のそれぞれを
満たす画像を製作せよ．今回は動画像とその中の
1 フレームの画像を 1 セットとし，1 条件 1 セッ
ト，計 2 セットを製作する．候補画像と選定過程，
選定画像の処理結果をレポートに含めなさい． 

== (1)

フレーム内予測符号化の期待圧縮率が，フレ
ーム間予測符号化の期待圧縮率より⾼くな
ると推測される画像。

上記の【Scilab 実習 2】 の結果から、求められている動画像は、以下のようなものであると推測できる。

- フレーム内予測符号化の期待圧縮率が高い $=>$ 高周波成分が少なく、コントラストが低い画像
- フレーム間予測符号化の期待圧縮率が低い $=>$ 激しく明暗が切り替わる動画

したがって、高周波成分が少なく、コントラストが低い画像を2枚( 明るい@Fireworks1, 暗い@Fireworks2 )を用意し、それらを1フレームごとに交互に表示する動画をPythonを用いて作成した。

#figure(
  caption: [`fireworks1.png`],
  image("fireworks1.png", width: 50%)
)<Fireworks1>

#figure(
  caption: [`fireworks2.png`],
  image("fireworks2.png", width: 50%)
)<Fireworks2>

#sourcecode[```py
from PIL import Image
import cv2
import numpy as np
import os

image1_path = "fireworks1.png"
image2_path = "fireworks2.png"
image1 = Image.open(image1_path)
image2 = Image.open(image2_path)

fps = 12
duration_sec = 5
frame_count = fps * duration_sec
frame_size = image1.size

image1_cv = cv2.cvtColor(np.array(image1), cv2.COLOR_RGB2BGR)
image2_cv = cv2.cvtColor(np.array(image2), cv2.COLOR_RGB2BGR)

output_path = "fireworks.avi"
fourcc = cv2.VideoWriter_fourcc(*"XVID")
video_writer = cv2.VideoWriter(output_path, fourcc, fps, frame_size)

for i in range(frame_count):
    frame = image1_cv if i % 2 == 0 else image2_cv
    video_writer.write(frame)

video_writer.release()
output_path
```]

そして、それぞれの画像 -- @Fireworks1 `fireworks1.png`、@Fireworks2 `fireworks2.png` -- を用いて、フレーム内予測符号化スクリプトを実行した。

#figure(
  caption: [`fireworks1.png`のフレーム内予測符号化画像とヒストグラム],
  image("figs/week3/image-fireworks1.png", width: 80%)
)

#figure(
  caption: [`fireworks2.png`のフレーム内予測符号化画像とヒストグラム],
  image("figs/week3/image-fireworks2.png", width: 80%)
)

また、作成した動画`fireworks.avi`でフレーム間予測符号化スクリプトを実行した。

#figure(
  caption: [`fireworks.avi`のフレーム間予測符号化画像とヒストグラム],
  image("figs/week3/video-fireworks.png", width: 80%)
)

結果として、推測されていた通り、フレーム内予測符号化のヒストグラムは$<32$程度で0が山になって分散が小さい分布になっているのに対して、フレーム間予測符号化のヒストグラムは180程度が山になっており分散もかなり大きくなった。したがって、フレーム内予測符号化の期待圧縮率はフレーム間予測符号化の期待圧縮率より高くなった。

== (2)

(1)とは逆に，フレーム内予測符号化の期待圧
縮率が，フレーム間予測符号化の期待圧縮率
より低くなると推測される画像。

上記の【Scilab 実習 2】 の結果から、求められている動画像は、以下のようなものであると推測できる。

- フレーム内予測符号化の期待圧縮率が低い $=>$ 高周波成分が大きく、コントラストが高い画像
- フレーム間予測符号化の期待圧縮率が高い $=>$ 動く被写体が少ない動画

したがって、高周波成分が大きく、コントラストが高い画像を固定された背景とした、黒いテキスト”ICECREAM”のみがフレーム内を移動する動画をPythonを用いて作成した ( @Icecream `icecream.png`, `icecream.avi` )。

#figure(
  caption: [`icecream.png` -- 動画ではテキストが左上から右下に向けて画面端で折り返すように移動する],
  image("icecream.png", width: 50%)
)<Icecream>

#sourcecode[```py
import cv2
import numpy as np
from PIL import Image

input_image_path = "bg.png"
output_video_path = "icecream.avi"
output_frame_path = "icecream.png"

text = "ICECREAM"
font_scale = 1.5
thickness = 5
font = cv2.FONT_HERSHEY_SIMPLEX
color = (0, 0, 0)

fps = 24
duration_sec = 10
frame_count = fps * duration_sec

img = Image.open(input_image_path)
img_np = np.array(img)
height, width = img_np.shape[:2]
background_bgr = cv2.cvtColor(img_np, cv2.COLOR_RGB2BGR)

(text_w, text_h), baseline = cv2.getTextSize(text, font, font_scale, thickness)
text_h += baseline

pos_x, pos_y = 0, 0
dx, dy = 3, 2

fourcc = cv2.VideoWriter_fourcc(*"XVID")
video_writer = cv2.VideoWriter(output_video_path, fourcc, fps, (width, height))

final_frame_bgr = None
for frame_idx in range(frame_count):
    frame = background_bgr.copy()
    cv2.putText(frame, text, (pos_x, pos_y + text_h), font, font_scale, color, thickness, cv2.LINE_AA)

    pos_x += dx
    pos_y += dy
    if pos_x + text_w >= width or pos_x <= 0:
        dx = -dx
    if pos_y + text_h >= height or pos_y <= 0:
        dy = -dy

    if frame_idx == frame_count - 1:
        final_frame_bgr = frame.copy()

    video_writer.write(frame)

video_writer.release()

cv2.imwrite(output_frame_path, final_frame_bgr)
```]

そして、この画像 -- @Icecream `icecream.png` -- を用いて、フレーム内予測符号化スクリプトを実行した。

#figure(
  caption: [`icecream.png`のフレーム内予測符号化画像とヒストグラム],
  image("figs/week3/image-icecream.png", width: 50%)
)

また、作成した動画`icecream.avi`でフレーム間予測符号化スクリプトを実行した。

#figure(
  caption: [`icecream.avi`のフレーム間予測符号化画像とヒストグラム],
  image("figs/week3/video-icecream.png", width: 100%)
)

結果として、推測されていた通り、フレーム内予測符号化のヒストグラムは$<96$程度で0が山になる分布になっていたのに対して、フレーム間予測符号化のヒストグラムは同様に0程度が山だが$<12$ほどに収まっており分散がより極めて小さい分布になっていた。したがって、フレーム内予測符号化の期待圧縮率はフレーム間予測符号化の期待圧縮率より低くなった。


= 【演習問題 3】 

いま、画像は 256 階調の一様分布と仮定されている。各画素値の確率は $p(x)=1/256$ で一定であり、エントロピーは離散分布の定義

$
H(X)= -sum_(x=0)^(255) p(x)log_2 p(x)
$

によって求まる。項はすべて等しいため

$
H(X)=log_2 256 = 8 space ["bit/画素"]
$

となる。すなわち、可逆圧縮を行わずに符号化すると平均 8 bit が必要になる。

そして、隣接画素の強い相関を取り込むため、一次マルコフ過程が用いられている。現在の画素値を $X_n=x$ としたとき、次画素値 $X_(n+1)=x'$ の遷移確率は

$
r_(x'|x) = cases(
  1-lambda & (x'=x\, x in {0,255}),
  1-2lambda & (x'=x\, 1 <= x <= 254),
  lambda & (|x'-x|=1),
  0 & "その他"
) quad 0 < lambda < 1/2.
$

演習設定では $lambda=0.125$ となっている。同じ値が続く確率が 0.75〜0.875 と高く、$plus.minus 1$ だけ変動する確率が 0.125 であることを示している。

差分符号化（DPCM）では予測誤差 $E_n=X_n-X_(n-1)$ を符号化対象にする。このモデルでは誤差は $-1,0,+1$ の三値しか生じない。内部画素 ($1 <= x <= 254$) に対しては誤差分布が ${lambda, 1-2lambda, lambda}$、境界画素 ($x=0,255$) に対しては ${0, 1-lambda, lambda}$ になる。三値分布のエントロピーはそれぞれ

$
H_"int"
= -[(1-2lambda)log_2(1-2lambda)+2lambda log_2 lambda] = 1.061278 "bit/画素",
$

$
H_"bd"
= -[(1-lambda)log_2(1-lambda)+lambda log_2 lambda] = 0.543564 "bit/画素",
$

で表される。数値を代入すると $H_"int" approx 1.061$ bit, $H_"bd" approx 0.544$ bit となる。内部状態は全 256 状態中 254 通り、境界状態は 2 通りであるから、条件付きエントロピーは

$
H(E|X) = 254/256 H_"int" + 2/256 H_"bd"
approx 1.057233 space "bit/画素"
$

となる。

以上より、元データのエントロピーは 8 bit/画素、予測誤差の条件付きエントロピーは約 1.057 bit/画素である。差分符号化によって理論上およそ $8/1.06 approx 7.57$ 倍の可逆圧縮率が期待できる。

