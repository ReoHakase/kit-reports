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
// size(im_in_rgb) //    480.   480.   3.

// Processes
im_in_r = im_in_rgb(:,:,1);
im_in_g = im_in_rgb(:,:,2);
im_in_b = im_in_rgb(:,:,3);

third = floor(height/3);
im_out_rgb = im_in_rgb;
im_out_rgb(1:third,:, 2:3) = 0; // 上段, GB=0
im_out_rgb(third+1:2*third,:,[1 3]) = 0; // 中段, RB=0
im_out_rgb(2*third+1:$,    :, 1:2) = 0;   // 下段, RG=0

im_out_r = im_out_rgb(:,:,1);
im_out_g = im_out_rgb(:,:,2);
im_out_b = im_out_rgb(:,:,3);

// Display images
f1=gcf();                                       // 0th graphic window for image preview
drawlater();
subplot(241);imshow(im_in_rgb);title("Original");
subplot(242);imshow(im_in_r);title("Original:R");
subplot(243);imshow(im_in_g);title("Original:G");
subplot(244);imshow(im_in_b);title("Original:B");
subplot(245);imshow(im_out_rgb);title("Processed");
subplot(246);imshow(im_out_r);title("Processed:R");
subplot(247);imshow(im_out_g);title("Processed:G");
subplot(248);imshow(im_out_b);title("Processed:B");
drawnow();

disp("Finished.")
// EOF
