// image_8x8dctfiltered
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
im_in_rgb  = imread("glasses.png");
[height,width,channel] = size(im_in_rgb);
disp("Image: [Height,Width,Channel]="+sci2exp([height,width,channel]));

// Processing
im_gray = rgb2gray(im_in_rgb)(1:8*fix(height/8), 1:8*fix(width/8)) ; // trucation in 8th multiple
im_fdct = fdct_8x8block(im_gray);
im_filt = filt_8x8block(im_fdct, filt_CMP);
im_idct = idct_8x8block(im_filt);   // Try idct_8x8block_u8(im_dct); too.

// Display images
f1=gcf();                                       // 0th graphic window for image preview
drawlater();
subplot(221);imshow(im_gray);title("Grayscale");
subplot(222);imshow(uint8(im_fdct));title("DCT");
subplot(224);imshow(uint8(im_filt));title("Filtered");
subplot(223);imshow(uint8(im_idct));title("IDCT");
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
subplot(224);histplot(256, im_filt, normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("Filtered");
subplot(223);histplot(256, im_idct, normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("IDCT");
drawnow();

disp("Finished.")
// EOF
