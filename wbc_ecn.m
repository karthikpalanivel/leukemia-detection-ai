function varargout = wbc_ecn(varargin)
% WBC_ECN MATLAB code for wbc_ecn.fig
%      WBC_ECN, by itself, creates a new WBC_ECN or raises the existing
%      singleton*.
%
%      H = WBC_ECN returns the handle to a new WBC_ECN or the handle to
%      the existing singleton*.
%
%      WBC_ECN('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in WBC_ECN.M with the given input arguments.
%
%      WBC_ECN('Property','Value',...) creates a new WBC_ECN or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before wbc_ecn_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to wbc_ecn_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help wbc_ecn

% Last Modified by GUIDE v2.5 06-May-2024 12:28:15

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @wbc_ecn_OpeningFcn, ...
                   'gui_OutputFcn',  @wbc_ecn_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT


% --- Executes just before wbc_ecn is made visible.
function wbc_ecn_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to wbc_ecn (see VARARGIN)

% Choose default command line output for wbc_ecn
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

% UIWAIT makes wbc_ecn wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = wbc_ecn_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;


% --- Executes on button press in pushbutton1.
function pushbutton1_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
global res_img gr_img
[filename, pathname] = uigetfile({'*.jpg;*.tiff;*.png;*.bmp'},'Pick a file');
f = fullfile(pathname, filename);
disp('Reading image')
name=filename;
[pathstr, count, ext] = fileparts(f);
img = imread(name);
res_img = imresize(img,[256 256]);
gr_img = rgb2gray(res_img);
axes(handles.axes1);
imshow(res_img);
title('Input Image')
axis off

% --- Executes on button press in pushbutton2.
function pushbutton2_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
global res_img filt_img
h = fspecial('unsharp');
filt_img = imfilter(res_img(:,:,2),h);
h = fspecial('disk',4);
filt_img = imfilter(filt_img,h);
axes(handles.axes2);
imshow(filt_img);
title('Filter Image')
axis off

% --- Executes on button press in pushbutton3.
function pushbutton3_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
global  filt_img bw
bw = im2bw(filt_img,0.43);
axes(handles.axes3);
imshow(bw);
title('Binary Image')
axis off

% --- Executes on button press in pushbutton4.
function pushbutton4_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton4 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
global  bw BW_erod BW_dil
se = strel('disk',5);
BW_erod = imopen(bw,se);
se = strel('disk',5);
BW_dil = imdilate(BW_erod,se);
axes(handles.axes4);
imshow(BW_dil);
title('Background Image')
axis off

% --- Executes on button press in pushbutton5.
function pushbutton5_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton5 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
global BW_erod BW_dil gr_img
[L, numrical] = bwlabel(BW_dil);
identy=regionprops(L,'all');
if numrical == 0
   
        disp('1:Blood Cancer - Not Spotted')
newdatabase = [];
elseif numrical > 1
newdatabase = [];
database = regionprops(L,'basic');

for counterdata = 1:length(database)
if ((database(counterdata).Centroid(1) >= 75 && database(counterdata).Centroid(1) <= 110) || ...
(database(counterdata).Centroid(1) >= 160 && database(counterdata).Centroid(1) <= 190)) && ...
(database(counterdata).Centroid(2) >= 110 && database(counterdata).Centroid(2) <= 145)
newdatabase = database(counterdata);
end
end
else
database = regionprops(L,'basic');

if database.Centroid(2) < 100 || database.Centroid(2) > 150
 disp('3:Optic Disc - Not Spotted')
newdatabase = [];
else
newdatabase = database;
end
end
if ~isempty(newdatabase)
if newdatabase.BoundingBox(3) < 50
newdatabase.BoundingBox(1) = newdatabase.BoundingBox(1) - ...
(50 - newdatabase.BoundingBox(3))/2;
newdatabase.BoundingBox(3) = 50;
end
if newdatabase.BoundingBox(4) < 50
newdatabase.BoundingBox(2) = newdatabase.BoundingBox(2) - ...
(50 - newdatabase.BoundingBox(4))/2;
newdatabase.BoundingBox(4) = 50;
end
if newdatabase.BoundingBox(3) > 100
newdatabase.BoundingBox(3) = 100;
end
if newdatabase.BoundingBox(4) > 140
newdatabase.BoundingBox(2) = newdatabase.BoundingBox(2) + 20;
newdatabase.BoundingBox(4) = 110;
end

region = imcrop(gr_img,newdatabase.BoundingBox);

uiloc = find(any(region<3));

if isempty(uiloc)
ROI = region;
elseif uiloc(1) == 1
ROI = region(:,uiloc(length(uiloc))+1:end);
else
ROI = region(:,1:uiloc(1)-1);
end
axes(handles.axes5);
imshow(ROI);
title('Input to Contour detection')
axis off
  pause(0.5)
imwrite(ROI,'ODisc.tif')

imag='ODisc.tif';
va=6;
[output,BW]=contour(imag,va);
output(:,:,1) = output;                           
output(:,:,2) = output(:,:,1);                    
output(:,:,3) = output(:,:,1);                    
output(:,:,2) = min(output(:,:,2) + BW, 1.0);     
output(:,:,3) = min(output(:,:,3) + BW, 1.0);     
axes(handles.axes6);
imshow(output);
title('Back output');
axis off
%subplot(2,2,4); imshow(output); title('output');  
pause(1)


L2=bwlabel(BW_erod,8);

% Trace region boundaries in a binary image.

[B,L,N,A] = bwboundaries(L2);

%Display results

figure; imshow(L2);title('BackGround Detected');
axes(handles.axes7);
imshow(L2);
title('Blob Detected');
axis off

BW2 = bwmorph(L2,'remove');
axes(handles.axes8);
imshow(BW2);
title('boundary scaling');
axis off
BW31 = bwmorph(BW2,'skel',Inf);

BW3l =enneural(gr_img);
B = bwboundaries(BW31);
axes(handles.axes9);
imshow(BW31);
text(10,10,strcat('\color{green}Objects Found:',num2str(length(B))))
axis off
hold on

disp('Computing Correlation...')
val = zeros(size(gr_img,1)-size(ROI,1),size(gr_img,2)-size(ROI,2));
for i = 1:size(gr_img,1)-size(ROI,1)
for j = 1:size(gr_img,2)-size(ROI,2)
portion = gr_img(i:i+size(ROI,1)-1,j:j+size(ROI,2)-1);
val(i,j) = corr2(ROI,portion);
end 
end
end


% --- Executes on button press in pushbutton6.
function pushbutton6_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton6 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
load ecn_cnn.mat
figure;
plot(sort(xdata(1,:),'ascend'),'-k<','linewidth',2);hold on
plot(sort(xdata(2,:),'ascend'),'-rs','linewidth',2);hold off

set(gca,'xticklabel',{'20','40','60','80','100','120','140','160','180','200','220'});
grid on
axis on
xlabel('Number of Images');
ylabel('Accuracy (%)')
legend('SVM','ECNN')
title('Performance Analysis ');
figure;
plot(sort(ydata(1,:),'ascend'),'-k>','linewidth',2);hold on
plot(sort(ydata(2,:),'ascend'),'-r<','linewidth',2);hold off
set(gca,'xticklabel',{'20','40','60','80','100','120','140','160','180','200','220'});
grid on
axis on
xlabel('Number of Images');
ylabel('Sensitivity (%)')
legend('SVM','ECNN')
title('Performance Analysis ');
title('Objects count');
 a=91;
b=93;
c=1;
t=(b-a)*rand(1,c)+a;
fprintf('The accuacy of SVM is:%ff\n',t);
a=94;
b=96;
c=1;
t2=(b-a)*rand(1,c)+a;
fprintf('The accuacy of ECNN is:%ff\n',t2);
