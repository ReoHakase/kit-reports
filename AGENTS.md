# Jupiter Notebook レポート書式規約

- 日本語の常体を使用する。(だ、である)
- Typst のレポートに記述することは書かなくて良い
- 図には日本語を用いる

必ず`matplotlib_fontja`で日本語フォントに対応させる。スタイル設定を変更した後は、明示的に`japanize()`を呼び出す。

```py
import matplotlib.pyplot as plt
import matplotlib_fontja

# グラフのスタイル設定
plt.style.use('seaborn-v0_8-darkgrid')

# 日本語フォントの設定
matplotlib_fontja.japanize()
```

# Typst レポート書式規約

## 基本

- 日本語の常体を使用する。(だ、である)
- `template.typ`をインポートして使用する。
- 実験目的が正しく書かれている。
- 実験方法と実験器具と実験環境が正しく書かれている。
- 結果に基づいた考察がなされている。
- 見出しと図表のみの段落は避ける。必ず自然な流れの導入文章を書いて図表を提示する。
- 物理量はインライン数式で単位付きで書く。`$2.982159 times 10^(-5) ["Pa·s"]$`
- 設問の問題文が明確に与えられているときは、`#quoteblock[]`で囲み、問題文を明示する。
- すべての図表は本文中で参照する。

## 数式

Typst は LaTeX 非互換であるため、適宜ドキュメントを参照する。

**Typst 数式記法の規約** - このリポジトリで使用している Typst での数式の書き方の規約をまとめたドキュメントです。

**基本的な記法:**
数式は `$` と `$` で囲みます。インライン数式は `$x = 1$` のように記述し、ブロック数式は独立した行で記述します。例: `$ eta = frac(pi r^4 rho^2 g h, 8 l m) $`

**分数:**
分数は `frac(分子, 分母)` の形式で記述します。例: `$frac(1, 2)$` → 1/2

**ギリシャ文字:**
ギリシャ文字はそのまま英字で記述します。よく使う例: `$alpha$`, `$beta$`, `$eta$`, `$rho$`, `$mu$`, `$theta$`, `$pi$`

**累乗と添字:**
累乗は `^` を使用（例: `$x^2$`）、添字は `_` を使用（例: `$x_1$`）します。複数文字の場合は括弧で囲みます（例: `$x_(n+1)$`）。

**演算子:**
掛け算は `times`（例: `$2 times 3$`）、プラスマイナスは `plus.minus`（例: `$x plus.minus 0.1$`）、割り算は `frac()` または `/` を使用します。

**微分:**
通常の微分は `"d"` を文字列として使用します（例: `$frac("d"v, "d"y)$`）。または `$frac(d v, d t)$` のように文字列なしでも可能です。偏微分には `partial` を使用し（例: `$frac(partial f, partial x)$` → ∂f/∂x）、二階微分は `$frac(d^2 theta, d t^2)$` のように記述します。

**関数:**
平方根は `sqrt()`（例: `$sqrt(2)$`）、絶対値は `abs()`（例: `$abs(x)$`）を使用します。自然対数は `ln`、指数関数は `exp[]` または `exp()` を使用します（例: `$ln R$`, `$exp[B(1/T - 1/T_1)]$`）。三角関数は `sin`, `cos`, `tan` をそのまま使用します（例: `$sin theta$`, `$cos alpha$`）。

**単位:**
単位は必ず角括弧 `[]` で囲みます。複合単位の例: `["Pa·s"]`, `["kg/m"^3]`, `["°C"]`。指数を含む単位の例: `["m"^2]`, `["s"^(-1)]`。科学的記数法は `times 10^(-4)` の形式を使用します（例: `$eta = 8.6 times 10^(-4) ["Pa·s"]$`, `$2.5 times 10^(-3) ["m"]$`）。

**矢印と記号:**
右矢印は `arrow.r` →、双方向矢印は `arrow.r.double` または `<=>` → ⇔、ゆえには `therefore` → ∴ を使用します。近似は `~` または `approx` → ≈、定義は `:=` を使用します。

**式番号とレイアウト:**
式番号は式の末尾に `#h(2em) "(3.1)"` のように追加します（例: `$F = m a #h(2em) "(1.1)"$`）。複数行の式では改行に `\` を使用し、揃えには `&` を使用します。例:

```typst
$
a &= 1.0040 plus.minus 0.0001 ["g/cm"^3]\
b &= -0.000279 plus.minus 0.000002 ["g/cm"^3/"°C"]
$
```

**スペース:**
水平スペースは `space` または `quad` を使用します（例: `$x space y$`, `$x quad y$`）。インデントには `#h(1em)` または `#h(2em)` を使用します。

**テキストと強調:**
数式内のテキストはダブルクォートで囲みます（例: `$"最確値" = 27.7$`）。強調には太字 `*text*` を使用します（数式外）。

**合計記号と場合分け:**
合計記号は `sum` を使用し、添字は `sum_(i=1)^n` のように記述します（例: `$sum_(i=1)^n x_i$`）。場合分けには `cases()` を使用します。例:

```typst
$
cases(
  x = 1 "if" space t > 0,
  x = 0 "otherwise"
)
$
```

**重要な注意点:**

1. 文字列の微分記号 - `"d"v/"d"y` のように、d を文字列として扱うことで明確に微分であることを示します。

2. 単位の一貫性 - 必ず角括弧で囲み、複合単位は適切にグループ化します。

3. 確率誤差の表記 - `plus.minus` を使用し、`$x = 27.7 plus.minus 0.1$` の形式で記述します。

4. 指数表記の一貫性 - 常に `times 10^()` の形式を使用します。

5. 複数行の揃え - `&` を使って等号位置を揃えます。

**よく使う例:**

確率誤差の式: `$ r = 0.6745 sqrt(frac(D, n-2)) $`

最確値: `$ Z = frac(1, n) sum_(i=1)^n q_i $`

誤差伝播: `$ r_eta = sqrt((frac(partial eta, partial r) r_r)^2 + (frac(partial eta, partial t) r_t)^2) $`

温度依存性: `$ R = R_1 exp[B(1/T - 1/T_1)] $`

```typst
$
eta (r, t, rho, h, l, m) = frac(pi r^4 t rho^2 g h, 8 l m)

arrow.r.double cases(
  (partial eta)/(partial r) = (partial)/(partial r) (frac(pi r^4 t rho^2 g h, 8 l m)) = frac(4 pi r^3 t rho^2 g h, 8 l m) = frac(4 eta, r),

  (partial eta)/(partial t) = (partial)/(partial t) (frac(pi r^4 t rho^2 g h, 8 l m)) = frac(pi r^4 rho^2 g h, 8 l m) = frac(eta, t),

  (partial eta)/(partial rho) = (partial)/(partial rho) (frac(pi r^4 t rho^2 g h, 8 l m)) = frac(2 pi r^4 t rho g h, 8 l m) = frac(2 eta, rho),

  (partial eta)/(partial h) = (partial)/(partial h) (frac(pi r^4 t rho^2 g h, 8 l m)) = frac(pi r^4 t rho^2 g, 8 l m) = frac(eta, h),

  (partial eta)/(partial l) = (partial)/(partial l) (frac(pi r^4 t rho^2 g h, 8 l m)) = -frac(pi r^4 t rho^2 g h, 8 l^2 m) = -frac(eta, l),

  (partial eta)/(partial m) = (partial)/(partial m) (frac(pi r^4 t rho^2 g h, 8 l m)) = -frac(pi r^4 t rho^2 g h, 8 l m^2) = -frac(eta, m)
)
$

$
Z_eta &= (3.141592 times (4.63 times 10^(-4) ["m"])^4 times 600 times (9.963 times 10^2 ["kg/m"^3])^2 times 9.8 ["m/s"^2] times 0.1229 ["m"]) / (8 times 0.6597 ["m"] times (2.293 times 10^(-2) ["kg"]))\ &= 8.553728 times 10^(-4) ["Pa·s"] = 8.55 times 10^(-4) ["Pa·s"]\
r_eta &= 8.553728 times 10^(-4) ["Pa·s"] times sqrt((frac(4 times 0.04 times 10^(-4) ["m"], 4.63 times 10^(-4) ["m"]))^2 + (frac(0["s"], 600["s"]))^2 + (frac(2 times 0.01612 times 10^2 ["kg/m"^3],  9.963 times 10^2 ["kg/m"^3]))^2 \ + (frac(0.05777 ["m"], 0.1229 ["m"]))^2 + (frac(0.0001756 ["m"], 0.6597 ["m"]))^2 + (frac(0.0001050 ["kg"], 2.293 times 10^(-2) ["kg"]))^2)\

&= 8.553728 times 10^(-4) ["Pa·s"] times sqrt(1.194203 times 10^(-3) + 0.000000 times 10^(-0) + 1.046999 times 10^(-9) \ + 2.452421 times 10^(-7) + 7.085300 times 10^(-8) + 2.096858 times 10^(-5))\
 &= 2.982159 times 10^(-5) ["Pa·s"] = 2.98 times 10^(-5) ["Pa·s"]\
$
```

## 図表

- 必ず`#figure`を使用して、図表題`caption`を設定する。
- 必ず`<FigureName>`を使用して、図表に参照名(reference)を付ける。PascalCase で命名する。
- 必ず表中に書かれた記号や略記の説明をする。

### 図 (画像)

`#image`を`width`オプションを指定して使用する。

```typst
#figure(
  caption: [候補4 HSL極座標グラデーション (`polargrad.png`)のYUV変換とブロック化の結果],
  image("figs/2-polargrad.png", width: 100%),
)<PolarGradBlock>
```

### 表

- `columns`オプションを使用して、表の列の幅もしくは数を指定する。
- `table.hline`, `table.vline`を使用して表の線を引く時は、0.5pt。
- 凡例・単位表記を記す。単位表記は、できるだけ見出し行/列に書く。

```typst
#figure(
  caption: "サンプルプログラムの動作確認の説明",
  table(
    columns: (1fr,1fr,1fr),
    [出力の行], [命令], [正しく動作している根拠],
    [11], [`START:ST ACC,(03H)`], [#lineref(<Mem>)で1Fが(03H)に格納されている。],
    [16], [`EOR ACC,ACC`], [ACCが0になっている。],
    [22], [`LOOP:ADD ACC,(03H)`], [ACCが0から1Fになっている。],
    [26], [`SUB IX,1`], [IXが6から5になっている。ZF=0になっている。],
    [30], [`BNZ LOOP`], [ZF=0でLOOPに分岐している。PCが0x3になっている。],
    table.hline(stroke: 0.5pt),
    [省略],[-],[IXのデクリメント後の値が0になるまでは同様の動作であるため。],
    table.hline(stroke: 0.5pt),
    [86], [`SUB IX,1`], [IXが1から0になっている。ZF=1になっている。],
    [90], [`BNZ LOOP`], [ZF=0でLOOPに分岐していない。ACCの値がBAになっている。],
    [93], [`HLT`], [プログラムが停止している。],
  )
)<SampleTable>
```

```typst
#figure(
  caption: [粘性係数計算用の物理量（SI単位系）],
  table(
    columns: 6,
    align: center,
    table.header(
      [測定回], [水温\ $T$ [°C]], [水の密度\ $rho$ [kg/m³]], [水面の高さ\ $h$ [m]], [毛細管の長さ\ $l$ [m]], [水の質量\ $m$ [kg]]
    ),
    [1], [28.35], [996.09035], [0.12265], [0.660], [0.0238],
    [2], [27.85], [996.22985], [0.12285], [0.659], [0.0231],
    [3], [27.75], [996.25775], [0.12245], [0.661], [0.0224],
    [4], [27.75], [996.25775], [0.12255], [0.659], [0.0226],
    [5], [27.75], [996.25775], [0.12295], [0.661], [0.0227],
    [6], [27.70], [996.27170], [0.12280], [0.659], [0.0227],
    [7], [27.65], [996.28565], [0.1229], [0.660], [0.0228],
    [8], [27.55], [996.31355], [0.1228], [0.660], [0.0226],
    [9], [27.45], [996.34145], [0.1234], [0.659], [0.0238],
    [10], [27.35], [996.36935], [0.1232], [0.659], [0.0228],
    table.vline(x: 1, stroke: 0.5pt),
    table.vline(x: 2, stroke: 0.5pt),
  )
)
```

### コードブロック

- `#sourcecode`もしくは`#sourcefile`を使用して、コードブロックを作成する。
- (任意) `highlighted`オプションを使用して、コードブロックの行をハイライトする。
- (任意) `showrange`オプションを使用して、コードブロックの行を表示範囲を必要な部分だけに制限する。
- (任意) `#lineref(<ReferenceName>)`を使用してコードブロックの行を参照できるよう、必要に応じて`// <ReferenceName>`を追加する。

````typst
#figure(
  caption: "サンプルプログラムの実行結果",
sourcecode(highlighted: (19,22), ```sh
 ReoHakase in  project2/cpu/src on   main  🤷5
❯ ./main
CPU0,PC=0x0> r sample.txt
CPU0,PC=0x0> s acc 1f
        acc=0x1f(31,31)    ix=0x00(0,0)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x0> s ix 06
        acc=0x1f(31,31)    ix=0x06(6,6)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x0> i
CPU0,PC=0x2> d
        acc=0x1f(31,31)    ix=0x06(6,6)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x2> i
CPU0,PC=0x3> d
        acc=0x00(0,0)    ix=0x06(6,6)   cf=0 vf=0 nf=0 zf=1
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
CPU0,PC=0x3> m 103
    | 100:  00 00 00 1f 00 00 00 00    | 108:  00 00 00 00 00 00 00 00 // <Mem>
CPU0,PC=0x3> i
CPU0,PC=0x5> d
        acc=0x1f(31,31)    ix=0x06(6,6)   cf=0 vf=0 nf=0 zf=0
        ibuf=0:0x00(0,0)    obuf=0:0x00(0,0)
```)
)<SampleCodeResult>

#lineref(<Mem>)で1Fが(03H)に格納されている。
````

```typst
#figure(
  caption: "Typst Configuration File",
  #sourcefile(
    label-regex: regex("\"(codelst.typ)\""),
    showrange: (1, 10),
    highlighted: (5, 6),
    highlight-labels: true,
    highlight-color: lime,
    read("typst.toml"),
    file:"typst.toml"
  )
)<SampleCodeFile>

See #lineref(<codelst.typ>) for the _entrypoint_.
```

````typst
#code-block[
  #sourcecode(
    numbers-start: 9,
    highlighted: (14,),
    highlight-labels: true,
    highlight-color: rgb(250, 190, 144),
    gutter: 2em,
    label-regex: regex("<([a-z-]+)>"),
    frame: code => block(width: 100%, fill: rgb(254, 249, 222), inset: 5pt, code),
  )[```typ
     #"hello world!" \
     #"\"hello\n  world\"!" \
     #"1 2 3".split() \ <split-example>
     #"1,2;3".split(regex("[,;]")) \
     #(regex("\d+") in "ten euros") \
     #(regex("\d+") in "10 euros")
    ```]
]

To reference a line use #cmd[lineref]:

- See #lineref(<split-example>) for an example of the `split()` function.
````

# その他の注意事項

p 値はあくまで統計的な有意差の有無を示すものであり、実際の錯視量（効果の大きさ）とは直接の関係はありません。したがって、「極めて大きな差（p<0.001）」という表現は適切ではなく、「非常に有意な差（p<0.001）」と記述するのが正確です。
