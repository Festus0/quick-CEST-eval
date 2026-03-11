function freezeColors(h)
% FREEZECOLORS: Lock the colors of an image to the current colormap.
%
% This function is useful when you want to display multiple images with
% different colormaps in the same figure. It freezes the colors of indexed
% images so that changes to the colormap or caxis do not affect the image.
%
% Usage:
%   freezeColors works on the current axis (gca), or you can specify an axis handle.
%
% Example:
%   subplot(2,1,1); imagesc(X); colormap hot; freezeColors
%   subplot(2,1,2); imagesc(Y); colormap hsv; freezeColors
%
% Note: Colorbars must be explicitly frozen using freezeColors(colorbar).
%
% This function is part of the toolbox to enhance visualisation in CEST MRI
% data analysis.

if nargin < 1,
    h = gca;
end

imh = findobj(h, 'type','image'); %find all images in this axis
cmap = colormap;
cax = caxis;
nColors = size(cmap,1);

% convert image color indexes into colormap to true color data using 
%  current colormap
for hh = imh',
    cdata = get(hh,'cdata');
    scalemode = get(hh,'cdatamapping');
    
    if size(cdata,3) == 1, %it's an indexed image
        siz = size(cdata);
        %save original indexed data for use with unfreezeColors
        %  not sure how new saveappdata is, so provide userdata alternative
        try
            setappdata(hh, 'JRI_freezeColorsData', {cdata scalemode});
        catch
            if isempty(get(hh,'userdata')),
                set(hh,'userdata',{cdata scalemode})
            else
                warning('Image already has userdata. freezeColors would overwrite it, so we''ll skip this image. If you want to overwrite the userdata, you can edit this m-file.')
                continue
            end
        end
        
        %convert cdata to indexes into colormap
        if strcmp(scalemode,'scaled'),
            %4/19/06 JRI, Accommodate scaled display of integer cdata: 
            %       in MATLAB, uint * double = uint, so must coerce cdata to double
            %       Thanks to O Yamashita for pointing this need out
            idx = ceil( (double(cdata) - cax(1)) / (cax(2)-cax(1)) * nColors);
        else %direct mapping
            idx = cdata;
        end
        %clamp to [1, nColors]
        idx(idx<1) = 1;
        idx(idx>nColors) = nColors;
        
        %handle nans
        idx(isnan(idx))=1;
        
        %make true color image
        realcolor = [];
        for i = 1:3,
            c = cmap(idx,i);
            c = reshape(c,siz);
            realcolor(:,:,i) = c;
        end
        set(hh,'cdata',realcolor);
    end %if indexed images
end %loop on images

