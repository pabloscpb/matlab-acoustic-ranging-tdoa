%% Código de barker de longitud 13
function [xx, xb] = cbarker(Fs,Nss,Nsc)
c=[1 1 1 1 1 -1 -1 1 1 -1 1 -1 1];
%Fs=44100;
%Nss= 12;
%Nsc=4;
Fc=Fs/Nsc;
xb=zeros(length(c)*Nss,1);
xb(1:Nss:end)=c;
figure(1)
plot(xb);
g=ones(Nss,1);
xb=conv(xb,g);
figure(2)
plot(xb)
% Trazado de la señal en banda-base
figure(3)
[xc,lags]=xcorr(xb);
plot(lags,xc);
grid on
% Modulación
for k=1:1
  xb=[xb ; xb];
end
x=real(xb.*exp(1j*2*pi*(Fc/Fs)*[0:length(xb)-1]'));

tini=0.5;
tfin=1;
xx=[zeros(tini*Fs,1); x ; zeros(tfin*Fs,1)];

figure(4)
Nfft=256;
%pwelch(x,hamming(Nfft),0.5,Nfft,Fs,'db','onesided');
%pwelch(x,hamming(Nfft),0.5,Nfft,Fs,'oneside');
grid on
end