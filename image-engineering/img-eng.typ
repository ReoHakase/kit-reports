#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 画像工学",
  title: "レポート課題4",
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

ある画素とその4近傍からなる構造要素Aと、ある画素とその8近傍からなる構造要素Bとを用いて、収縮(Erosion)や膨張(Dilation)の操作を行った場合、結果にどのような違いが生じるか、例をあげて説明せよ。
説明のために自力で作成した図や画像をレポートに含めてもよい。
ただし、その場合、図や画像をどのようにして作成したのか、レポートの読者が同様の図や画像を自力で再現できる程度に説明(=再現性を担保)すること。

= 導入

今回は、 @Original のようなクロス✖️と割り算記号➗が重ね合わさったような画像を用いて、収縮(Erosion)や膨張(Dilation)の操作を行った場合、結果にどのような違いが生じるか、例をあげて説明する。なお、本レポートで掲載する図は、Google Colabで後述のPythonコードを実行して作成した。

#figure(
  caption: "元の画像 (白が地, 黒が図)",
  image("original.png")
)<Original>

= 収縮 (Erosion)

@Erosion4 は、4近傍の構造要素での収縮(Erosion)の結果である。また、@Erosion8 は、8近傍の構造要素での収縮(Erosion)の結果である。

まず、当然ながら画像の上下部にあった1画素の点はどちらの構造要素でも収縮で無くなった。対して、違いが顕著であったのは、斜め線の部分である。8近傍の構造要素では、4近傍のものに比べて、斜め方向(左上、右上、左下、右下)も集合演算に含めるようになる。したがって、太さ3画素の直線を45度剪断したような斜め線は、中心に置かれた4近傍の構造要素を含有することができるが、8近傍の構造要素は含有できない -- 斜め線の垂直方向への画素が収まらない。実際、 @Erosion4 では、斜め線の中心部分が収縮後も残されているが、 @Erosion8 では、斜め線が中心部分含め全て収縮で無くなっている。

#figure(
  caption: "4近傍の構造要素での収縮(Erosion)の結果",
  image("e4.png")
)<Erosion4>

#figure(
  caption: "8近傍の構造要素での収縮(Erosion)の結果",
  image("e8.png")
)<Erosion8>

= 膨張 (Dilation)

@Dilation4 は、4近傍の構造要素での膨張(Dilation)の結果である。また、@Dilation8 は、8近傍の構造要素での膨張(Dilation)の結果である。

まず、当然ながら画像の上下部にあった1画素の点はどちらも構造要素の形に膨張している。対して、違いが顕著であったのは、斜め線の部分である。8近傍の構造要素では、4近傍のものに比べて、斜め方向(左上、右上、左下、右下)も集合演算に含めるようになる。したがって、斜め方向にも膨張することになり、斜め方向の隙間が埋まりやすくなる。実際、 4近傍の@Dilation4 では、斜め線と上下の点の間の隙間は、膨張後でも太さ2画素の直線の45度剪断だけ空いているが、8近傍の @Dilation8 では、斜め線と上下の点の間の隙間は、膨張で太さ2の隙間が埋まってしまっている。また8近傍では、凹部分が正方形の構造要素で埋められるため、特に斜め方向の線が多く含まれる画像で元の形が残りづらく角張った処理結果となる。

#figure(
  caption: "4近傍の構造要素での膨張(Dilation)の結果",
  image("d4.png")
)<Dilation4>

#figure(
  caption: "8近傍の構造要素での膨張(Dilation)の結果",
  image("d8.png")
)<Dilation8>

= 考察

上記の結果から、4近傍の構造要素は細線化や格子型エッジ検出に、8近傍の構造要素は面埋めや等方的なノイズ除去に適していることが考察できる。

= 再現用のコード

本レポートに掲載している図は、以下のPythonコードをGoogle Colabで実行して作成した。

#sourcecode[```py
import numpy as np
import matplotlib.pyplot as plt
from scipy.ndimage import binary_erosion, binary_dilation, generate_binary_structure

# ----------------------------
# 1. 図を用意する
# ----------------------------
img = np.zeros((15, 15), dtype=bool)

# Draw an 'X' (diagonals)
for i in range(3, 12):
    img[i, i - 1] = True
    img[i, 14 - i - 1] = True

for i in range(3, 12):
    img[i, i] = True
    img[i, 14 - i] = True

for i in range(3, 12):
    img[i, i + 1] = True
    img[i, 14 - i + 1] = True

img[7, 3:12] = True

img[1, 7] = True
img[13, 7] = True


# ----------------------------
# 2. 構造要素を用意する (A: 4近傍, B: 8近傍)
# ----------------------------
se_cross = generate_binary_structure(rank=2, connectivity=1)
se_square = generate_binary_structure(rank=2, connectivity=2)

# ----------------------------
# 3. 収縮と膨張を実行
# ----------------------------
erosion_cross = binary_erosion(img, structure=se_cross)
erosion_square = binary_erosion(img, structure=se_square)

dilation_cross = binary_dilation(img, structure=se_cross)
dilation_square = binary_dilation(img, structure=se_square)

# ----------------------------
# 4. 図を出す
# ----------------------------
def show_image(array, title):
    plt.figure()
    plt.imshow(array * -1, cmap='gray', interpolation='nearest')
    plt.title(title)
    plt.grid(True, which='both', color='gray', linewidth=0.5)
    plt.axis('on')
    ax = plt.gca()
    ax.set_xticks(np.arange(-.5, array.shape[1], 1))
    ax.set_yticks(np.arange(-.5, array.shape[0], 1))
    ax.set_xticklabels([])
    ax.set_yticklabels([])


show_image(img,               "Original pattern")
show_image(erosion_cross,     "Erosion with 4‑neighbour SE (cross)")
show_image(erosion_square,    "Erosion with 8‑neighbour SE (square)")
show_image(dilation_cross,    "Dilation with 4‑neighbour SE (cross)")
show_image(dilation_square,   "Dilation with 8‑neighbour SE (square)")

plt.tight_layout()
plt.show()
```]