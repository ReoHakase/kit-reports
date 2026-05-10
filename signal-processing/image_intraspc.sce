// image_intraspc   2020/05/04
//
if ~exists("imread", "n") then
    disp("Loading IPCV…");
    atomsLoad("IPCV");
end

clear;          // Clear all variables
// xdel(winsid()); // Delete all the remaining graphic windows
close(winsid()); // Delete all the remaining graphic windows

// intraframe simple predictive coding
function y=intraspc(x)
    [height, width] = size(x);
    y(:,1)      =double(x(:,1));
    y(:,2:width)=abs(double(x(:,2:width))-double(x(:,1:width-1)));
endfunction

// Parameters
hist_ymax = 10000;          // Max y value of histogram

// Image load
im_in_rgb  = imread("fireworks2.png");
[height,width,channel] = size(im_in_rgb);
disp("Image: [Height,Width,Channel]="+sci2exp([height,width,channel]));

// Processing
im_gray = rgb2gray(im_in_rgb);
im_filt = intraspc(im_gray);

// Display images
f1=gcf();                                       // 0th graphic window for image preview
drawlater();
subplot(121);imshow(im_gray);title("Grayscale");
subplot(122);imshow(uint8(im_filt));title("Filtered");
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
subplot(121);histplot(256, double(im_gray), normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("Grayscale");
subplot(122);histplot(256, im_filt, normalization=%f, strf="011",rect=[0,0,256,hist_ymax], style=2);title("Filtered");
drawnow();

disp("Finished.")
// EOF
