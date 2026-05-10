// grab.sce
// You can capture a frame with Webacm if you replace the imread() call with the follwing codes
n = camopen(0);
im_in_rgb = camread(n);
while 1
    im_in_rgb = camread(n);
    br = imdisplay(im_in_rgb, 'Press any key to exit');
    if br == -1
        break
    end
end
imdestroyall;
camcloseall;
