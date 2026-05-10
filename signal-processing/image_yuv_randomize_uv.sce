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
im_in_rgb  = imread("balloons.png");
[height,width,channel] = size(im_in_rgb);
disp("Image: [Height,Width,Channel]="+sci2exp([height,width,channel]));

// Processes
im_in_yuv = rgb2ycbcr(im_in_rgb);
im_in_y = im_in_yuv(:,:,3);
im_in_u = im_in_yuv(:,:,1);   // Cb: B-Y
im_in_v = im_in_yuv(:,:,2);   // Cr: R-Y

// XOR
rand("seed", 42);          // seed randomizer
rand_u = uint8( grand(height, width, "uin", 0, 255) );
rand_v = uint8( grand(height, width, "uin", 0, 255) );
im_out_y = im_in_y;                                  
im_out_u = bitxor(im_in_u, rand_u);                  // U ^ random
im_out_v = bitxor(im_in_v, rand_v);                  // V ^ random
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
