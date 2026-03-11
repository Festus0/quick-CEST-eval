% Authors: Dario Longo, Daisy Villano, Festus Slade
% Created: 15/06/2012
% Modified: 11/05/2021
%
% This script is the main analysis tool for CEST MRI data. It guides the user
% through the process of loading data, selecting parameters, and visualising
% results. The script is interactive and requires user input at various stages.
%
% Future improvements could include modularising the script into separate
% functions for data loading, processing, and visualisation to enhance
% maintainability and readability.


clear all;
close all;
iptsetpref('ImshowInitialMagnification','fit')
directory_pre_all=pwd;

%-----------------------------------------------------------------%
%                    Data Loading- Select study                   %
%-----------------------------------------------------------------%
% Prompt the user to select the directory containing the CEST MRI data.
directory=uigetdir('','Select acquisition directory');

% Prompt the user to choose the transfer sign for the analysis.
but_sign_st = questdlg('Choose transfer sign','','+','-','+');
if strcmp(but_sign_st,'+')
    sign_st=1;
    flag_integral=0;
end
if strcmp(but_sign_st,'-')
    sign_st=-1;
    flag_integral=1;
end

% Ask the user for the R2 factor and regularisation weight to use in the analysis.
R2factor=str2num(char(inputdlg('Which R2 factor to suppress noisy Z-spectra?' ,'',1, {'0.9'} )));
reg_weight=str2num(char(inputdlg('Which reg factor?' ,'',1, {'0.99'} )));

% Determine if the user wants to calculate the ratio between two contrast pools.
flag_ratio=0;
but_ratio= questdlg('Do you want to calculate the ratio beetween two contrast pools?','','Yes','No','No');
if strcmp(but_ratio,'Yes')
    flag_ratio=1;
end

cd(directory);

% Check if a morphological reference is available and load it if present.
but_morpho= questdlg('Do you have a morphological reference?','','Yes','No','No');
if strcmp(but_morpho,'Yes')
    directory_morph=uigetdir('','Select the folder(number) where the anatomical reference is stored');
    [img_morph , hdr_morph ] = readBruker(directory_morph);
    img_morph=img_morph./hdr_morph.slope;
    size_x=hdr_morph.size_xy(1);
    size_y=hdr_morph.size_xy(2);
    image=double(img_morph);
end

%%
%-----------------------------------------------------------------%
%                  Select file in study                           %
%-----------------------------------------------------------------%
% Prompt the user to select the directory containing the CEST pre image.
directory_scan=uigetdir('','Select the folder(number) where the CEST pre image is stored');
[img_pre , hdr_pre ] = readBruker(directory_scan);
img_pre=img_pre./hdr_pre.slope;
image_zpre=double(img_pre);

[pathstr,init1]=fileparts(directory_scan)
cd(directory);
[pathstr, nome_cartella] = fileparts(directory);
[size_zx, size_zy, size_f, size_zz]= size(img_pre);
x=hdr_pre.freq_list';
num_ppm=hdr_pre.num_ppm;

% If no morphological reference is provided, use the last slice of the pre image.
if strcmp(but_morpho,'No')
    img_morph=image_zpre(:,:,end);
end
[size_x size_y, size_z]=size(img_morph);
image=double(img_morph);
%%
%-----------------------------------------------------------------%
%                  Background Segmentation                        %
%-----------------------------------------------------------------%
% Use a thresholding tool to segment the background from the morphological image.
[level,image_seg]=thresh_tool(mat2gray(image),'gray');
image_morph=image_seg;
image_seg=immultiply(image_seg,image);
image_seg_hires=image_seg;
h_seg=figure, imshow(image_seg, [min(image_seg(:)), max(image_seg(:))]);
if size_x ~= size_y
    axis square
end
title('SEGMENTED MORPHOLOGICAL IMAGE');

%----------------------------------------------------------------%
%                        ROIs selection                          %
%----------------------------------------------------------------%
% Determine if the user has a pre-existing ROIs file or if they need to manually select ROIs.
flag_roi = questdlg('Do you have a ROIs file?','','Yes','No','No');

if strcmp(flag_roi,'Yes')
    % Load the existing ROIs from a file.
    close(h_seg);
    [file_m, path_m]=uigetfile('*.mat','ROIs matlab file');
    cd(path_m);
    load([path_m, file_m], 'image_seg', 'mask_slice_roi', 'num_roi' );
    [size_mx, size_my]=size(image_seg);
    cd(directory);
    image_roi=zeros(size_mx, size_my, 1);
    for i=1:num_roi
        image_roi=image_roi+mask_slice_roi(:,:,i);
    end
    
    % Display the previously selected ROIs.
    h_letta=figure, imshow(image_seg, [min(image_seg(:)), max(image_seg(:))] );
    colormap gray
    freezeColors
    hold on
    imshow(image_roi/3, [min(image_roi(:)), max(image_roi(:))] );
    colormap hot
    alpha 0.5
    title('PREVIOUSLY SELECTED ROI');
    
else
    % Manually select ROIs if no file is provided.
    num_roi=str2num(char(inputdlg('How many ROIs do you want to select?' ,'',1 )));
    close(h_seg);
    image_roi=zeros(size_x, size_y, 1);
    mask_slice_roi=zeros(size_x, size_y, num_roi);
    h_roi=figure, imshow(image_seg,[min(image_seg(:)) max(image_seg(:))]);
    if size_x-size_y>0 | size_x-size_y<0
        axis square
    end
    title('Select ROIs')
    
    for i=1:num_roi
        if i>1
            title(['Select ROIs - ROI ', num2str(i)])
        end
        
        [BW2,x_p,y_p]=roipoly;
        for n=1:(size(x_p,1)-1)
            h_line=line([x_p(n) x_p(n+1)],[y_p(n) y_p(n+1)]);
            set(h_line,'color','g');
            set(h_line,'LineWidth',2);
        end
        cx=mean(x_p);
        cy=mean(y_p);
        text(cx, cy, num2str(i), 'FontSize', 16, 'Color','red')
        image_pro=immultiply(BW2,image_seg);
        image_roi=image_roi+image_pro;
        mask_slice_roi(:,:,i)=BW2;
        clear image_pro BW2 x_p y_p cx cy;
    end
    
    title('MANUALLY SELECTED ROI');
    saveas(h_roi,'manual_roi_selected_slice.tif');
    save('mask_slice_roi.mat', 'image_seg', 'mask_slice_roi', 'num_roi');
end

% Resize the ROI and segmented images to match the pre image dimensions.
image_roi=imresize(image_roi,[size_zx, size_zy],'bilinear');
image_seg=imresize(image_seg,[size_zx, size_zy],'bilinear');
image=imresize(image,[size_zx, size_zy],'bilinear');

image_roi(image_roi>=0.5)=1;
image_roi(image_roi<0.5)=0;

for i=1:num_roi
    mask_roi(:,:,i)=imresize(mask_slice_roi(:,:,i),[size_zx, size_zy],'bilinear');
end

mask_roi(mask_roi>=0.5)=1;
mask_roi(mask_roi<0.5)=0;

%%
%-------------------------------------------------------------------%
%                    Mean spectra calculation                       %
%-------------------------------------------------------------------%
% Calculate the mean Z-spectra for each ROI.
[var1,var2]=max(x);
cont_mean=1;
flag=0;

D=zeros(size_f,size_zx,size_zy);

for cont_f=1:size_f
    for cont_i=1:size_zx
        for cont_j=1:size_zy
            D(cont_f,cont_i,cont_j)=image_zpre(cont_i,cont_j,cont_f);
        end
    end
end

for cont_r=1:num_roi
    for cont_f=1:size_f
        Zpre=immultiply(squeeze(image_zpre(:,:,cont_f)),mask_roi(:,:,cont_r));
        Zmean_pre(cont_r,cont_f)=mean(Zpre(:));
    end
    Bpre=[x;squeeze(Zmean_pre(cont_r,:))];
    Bpre=Bpre';
    Bpre=sortrows(Bpre,1);
    Bpre(:,2)=Bpre(:,2)/max(Bpre(:,2));
    Bpre1(:,cont_r+1)=Bpre(:,2);
    cs_pre = csaps(Bpre(:,1),Bpre(:,2), reg_weight,[] , []);
    [minval_pre,min_absc_pre]=fnmin(cs_pre);
    x_c_pre=Bpre(:,1)-min_absc_pre;
    delta=0.1;
    v=delta:delta:abs(max(x));
    y_abscissa_pos_pre=(fnval(cs_pre,v+min_absc_pre));
    y_abscissa_pos=(fnval(cs_pre,v));
    abscissa_pos=v;
    y_abscissa_neg_pre=(fnval(cs_pre,-v+min_absc_pre));
    y_abscissa_neg=(fnval(cs_pre,-v));
    abscissa_neg=-v;
    
    diff_ST_pre(cont_r,:)=(1.-((y_abscissa_pos_pre)./y_abscissa_neg_pre).^((sign_st)));
    Mz_corr_pre(cont_r,:) =([fliplr(y_abscissa_neg_pre),fnval(cs_pre,min_absc_pre),y_abscissa_pos_pre]);
    xcorr(cont_r,:)=([fliplr(abscissa_neg),0.0,abscissa_pos]);
    MZ(cont_r,:)=([fliplr(y_abscissa_neg),fnval(cs_pre,0),y_abscissa_pos]);
end

% Create a directory for results and plot the Z-spectra and ST% for each ROI.
cd(directory);
mkdir('Results')
cd('Results');
colors = distinguishable_colors(size_f);

h1=figure

for cont_r=1:num_roi
    hold on
    xlabel('Sat. offset, ppm','Fontname','axial','Fontsize',16);
    ylabel('Normalized Intensity Values, a.u.','Fontname','axial','Fontsize',16);
    title(['Z-spectra'])
    hold on, plot(xcorr(cont_r,:),Mz_corr_pre(cont_r,:),'LineWidth',2,'Color',[colors(cont_r,:)])%use these the variables for plotting, have 6 rows for 6 ROIs and 100 for the ppm points
    ylim([0 1.05])
    xlim([ min(x) max(x)])
    Legend{cont_r}=num2str(cont_r);
end
legend(Legend)
legend('Location','SouthEast')

h2=figure
for cont_r=1:num_roi
    hold on
    plot(abscissa_pos, diff_ST_pre(cont_r,:)*100,'LineWidth',2,'Color',[colors(cont_r,:)])
    xlabel('Sat. offset, ppm','Fontname','axial','Fontsize',16);
    ylabel('ST%','Fontname','axial','Fontsize',16);
    title(['ST%'])
end

legend(Legend)
legend('Location','NorthEast')

saveas(h1,[num2str(init1) '_zeta-spectra.fig']);
saveas(h1,[num2str(init1) '_zeta-spectra.jpeg']);
saveas(h2,[num2str(init1) '_ST.fig']);
saveas(h2,[num2str(init1) '_ST.jpeg']);

% Determine the maximum position for ST% calculation.
diff1=max(diff_ST_pre,[],1);
index = find( diff( sign( diff([0; diff1(:); 0]) ) ) < 0 );
max_pos=index(find(index>0));
max_pos1=max_pos(2)*delta+delta;
if flag_ratio
    max_pos2=max_pos(3)*delta+delta;
end

%%
%-----------------------------------------------------------------%
%                       pixelwise analysis                        %
%-----------------------------------------------------------------%
% Perform pixelwise analysis to calculate ST% and other metrics.
st_ppm=str2num(char(inputdlg('At which ppm do you want to calculate ST?' ,'',1, {num2str(max_pos1)} )));
if flag_ratio==1
    st_ppm2=str2num(char(inputdlg('At which ppm do you want to calculate the second ST?' ,'',1, {num2str(max_pos2)} )));
end
size_D=size(D);

id_elab = waitbar(0,'Calculating Z-Spectra...');

image_zero=zeros(size_zx,size_zy);
image_ST=zeros(size_zx,size_zy);

if flag_ratio==1
    image_ST2=zeros(size_zx,size_zy);
    image_ratio=zeros(size_zx,size_zy);
    image_pH=zeros(size_zx,size_zy);
end

image_r2=zeros(size_zx,size_zy);
image_max_map=zeros(size_zx,size_zy);
image_local_max_map=zeros(size_zx,size_zy);

size_xy_cont=0;
for cont_i=1:size_zx
    for cont_j=1:size_zy
        waitbar(size_xy_cont/(size_zx*size_zy));
        size_xy_cont=size_xy_cont+1;
        clear C
        if image_morph(cont_i,cont_j)>0
            for h=1:size_D(1)
                C(h,1)=x(h);
                C(h,2)=D(h,cont_i,cont_j);
            end
            size(C);
            C(:,2)=C(:,2)/max(C(:,2));
            C=sortrows(C,1);
            
            cs = csaps(double(C(:,1)), double(C(:,2)), reg_weight, [],[]);
            
            [minval,min_absc]=fnmin(cs);
            image_zero(cont_i,cont_j)=min_absc;
            x2=C(:,1)-min_absc;
            
            ss_reg=(C(:,2)-fnval(cs,C(:,1))).^2;
            ss_tot=(C(:,2)-mean(C(:,2))).^2;
            SS_reg=sum(ss_reg(:));
            SS_tot=sum(ss_tot(:));
            R2_pixel=1-(SS_reg/SS_tot);
            
            image_r2(cont_i,cont_j)=R2_pixel;
            
            image_ST(cont_i,cont_j)=1-((fnval(cs,st_ppm+min_absc)/fnval(cs,-st_ppm+min_absc)))^(sign_st);
            
            if flag_ratio==1
                image_ST2(cont_i,cont_j)=1-((fnval(cs,st_ppm2+min_absc)/fnval(cs,-st_ppm2+min_absc)))^(sign_st);
            end
        else
            image_zero(cont_i,cont_j)=-300;
            image_ST(cont_i,cont_j)=0;
            
            if flag_ratio==1
                image_ST2(cont_i,cont_j)=0;
            end
            image_r2(cont_i,cont_j)=0;
        end
        clear cs;
    end
end
close(id_elab);

% If ratio calculation is enabled, calculate pH based on the ratio.
flag_pH=0;
if flag_ratio==1
    but_pH= questdlg('Do you want to calculate pH?','','Yes','No','No');
    if strcmp(but_pH,'Yes')
        flag_pH=1;
        [filepar,pathpar] = uigetfile('*.txt','Select the file with the parameter of the pH calibration curve');
        fid_par=fopen([pathpar filepar] ,'r');
        par_ratio=fscanf(fid_par,'%f', 14);
        cut_off_ST=par_ratio(1:2);
        fclose(fid_par);
    end
end
image_ST(image_r2<R2factor)=0;
if flag_ratio==1;
    image_ST2(image_r2<R2factor)=0;

    for cont_i=1:size_zx
        for cont_j=1:size_zy
            if image_morph(cont_i,cont_j)>0
                if (image_ST(cont_i,cont_j) > 0 && image_ST2(cont_i,cont_j) > 0 )
                    image_ratio(cont_i,cont_j)=((1-image_ST(cont_i,cont_j))*image_ST2(cont_i,cont_j))/((1-image_ST2(cont_i,cont_j))*image_ST(cont_i,cont_j));
                else
                    image_ratio(cont_i,cont_j)=-1;
                end
                
                if flag_pH==1
                    if (image_ST(cont_i,cont_j) > cut_off_ST(1) && image_ST2(cont_i,cont_j) > cut_off_ST(2) )
                        image_pH(cont_i,cont_j)=((par_ratio(3)*image_ratio(cont_i,cont_j))+par_ratio(4));
                    else
                        image_pH(cont_i,cont_j)=-1;
                    end
                end
            end
        end
    end
end

%%
%-------------------------------------------------------%
%                  maps visualization                   %
%-------------------------------------------------------%
% Visualise the calculated maps for zero shift, R2, ST%, and optionally ratio and pH.
load('cest_colormap','mycmap')
cd(directory);
cd('Results');

h_zero=figure;
imshow(image_seg, []);
colormap gray
freezeColors
hold on
h=imshow(medfilt2(image_zero), [-5 5]); %can change to 1/-1
colormap hot
colorbar
set(h, 'AlphaData', (image_zero>0).*0.7);
title('"ZERO" SHIFT MAP')
saveas(h_zero,[num2str(init1) '_zero_shift_map' '.jpg']);
savefig(h_zero,[num2str(init1) '_zero_shift_map' '.fig']);

h_r2=figure, imshow(image_seg, []);
colormap gray
freezeColors
hold on
h=imshow(image_r2, [R2factor 1] ) 
set(h_r2,'Colormap',mycmap)
set(h, 'AlphaData', (image_r2>0).*0.7);
colorbar
title(['R2 map on morphological image'])
saveas(h_r2,[num2str(init1) '_R2_map.jpg']);
savefig(h_r2,[num2str(init1) '_R2_map.fig']);

h_st=figure, imshow(image_seg, []);
colormap jet
freezeColors
hold on
h=imshow(immultiply(image_ST*100,image_roi), [0 15]) % can change to 0 50, 0 to 10
set(h_st,'Colormap',jet) % This has been changed from mycmap to jet
set(h, 'AlphaData', (image_ST*100>0).*0.7);
colorbar
title(['ST% superimposed on morphological image at ', num2str(st_ppm), ' ppm' ])
saveas(h_st,[num2str(init1) '_ST_map_' num2str(st_ppm) '_ppm' '.jpg']);
savefig(h_st,[num2str(init1) '_ST_map_' num2str(st_ppm) '_ppm' '.fig']);

if flag_ratio==1
    h_st=figure, imshow(image_seg, []);
    colormap gray
    freezeColors
    hold on
    h=imshow(immultiply(image_ST2*100,image_roi), [0 30])
    set(h_st,'Colormap',mycmap)
    set(h, 'AlphaData', (image_ST2*100>0).*0.7);
    colorbar
    title(['ST superimposed on morphological image at ', num2str(st_ppm2), ' ppm' ])
    saveas(h_st,[num2str(init1) '_ST2_map_' num2str(st_ppm2) '_ppm' '.jpg']);
    savefig(h_st,[num2str(init1) '_ST2_map_' num2str(st_ppm2) '_ppm' '.fig']);
    
    h_ratio_r2=figure, imshow(image_seg, []);
    colormap gray
    freezeColors
    hold on
    h=imshow(immultiply(image_ratio,image_roi), [0 5])
    set(h_ratio_r2,'Colormap',mycmap)
    set(h, 'AlphaData', (image_ratio>0).*0.7);
    colorbar
    title(['ratiometric map at ', num2str(st_ppm), ' and at ', num2str(st_ppm2), ' ppm' ])
    saveas(h_ratio_r2,[num2str(init1) '_ratio_map_' num2str(st_ppm) '_' num2str(st_ppm2) '_ppm' '.jpg']);
    savefig(h_ratio_r2,[num2str(init1) '_ratio_map_' num2str(st_ppm) '_' num2str(st_ppm2) '_ppm' '.fig']);
    
    if flag_pH==1
        load('iopa_pH_map','pHmap')
        
        h_st_pH=figure, imshow(image_seg, []);
        colormap gray
        freezeColors
        hold on
        H=imshow(immultiply(image_pH,image_roi),[5 8])
        set(h_st_pH,'Colormap',pHmap)
        set(h, 'AlphaData', (image_pH>0).*0.7);
        colorbar
        title(['pH map superimposed on morphological image' ])
        saveas(h_st_pH,[num2str(init1) '_pH_map_' num2str(st_ppm) '_' num2str(st_ppm2) '_ppm' '.jpg']);
        savefig(h_st_pH,[num2str(init1) '_pH_map_' num2str(st_ppm) '_' num2str(st_ppm2) '_ppm' '.fig']);
    end
end

%%
%------------------------------------------------------------------------------------%
%                                statistics calculation                              %
%------------------------------------------------------------------------------------%
% Calculate and save statistics for each ROI.
cd(directory);
cd('Results')
fileout=['results.txt']
fid=fopen([fileout],'a+');
if fid<0
    msgbox('Problems with file name: check and try again');
    return
end

fprintf(fid,'\n\n');
fprintf(fid,'----------------------------------------------------------------\n');
fprintf(fid, ['data from directory ' num2str(init1) ]);
fprintf(fid,'\n');
fprintf(fid, ['ST at ' num2str(st_ppm) ' ppm']);
fprintf(fid,'\n');
if flag_ratio==1
    fprintf(fid, ['ST2 at ' num2str(st_ppm2) ' ppm']);
end
fprintf(fid,'\n');
fprintf(fid, ['B1 power: ' num2str(hdr_pre.CESTPulsePower) '[micro-tesla] - length : ' num2str(hdr_pre.MagTransPulseLength) '[msec]']);
fprintf(fid,'\n');
fprintf(fid, ['Number of frequencies: ' num2str(num_ppm)]);
fprintf(fid,'\n');
fprintf(fid, 'frequencies:  ');
for f=1:size(x,2)
    fprintf(fid, [num2str(x(f)) ' ']);
end
fprintf(fid,' ppm');
fprintf(fid,'\n');
fprintf(fid, ['regularization factor= ' num2str(reg_weight)]);
fprintf(fid,'\n');
fprintf(fid, ['R2 limit= ' num2str(R2factor)]);
fprintf(fid,'\n');

for h=1:num_roi
    clear vect;
    cont_roi=1;
    
    image_roi_st1=mask_roi(:,:,h).*image_ST;
    vect1=sort(image_roi_st1(image_roi_st1>0));
    
    if flag_ratio==1
        image_roi_st3=mask_roi(:,:,h).*image_ST2;
        vect3=sort(image_roi_st3(image_roi_st3>0));
        image_roi_st5=mask_roi(:,:,h).*image_ratio;
        vect5=sort(image_roi_st5(image_roi_st5>0));
        
        if flag_pH==1
            image_roi_st7=mask_roi(:,:,h).*image_pH;
            vect7=sort(image_roi_st7(image_roi_st7>0));
        end
    end
    
    image_roi_st13=mask_roi(:,:,h).*image_zero;
    vect13=sort(image_roi_st13(image_roi_st13~=0));
    
    disp(['ROI ' num2str(h) ])
    disp(['MEAN ST ' num2str(st_ppm) ' ppm = ' num2str((mean(vect1)*100))])
    disp(['SD ST ' num2str(st_ppm) ' ppm = ' num2str((std(double(vect1))*100))])
    
    if flag_ratio==1
        disp(['MEAN ST ' num2str(st_ppm2) ' ppm = ' num2str((mean(vect3)*100))])
        disp(['SD ST ' num2str(st_ppm2) ' ppm = ' num2str((std(double(vect3))*100))])
        
        disp(['MEAN ratio = ' num2str((mean(vect5)))])
        disp(['SD ratio = ' num2str((std(double(vect5))))])
        
        if flag_pH==1
            disp(['MEAN pH = ' num2str((mean(vect7)))])
            disp(['SD pH = '  num2str((std(double(vect7))))])
        end
    end
    
    disp(['MEAN zero shift = ' num2str((mean(vect13)))])
    disp(['SD zero shift = ' num2str((std(double(vect13))))])
    
    fprintf(fid,['ROI ' num2str(h) ' pixels ' num2str(sum(sum(mask_roi(:,:,h))))]);
    fprintf(fid,'\n\n');
    fprintf(fid,['MEAN ST (at ' num2str(st_ppm) ' ppm) = ' num2str((mean(vect1)*100))]);
    fprintf(fid,'\n');
    fprintf(fid,['SD ST (at ' num2str(st_ppm) ' ppm) = ' num2str((std(double(vect1))*100))]);
    fprintf(fid,'\n');
    if flag_ratio==1
        fprintf(fid,['MEAN ST (at ' num2str(st_ppm2) '  ppm) = ' num2str((mean(vect3)*100))]);
        fprintf(fid,'\n');
        fprintf(fid,['SD ST (at ' num2str(st_ppm2) ' ppm) = ' num2str((std(double(vect3))*100))]);
        fprintf(fid,'\n');
        
        fprintf(fid,['MEAN ratio  = ' num2str((mean(vect5)))]);
        fprintf(fid,'\n');
        fprintf(fid,['SD ratio = ' num2str((std(double(vect5))))]);
        fprintf(fid,'\n');
        
        if flag_pH==1
            fprintf(fid,['MEAN pH  = ' num2str((mean(vect7)))]);
            fprintf(fid,'\n');
            fprintf(fid,['SD pH = ' num2str((std(double(vect7))))]);
            fprintf(fid,'\n');
        end
    end
    
    fprintf(fid,['MEAN zero shift = ' num2str((mean(vect13)))]);
    fprintf(fid,'\n');
    fprintf(fid,['SD zero shift = ' num2str((std(double(vect13))))]);
    fprintf(fid,'\n\n');
    
    clear vect1; clear vect2; clear vect3; clear vect4;
    clear vect5; clear vect6; clear vect7; clear vect8;
    clear vect9; clear vect10; clear vect11; clear vect12;
    clear vect13;
end
fprintf(fid,'----------------------------------------------------------------\n');
fclose(fid);

% Save the calculated variables for future reference.
save([num2str(init1) '_' num2str(st_ppm) '_ppm_' num2str(reg_weight) '_regF_variables.mat' ])
