function [iout,bin_val]=contour(input,val)
d1=input;
v=val/10;
d1 = double(imread(d1))./255;  
figure;
subplot(2,2,1); imshow(d1); title('d1');   
d = edge(d1,'canny',v);                    
subplot(2,2,2); imshow(d); title('d');      
ds = bwareaopen(d,40);                     
subplot(2,2,3); imshow(ds); title('ds');   
iout = d1;
bin_val = ds;
