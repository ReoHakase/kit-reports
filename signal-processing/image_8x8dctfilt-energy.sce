// image_8x8dctfiltered_with_energy_map.sce
//
// 8 × 8 DCT／iDCT デモ + 周波数エネルギー可視化
// 2025-07-11  –  fully self-contained version
// 英国英語表記（colour, initialise など）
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
