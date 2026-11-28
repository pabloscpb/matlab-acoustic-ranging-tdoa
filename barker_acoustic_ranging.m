clear all;
close all;

[xx,xb] = cbarker(44100, 6, 4);

Fs = 44100;
Fc = 44100/4;
r=audiorecorder(Fs,16,1);
record(r);
sound(xx,Fs);
stop(r);

y=getaudiodata(r);

y = audioread('larga.wav'); 
tini=0.5; tfin=1; yy=y(tini*Fs:tfin*Fs);
figure
plot(y);
figure
plot(yy);


yb=yy.*exp(1j*2*pi*(Fc/Fs)*[0:length(yy)-1]');
%figure
%plot(yb);

xc=conv(yb,flipud(xb));
xc=abs(xc);
figure (56)
plot(xc);

c=340; 
dmin=0.75;
nmin=round(dmin/c*Fs*2);

[pks, locs] = findpeaks(xc);

if isempty(pks)
    warning('No se encontraron picos en la correlación.');
    dist = NaN;
    return;
end

% Ordenar los picos de mayor a menor amplitud
[~, idx] = sort(pks, 'descend');
pks = pks(idx);
locs = locs(idx);

% Pico principal
mainLoc = locs(1);

% Buscar el siguiente pico que esté al menos nmin muestras más lejos
validIdx = find(abs(locs - mainLoc) > nmin, 1, 'first');

if isempty(validIdx)
    warning('No se encontró un segundo pico suficientemente alejado.');
    dist = NaN;
else
    secondLoc = locs(validIdx);
    sampleDiff = abs(secondLoc - mainLoc);
    dist = (sampleDiff / Fs) * c / 2;  % distancia en metros
end

fprintf('Distancia medida: %.2f metros\n', dist);