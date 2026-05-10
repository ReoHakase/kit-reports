#import "../template.typ": *

// Take a look at the file `template.typ` in the file panel
// to customize this template and discover how it works.
#show: project.with(
  subject: "2025年度 プロジェクト実習II",
  title: "信号処理 第5週レポート",
  authors: (
    (name: "白田 連大 (Reo HAKUTA)", org: "京都工芸繊維大学 情報工学課程 3回生 学籍番号 23122505", email: "reonaldhkt@gmail.com"),
  ),
)

= 目的

#h(1em)ディジタル信号処理による映像・画像の圧縮符号化に関する基礎的な考え⽅やスキルを習得することを⽬的とする。


= 【スクリプト開発 3】 

image_8x8dctfilt.sce をベースとして，下
記[1], [2]の機能を実現する Scilab スクリプトの
開発をそれぞれ試みなさい．余⼒があれば，
video_interspc.sce を参考に，動画像にも対
応する Scilab スクリプトの開発にも挑戦しなさい

== [1]

演習問題 4 の知⾒に基づいて，画素値の平均
値を計算することなく，fdct_8x8block()
の出⼒のみを⽤いて，8×8 画素ブロック単位
で画素値を平均化する Scilab スクリプトを開
発しなさい。
 ここで「8×8 画素ブロック単位で画素値を
平均化する」とは，「ある 8×8 画素ブロック
内の 64 画素を，その 64 画素の平均値で塗り
潰す」という処理を，画像中の全ての 8×8 画
素ブロックに適⽤することを意味する．
 本課題では，2 次元 IDCT 変換を⽤いずに，
fdct_8x8block()を書き換えて，「原画像
を受け取って，8×8 画素ブロック単位で画素
値を平均化した画像を出⼒する」関数
fdct_8x8block_mean()を作成するとよ
い． 

上記の要件(静画像のみ)を満たすスクリプト`image_8x8dctfilt_mean.sce`を実装した。

#figure(
  caption: [8×8 画素ブロック単位でDCTのみで画素値を平均化した画像 `glasses.png`],
  image("figs/week5/block_mean.png")
)<BlockMean>

== [2]

同じ DCT 成分をまとめてブロック化するこ
とを映像フレームのサブバンドモードと呼
び，1 つのブロックをサブバンドと呼ぶ．
image_8x8dctfilt.sce をベースとして，
im_fdct からサブバンドモードを⽣成・表⽰
する Scilab スクリプトを開発しなさい．
fdct_8x8block()の出⼒を受け取り，各 8
×8DCT ブロックからある周波数成分を集
めてサブバンドを作成し，それらを縦横に並
べ て サ ブ バ ン ド モ ー ド を 作 成 す る 関 数
dct2subband() を作成するとよい．
fdct_8x8block()とほぼ同じ構造で作成
できる．例えば，⼊⼒画像を VGA(縦 480×横 640 画素)とすると，1 つのサブバンドのサ
イズは，60×80 画素であり，これらのサブバ
ンドを 8×8 個並べて，480×640 画素の出⼒
画像を形成する．サブバンド画像は，どのよ
うな縞模様(DCT 変換基底)が元の画像のど
こに分布しているのかを観察するのに都合
がよい。

特に[2]では，様々な⼊⼒画像でサブバンド画像の
⽣成を試みて，縞模様の出現状況が異なるサブバ
ンド画像を何種類か収集すること．その上で，⼊
⼒画像の性質と縞模様の出現状況との対応関係
について考察しなさい．

上記の要件を満たすスクリプト`image_8x8dctfilt_subband.sce`を実装した。また、@Subband, @SubbandIcecream, @SubbandSky, @SubbandBamboo のように、様々な入力画像でサブバンド画像の生成を試みた。

#figure(
  caption: [画像`glasses.png`],
  image("glasses.png")
)<Glasses>

#figure(
  caption: [DCTで画像 `glasses.png`のサブバンドモードを作成した処理結果],
  image("figs/week5/subband.png")
)<Subband>

#figure(
  caption: [画像`icecream.png`],
  image("icecream.png", width: 30%)
)<Icecream>

#figure(
  caption: [DCTで画像 `icecream.png`のサブバンドモードを作成した処理結果],
  image("figs/week5/subband_icecream.png", width: 90%)
)<SubbandIcecream>

#figure(
  caption: [画像`sky.png`],
  image("sky.png", width: 50%)
)<Sky>

#figure(
  caption: [DCTで画像 `sky.png`のサブバンドモードを作成した処理結果],
  image("figs/week5/subband_sky.png")
)<SubbandSky>

#figure(
  caption: [画像`bamboo.png`],
  image("bamboo.png", width: 50%)
)<Bamboo>

#figure(
  caption: [DCTで画像 `bamboo.png`のサブバンドモードを作成した処理結果],
  image("figs/week5/subband_bamboo.png")
)<SubbandBamboo>

=== 考察

全体的に色が分布している(色違いの物体が偏りなく分布している)画像 @Icecream では、縦縞DCT成分も横縞DCT成分もほぼ同等に分布していた。そのため、サブバンドモードの出力画像は対称性が高かった。

また、縦縞模様が少なく、横縞模様が多い @Sky のような画像では、縞模様が最も左の列(純粋な横縞)に強くDCT成分が集中していた。

一方で、横縞模様が少なく、縦縞模様が多い @Bamboo のような画像では、縞模様が最も上の行(純粋な縦縞)に強くDCT成分が集中していた。

= 【演習問題 5】
YouTube の動画投稿では，画素データに対する
ク ロ マ サ ブ サ ン プ リ ン グ は 4:2:0 ， す な わ ち
YUV4:2:0 が推奨されている．その理由，具体的
には YUV4:2:2 でもなく，YUV4:1:1 でもない理
由を，それぞれ推測して答えなさい．データ量と
画質，という 2 種類の観点について考慮すること
を推奨する．
さらに，YUV4:2:2 が推奨される(=YouTube と
は異なる）ような⽤途は何かについても，理由を
付して推測して答えれば加点する．


YouTube が推奨するクロマサブサンプリング方式は YUV4:2:0 である。クロマサブサンプリング（色差間引き）とは、人間の視覚が輝度情報に比べて色差情報に鈍感であるという特性を利用し、色差成分（U, V）だけを空間的に間引いてデータ量を削減する手法である。YUV4:2:0 は水平方向と垂直方向の双方で色差を 2:1 の割合で間引くため、4:4:4 に対して概ね半分のデータ量で済む。YouTube のように膨大な視聴者に対して映像を同時配信するサービスでは、総トラフィックとストレージを抑制することが最重要課題であり、1 ビットでも減らす努力が不可欠となる。その点で 4:2:0 は 4:2:2 より約 25～30％程度データ量を節約でき、4:1:1 と同程度の削減率を保ちながらも、国際的な圧縮標準（MPEG-2、H.264/AVC、H.265/HEVC、AV1 など）が最適化しているフォーマットであるため、符号化効率とデコーダ実装の両面で優位性がある。

画質面でも 4:2:0 の選択は合理的である。人間の視覚は輝度成分に対して色差成分の解像度要求が低く、水平方向だけでなく垂直方向でもおおよそ 1/2 程度の精細度しか必要としない。そのため、4:2:2 のように垂直方向の色差解像度を保持しても、視聴者の主観的評価において向上が限定的であり、ビットレート増加分に見合う価値が薄い。一方で 4:1:1 は水平方向だけを 4:1 に間引く方式であり、斜め線や細線部で色にじみや偽色が目立ちやすく、高精細な HD や 4K 映像では破綻が顕著に現れる。また、4:1:1 は国際標準コーデックの主流プロファイルから外れている場合が多く、再サンプリング処理も 4 画素周期で複雑化するため、符号化効率が劣る。結果として、データ量と画質のバランス点として 4:2:0 が最も現実的であるという結論に至る。

他方、YUV4:2:2 を推奨し得る用途も存在する。放送局内の収録・編集や、映画・ドラマ制作のオフライン編集では、後工程でのカラーグレーディングやクロマキー合成、再圧縮を繰り返す処理が避けられない。こうした環境では垂直方向の色差解像度低下が微妙な境界の破綻やキー抜き精度の低下につながるため、4:2:2 が適したトレードオフとなる。医療映像や科学観測映像のように色の微妙な差異が診断や解析に影響する分野でも、4:2:2 以上の色差解像度が要求される。大量同時配信を前提としない、あるいは再制作・解析過程で画質劣化を極力避けたい用途においては、4:2:2 のビットレート増加が妥当な投資と判断される。

= 付録

== `image_8x8dctfilt_mean.sce`

#sourcecode[```
// image_8x8dctfilt_mean
// 
clear;          // Clear all variables
// xdel(winsid()); // Delete all the remaining graphic windows
close(winsid()); // Delete all the remaining graphic windows

// 8x8 DCT
function y=fdct_8x8block(x)
    [height, width] = size(x);
    num_br = fix(height/8); num_bc = fix(width/8);   // number of block row and coloumn

    for br=1:num_br
        for bc=1:num_bc
            y1 = 0.125*imdct(x(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc))+128;
            y1(1,1) = y1(1,1)-128;
            y(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc) = y1;
        end
    end
endfunction

// 8x8 iDCT
function y=idct_8x8block(x)
    [height, width] = size(x);
    num_br = fix(height/8); num_bc = fix(width/8);   // number of block row and coloumn

    for br=1:num_br
        for bc=1:num_bc
            y1 = 8*(double(x(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc))-128);
            y1(1,1) = y1(1,1)+1024;
            y2 = imidct(y1);
            y(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc) = max(min(255, y2), 0);
        end
    end
endfunction

// 8x8 画素ブロック単位で画素値を平均化する関数
// DCT変換の知見 X(1,1) = 1/8 * Σ Σ x(m,n) を使用
// 2次元IDCT変換を使わずに平均値で塗りつぶす
function y=fdct_8x8block_mean(x)
    [height, width] = size(x);
    num_br = fix(height/8); num_bc = fix(width/8);   // number of block row and coloumn
    y = zeros(height, width);

    for br=1:num_br
        for bc=1:num_bc
            // 8x8ブロックを取得
            block = x(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc);
            
            // DCT変換を適用
            dct_block = 0.125*imdct(block)+128;
            dct_block(1,1) = dct_block(1,1)-128;
            
            // (1,1)成分（DCコンポーネント）から平均値を計算
            // X(1,1) = 1/8 * Σ Σ x(m,n) なので、平均値 = X(1,1)/8
            // dct_blockはすでに0.125倍(1/8倍)されているので、そのまま使う
            mean_value = dct_block(1,1);
            
            // 平均値で8x8ブロック全体を塗りつぶし
            y(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc) = mean_value * ones(8, 8);
        end
    end
endfunction

// 8x8 parametric filter
function y=filt_8x8block(x, f_pass)
    [height, width] = size(x);
    num_br = fix(height/8); num_bc = fix(width/8);   // number of block row and coloumn
    f_mask = -128*(f_pass-1);

    for br=1:num_br
        for bc=1:num_bc
            y1 = f_pass.*x(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc) + f_mask;
            y(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc) = y1;
        end
    end
endfunction

// Filter coefficients: 1 for pass, 0 for cut
filt_LCF = [    0, 0, 1, 1, 1, 1, 1, 1; ..
                0, 1, 1, 1, 1, 1, 1, 1; ..
                1, 1, 1, 1, 1, 1, 1, 1; ..
                1, 1, 1, 1, 1, 1, 1, 1; ..
                1, 1, 1, 1, 1, 1, 1, 1; ..
                1, 1, 1, 1, 1, 1, 1, 1; ..
                1, 1, 1, 1, 1, 1, 1, 1; ..
                1, 1, 1, 1, 1, 1, 1, 1 ];

filt_HCF = [    1, 1, 1, 1, 1, 1, 1, 1; ..
                1, 1, 1, 1, 1, 1, 1, 0; ..
                1, 1, 1, 1, 1, 1, 0, 0; ..
                1, 1, 1, 1, 1, 0, 0, 0; ..
                1, 1, 1, 1, 0, 0, 0, 0; ..
                1, 1, 1, 0, 0, 0, 0, 0; ..
                1, 1, 0, 0, 0, 0, 0, 0; ..
                1, 0, 0, 0, 0, 0, 0, 0 ];

filt_EXF = [    1, 1, 1, 0, 0, 0, 0, 0; ..
                1, 1, 1, 0, 0, 0, 0, 0; ..
                1, 1, 1, 0, 0, 0, 0, 0; ..
                1, 1, 1, 0, 0, 0, 0, 0; ..
                1, 1, 1, 0, 0, 0, 0, 0; ..
                1, 1, 1, 0, 0, 0, 0, 0; ..
                1, 1, 0, 0, 0, 0, 0, 0; ..
                1, 0, 0, 0, 0, 0, 0, 0 ];
                
filt_CMP = [ 1 1 1 1 1 1 0 0 ; ..
             1 1 1 1 1 1 0 0 ; ..
             1 1 1 0 0 0 0 0 ; ..
             1 1 0 0 0 0 0 0 ; ..
             1 1 0 0 0 0 0 0 ; ..
             1 0 0 0 0 0 0 0 ; ..
             0 0 0 0 0 0 0 0 ; ..
             0 0 0 0 0 0 0 0 ];

// Image load
im_in_rgb  = imread("glasses.png");
[height,width,channel] = size(im_in_rgb);
disp("Image: [Height,Width,Channel]="+sci2exp([height,width,channel]));

// Processing
im_gray = rgb2gray(im_in_rgb)(1:8*fix(height/8), 1:8*fix(width/8)) ; // trucation in 8th multiple

// 従来の処理
im_fdct = fdct_8x8block(im_gray);
im_filt = filt_8x8block(im_fdct, filt_CMP);
im_idct = idct_8x8block(im_filt);   // Try idct_8x8block_u8(im_dct); too.

// 新しい平均化処理
im_mean = fdct_8x8block_mean(im_gray);

// Display images
f1=gcf();                                       // 0th graphic window for image preview
drawlater();
subplot(221);imshow(im_gray);title("Grayscale");
subplot(222);imshow(uint8(im_fdct));title("DCT");
subplot(223);imshow(uint8(im_idct));title("IDCT (Filtered)");
subplot(224);imshow(uint8(im_mean));title("8x8 Block Mean");
drawnow();

a=gda();                                       // handle to default axes, It will be duplicated for new axes later.
a.box = "on";                                       // Configuration to enclose histogram in a box
a.tight_limits = "on"                               // Each axis exactly fits with the min/max values
a.auto_clear = "on"                                 // Erase previous histogram before re-drawing
a.grid = [1,1, -1];                                 // Enable to draw grids for x, y axes.
a.x_ticks = tlist(["ticks","locations","labels"], (0:32:256)',string(0:32:256)');           // x tics
a.y_ticks = tlist(["ticks","locations","labels"], (0:1000:10000)',string(0:1000:10000)');   // y tics

f2=scf();                                       // 1st graphic window for histogram

hist_ymax = 10000;                              // (File)   Max y value of histogram
drawlater();
subplot(221);histplot(256, double(im_gray), normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("Grayscale");
subplot(222);histplot(256, im_fdct, normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("DCT");
subplot(223);histplot(256, im_idct, normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("IDCT (Filtered)");
subplot(224);histplot(256, im_mean, normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("8x8 Block Mean");
drawnow();

disp("8x8ブロック単位での画素値平均化が完了しました。");
disp("Finished.")
// EOF
```]

== `image_8x8dctfilt_subband.sce`

#sourcecode[```
// image_8x8dctfilt_subband
// 
clear;          // Clear all variables
// xdel(winsid()); // Delete all the remaining graphic windows
close(winsid()); // Delete all the remaining graphic windows

// 8x8 DCT
function y=fdct_8x8block(x)
    [height, width] = size(x);
    num_br = fix(height/8); num_bc = fix(width/8);   // number of block row and coloumn

    for br=1:num_br
        for bc=1:num_bc
            y1 = 0.125*imdct(x(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc))+128;
            y1(1,1) = y1(1,1)-128;
            y(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc) = y1;
        end
    end
endfunction

// 8x8 iDCT
function y=idct_8x8block(x)
    [height, width] = size(x);
    num_br = fix(height/8); num_bc = fix(width/8);   // number of block row and coloumn

    for br=1:num_br
        for bc=1:num_bc
            y1 = 8*(double(x(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc))-128);
            y1(1,1) = y1(1,1)+1024;
            y2 = imidct(y1);
            y(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc) = max(min(255, y2), 0);
        end
    end
endfunction

// 8x8 parametric filter
function y=filt_8x8block(x, f_pass)
    [height, width] = size(x);
    num_br = fix(height/8); num_bc = fix(width/8);   // number of block row and coloumn
    f_mask = -128*(f_pass-1);

    for br=1:num_br
        for bc=1:num_bc
            y1 = f_pass.*x(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc) + f_mask;
            y(8*(br-1)+1:8*br, 8*(bc-1)+1:8*bc) = y1;
        end
    end
endfunction

// DCTからサブバンドモードへの変換
function y=dct2subband(x)
    [height, width] = size(x);
    num_br = fix(height/8); num_bc = fix(width/8);   // ブロック行数・列数
    
    // 入力画像と同じサイズの出力画像を初期化
    y = zeros(height, width);
    
    // 8x8ブロック内の各DCT係数位置(i,j)について処理
    for i=1:8
        for j=1:8
            // 出力画像内のサブバンド位置を計算
            subband_row_start = (i-1) * num_br + 1;
            subband_row_end = i * num_br;
            subband_col_start = (j-1) * num_bc + 1;
            subband_col_end = j * num_bc;
            
            // 全ての8x8ブロックから位置(i,j)の係数を収集
            for br=1:num_br
                for bc=1:num_bc
                    // ブロック(br,bc)の位置(i,j)の係数を取得
                    coeff = x(8*(br-1)+i, 8*(bc-1)+j);
                    // 対応するサブバンドに配置
                    y(subband_row_start+br-1, subband_col_start+bc-1) = coeff;
                end
            end
        end
    end
endfunction

// Filter coefficients: 1 for pass, 0 for cut
filt_LCF = [    0, 0, 1, 1, 1, 1, 1, 1; ..
                0, 1, 1, 1, 1, 1, 1, 1; ..
                1, 1, 1, 1, 1, 1, 1, 1; ..
                1, 1, 1, 1, 1, 1, 1, 1; ..
                1, 1, 1, 1, 1, 1, 1, 1; ..
                1, 1, 1, 1, 1, 1, 1, 1; ..
                1, 1, 1, 1, 1, 1, 1, 1; ..
                1, 1, 1, 1, 1, 1, 1, 1 ];

filt_HCF = [    1, 1, 1, 1, 1, 1, 1, 1; ..
                1, 1, 1, 1, 1, 1, 1, 0; ..
                1, 1, 1, 1, 1, 1, 0, 0; ..
                1, 1, 1, 1, 1, 0, 0, 0; ..
                1, 1, 1, 1, 0, 0, 0, 0; ..
                1, 1, 1, 0, 0, 0, 0, 0; ..
                1, 1, 0, 0, 0, 0, 0, 0; ..
                1, 0, 0, 0, 0, 0, 0, 0 ];

filt_EXF = [    1, 1, 1, 0, 0, 0, 0, 0; ..
                1, 1, 1, 0, 0, 0, 0, 0; ..
                1, 1, 1, 0, 0, 0, 0, 0; ..
                1, 1, 1, 0, 0, 0, 0, 0; ..
                1, 1, 1, 0, 0, 0, 0, 0; ..
                1, 1, 1, 0, 0, 0, 0, 0; ..
                1, 1, 0, 0, 0, 0, 0, 0; ..
                1, 0, 0, 0, 0, 0, 0, 0 ];
                
filt_CMP = [ 1 1 1 1 1 1 0 0 ; ..
             1 1 1 1 1 0 0 0 ; ..
             1 1 1 0 0 0 0 0 ; ..
             1 1 0 0 0 0 0 0 ; ..
             1 1 0 0 0 0 0 0 ; ..
             1 0 0 0 0 0 0 0 ; ..
             0 0 0 0 0 0 0 0 ; ..
             0 0 0 0 0 0 0 0 ];

// Image load
im_in_rgb  = imread("bamboo.png");
[height,width,channel] = size(im_in_rgb);
disp("Image: [Height,Width,Channel]="+sci2exp([height,width,channel]));

// Processing
im_gray = rgb2gray(im_in_rgb)(1:8*fix(height/8), 1:8*fix(width/8)) ; // trucation in 8th multiple
im_fdct = fdct_8x8block(im_gray);
im_filt = filt_8x8block(im_fdct, filt_CMP);
im_idct = idct_8x8block(im_filt);   // Try idct_8x8block_u8(im_dct); too.

// DCT係数からサブバンドモードを生成
im_subband = dct2subband(im_fdct);

// Display images
f1=gcf();                                       // 0th graphic window for image preview
drawlater();
subplot(231);imshow(im_gray);title("Grayscale");
subplot(232);imshow(uint8(im_fdct));title("DCT");
subplot(233);imshow(uint8(im_subband));title("Subband Mode");
subplot(234);imshow(uint8(im_filt));title("Filtered");
subplot(235);imshow(uint8(im_idct));title("IDCT");
drawnow();

// ヒストグラム解析の表示
a=gda();                                       // handle to default axes, It will be duplicated for new axes later.
a.box = "on";                                       // Configuration to enclose histogram in a box
a.tight_limits = "on"                               // Each axis exactly fits with the min/max values
a.auto_clear = "on"                                 // Erase previous histogram before re-drawing
a.grid = [1,1, -1];                                 // Enable to draw grids for x, y axes.
a.x_ticks = tlist(["ticks","locations","labels"], (0:32:256)',string(0:32:256)');           // x tics
a.y_ticks = tlist(["ticks","locations","labels"], (0:1000:10000)',string(0:1000:10000)');   // y tics

f2=scf();                                       // 1st graphic window for histogram

hist_ymax = 10000;                              // (File)   Max y value of histogram
drawlater();
subplot(231);histplot(256, double(im_gray), normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("Grayscale");
subplot(232);histplot(256, im_fdct, normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("DCT");
subplot(233);histplot(256, im_subband, normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("Subband Mode");
subplot(234);histplot(256, im_filt, normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("Filtered");
subplot(235);histplot(256, im_idct, normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("IDCT");
drawnow();

// サブバンドサイズ情報の出力
[sb_height, sb_width] = size(im_subband);
num_br = fix(sb_height/8); 
num_bc = fix(sb_width/8);
disp("各周波数成分のサブバンドサイズ: " + string(num_br) + "x" + string(num_bc) + " 画素");
disp("サブバンド総数: 8x8 = 64個の周波数成分");

disp("Finished.")
// EOF

```]