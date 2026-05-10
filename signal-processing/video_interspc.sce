// video_interspc   2020/05/04
//
// atomsInstall("IPCV");

if ~exists("imread", "n") then
    disp("Loading IPCV…");
    atomsLoad("IPCV");
end

clear;          // Clear all variables
// xdel(winsid()); // Delete all the remaining graphic windows
close(winsid()); // Delete all the remaining graphic windows


// interspc()
function y=interspc(x1, x2)
    [height, width] = size(x1);
    y(:,:) = abs(double(x1)-double(x2));
endfunction

// Paremeters
// frames = 100;                                 // (Camera) Number of frames to be captured
hist_ymax = 10000;                               // (File)   Max y value of histogram
filename="video.avi";                           // (File)   Video filename

// Initialization
// n = camopen(0);                              // (Camera) Open 0th camera
[frames,width,height,fps]=aviinfo(filename);    // (File)   Get and display information of Video file
disp("Video: [Frames,Width,Height]="+sci2exp([frames,width,height]));  // (File)
n = aviopen(filename);                          // (File)   

f1=gcf();                                       // 0th graphic window for image preview
f2=scf();                                       // 1st graphic window for processed image
f3=scf();                                       // 2nd graphic window for histogram
a=f3.children;                                      // handle to axes graphic entity of f3
a.box = "on";                                       // Configuration to enclose histogram in a box
a.tight_limits = "on"                               // Each axis exactly fits with the min/max values
a.auto_clear = "on"                                 // Erase previous histogram before re-drawing
a.grid = [1,1, -1];                                 // Enable to draw grids for x, y axes.
a.x_ticks = tlist(["ticks","locations","labels"], (0:32:256)',string(0:32:256)');           // x tics
a.y_ticks = tlist(["ticks","locations","labels"], (0:1000:10000)',string(0:1000:10000)');   // y tics

// im_new = rgb2gray(camread(n));            // (Camera) capture next frame
im_new = rgb2gray(avireadframe(n));          // (File)   read next frame
im_old = im_new;
scf(f1);
imshow(uint8(im_new),1);
scf(f2);
im_out = interspc(im_new, im_old);
im_old = im_new;
imshow(uint8(im_out),1);
scf(f3);
edges = 0:255;
histplot(edges, im_out, normalization=%f, strf="011",rect=[0,0,255,hist_ymax], style=2);
disp("Paused. Align 3 windows and then type resume.");
pause;

// Main loop
tic();                                          // To store a current timestamp.
for cnt = 1:frames-1
    drawlater();
    // im_new = rgb2gray(camread(n));            // (Camera) capture next frame
    im_new = rgb2gray(avireadframe(n));          // (File)   read next frame
    scf(f1);
    imshow(im_new,1);
    scf(f2);
    im_out = interspc(im_new, im_old);
    im_old = im_new;
    imshow(uint8(im_out),1);
    scf(f3);
    histplot(256, im_out, normalization=%f, strf="011",rect=[0,0,255,hist_ymax], style=2);
    drawnow();
end

t = toc();                                      // Obtain collapsed time after invoking tic()
disp("Achieved FPS : " + string(cnt/t));

// Epilogue
// camcloseall();                               // (Camera) close all cameras
avicloseall();                                  // (File)   close all video files
disp("Finished.")
// EOF
