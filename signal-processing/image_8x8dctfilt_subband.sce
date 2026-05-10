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
