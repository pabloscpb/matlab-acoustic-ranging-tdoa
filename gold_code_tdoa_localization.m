clear; close all; clc;

%% === Parámetros conocidos ===
Fs = 44100;      % Frecuencia de muestreo [Hz]
c  = 340;        % Velocidad del sonido [m/s]
D  = 1.10;       % Separación entre transmisores [m]
d  = 0.06;       % Separación entre micrófonos [m]
Nss = 8;         % Muestras por chip (6 u 8)
Fc  = 7500;      % Frecuencia portadora [Hz] (ajusta si corresponde)
rcos_r = 1;      % parámetro raíz coseno

%% === Generación de los códigos Gold (interpolados) ===
CGM = genera_codigos_GPS(Nss);
c1 = CGM(2,:);    
c2 = CGM(10,:);   
g = rcosdesign(rcos_r, 16, Nss, 'sqrt');

c1f = filter(g, 1, c1);
c2f = filter(g, 1, c2);

z1 = xcorr(c1,c1);
z2 = xcorr(c2,c2);
z3 = xcorr(c1,c2); 

%% === Correlaciones en el mismo gráfico (3 subplots) ===
figure;

% Primer subplot
subplot(3,1,1); % 3 filas, 1 columna, primer gráfico
plot((z1), 'LineWidth', 1.2);
title('|Correlación| c11 (M1-C1)');
xlabel('Muestras');
ylabel('|Correlación|');
grid on;

% Segundo subplot
subplot(3,1,2); % 3 filas, 1 columna, segundo gráfico
plot((z2), 'LineWidth', 1.2);
title('|Correlación| c22 (M1-C2)');
xlabel('Muestras');
ylabel('|Correlación|');
grid on;

% Tercer subplot
subplot(3,1,3); % 3 filas, 1 columna, tercer gráfico
plot((z3), 'LineWidth', 1.2);
title('|Correlación| c12 (M2-C1)');
xlabel('Muestras');
ylabel('|Correlación|');
grid on;

% Título general
sgtitle('Comparación de las correlaciones |x_{ji}|');


%% Signals

[x1, Fs1] = audioread('rec2_rcos_2_10_Fs44100_Fc7500_Nss8.wav');   % Funciona
%[x1, Fs1] = audioread('grabacion1.wav');   % Nuestro audio
if Fs1 ~= Fs, Fs = Fs1; warning('Fs ajustado al del archivo'); end

r1 = x1( : , 1); r1 = r1 - mean(r1);
r2 = x1( : , 2); r2 = r2 - mean(r2);

xb1 = r1.* exp(-1j * 2 * pi * Fc/Fs * [0 : length(r1) - 1]');
xb2 = r2.* exp(-1j * 2 * pi * Fc/Fs * [0 : length(r2) - 1]');

xb1f = filter(g, 1, xb1);
xb2f = filter(g, 1, xb2);

xc11 = xcorr(xb1f, c1f);
xc12 = xcorr(xb2f, c1f);
xc21 = xcorr(xb1f, c2f);
xc22 = xcorr(xb2f, c2f);

xe11 = abs(xc11);
xe12 = abs(xc12);
xe21 = abs(xc21);
xe22 = abs(xc22);

[xemax22, k22] = max(xe22);
k22 = k22 + interpolacion_parabolica(xe22(k22-1 : k22+1));

rango = [k22-50,k22+50];
% Verifica límites válidos
rango(1) = max(rango(1), 1);
rango(2) = min(rango(2), length(xe21));

% Buscas máximos solo en esa ventana
[xemax12, k12] = max(xe12(rango(1):rango(2)));
[xemax21, k21] = max(xe21(rango(1):rango(2)));
[xemax11, k11] = max(xe11(rango(1):rango(2)));

% Corriges índices relativos al vector completo
k12 = k12 + rango(1) - 1;
k21 = k21 + rango(1) - 1;
k11 = k11 + rango(1) - 1;

k12 = k12 + interpolacion_parabolica(xe12(k12-1 : k12+1));
k21 = k21 + interpolacion_parabolica(xe21(k21-1 : k21+1));
k11 = k11 + interpolacion_parabolica(xe11(k11-1 : k11+1));


%% === Correlaciones en el mismo gráfico ===
% figure;
% hold on;
% 
% plot(abs(xe11), 'LineWidth', 1.2);
% plot(abs(xe12), 'LineWidth', 1.2);
% plot(abs(xe21), 'LineWidth', 1.2);
% plot(abs(xe22), 'LineWidth', 1.2);
% 
% % Marcar los picos
% xline(k11, '--', 'Color', [0 0.5 1], 'LineWidth', 1);
% xline(k12, '--', 'Color', [0 1 0.5], 'LineWidth', 1);
% xline(k21, '--', 'Color', [1 0.5 0], 'LineWidth', 1);
% xline(k22, '--', 'Color', [1 0 0.5], 'LineWidth', 1);
% 
% legend({'xe11 (M1-C1)', 'xe12 (M1-C2)', 'xe21 (M2-C1)', 'xe22 (M2-C2)'}, ...
%        'Location', 'best');
% xlabel('Muestras');
% ylabel('|Correlación|');
% title('Comparación de las correlaciones |x_{ji}|');
% grid on;
% hold off;

%% === Correlaciones en el mismo gráfico (zoom automático en k11) ===
figure;
hold on;

% Rango centrado en k11 (asegurando límites válidos)
delta_zoom = 200;  % puedes ajustar este valor según quieras ampliar o reducir
rango = [max(1, round(k22 - delta_zoom)), min(length(xe22), round(k22 + delta_zoom))];

% Graficar solo el rango de interés
plot(rango(1):rango(2), abs(xe11(rango(1):rango(2))), 'LineWidth', 1.2);
plot(rango(1):rango(2), abs(xe12(rango(1):rango(2))), 'LineWidth', 1.2);
plot(rango(1):rango(2), abs(xe21(rango(1):rango(2))), 'LineWidth', 1.2);
plot(rango(1):rango(2), abs(xe22(rango(1):rango(2))), 'LineWidth', 1.2);

% Marcar los picos si están dentro del rango visible
if k11 >= rango(1) && k11 <= rango(2)
    xline(k11, '--', 'Color', [0 0.5 1], 'LineWidth', 1.2);
end
if k12 >= rango(1) && k12 <= rango(2)
    xline(k12, '--', 'Color', [0 1 0.5], 'LineWidth', 1.2);
end
if k21 >= rango(1) && k21 <= rango(2)
    xline(k21, '--', 'Color', [1 0.5 0], 'LineWidth', 1.2);
end
if k22 >= rango(1) && k22 <= rango(2)
    xline(k22, '--', 'Color', [1 0 0.5], 'LineWidth', 1.2);
end

legend({'xe11 (M1-C1)', 'xe12 (M1-C2)', 'xe21 (M2-C1)', 'xe22 (M2-C2)'}, ...
       'Location', 'best');
xlabel('Muestras');
ylabel('|Correlación|');
title(sprintf('Zoom de correlaciones |x_{ji}| en torno a k11 = %.0f', k11));
grid on;

% Ajustar límites del eje X
xlim(rango);

% Calcular el máximo global dentro del rango (evita errores)
max_y = max([
    max(abs(xe11(rango(1):rango(2))), [], 'all'), ...
    max(abs(xe12(rango(1):rango(2))), [], 'all'), ...
    max(abs(xe21(rango(1):rango(2))), [], 'all'), ...
    max(abs(xe22(rango(1):rango(2))), [], 'all')
], [], 'omitnan');

if isempty(max_y) || isnan(max_y)
    max_y = 1; % valor por defecto si hay problema
end

ylim([0, 1.1 * max_y]);
hold off;

%% Calcula distancias
t11 = k11 / Fs; 
t12 = k12 / Fs;
t21 = k21 / Fs; 
t22 = k22 / Fs;

delta_t1 = abs(t11-t12);  % Para T1
delta_t2 = abs(t21-t22);  % Para T2

fprintf('Delta_t1 (s) = %.6e, Delta_t2 (s) = %.6e\n', delta_t1, delta_t2);

theta1 = asin(min(max(c * delta_t1 / d, -1), 1));
theta2 = asin(min(max(c * delta_t2 / d, -1), 1));

tan1 = tan(theta1);
tan2 = tan(theta2);
L = (D + d) / (tan1 + tan2);
h1 = L * tan1;
h2 = L * tan2;

R1x = h1;
R2x = h2;
R1y = L;
R2y = L;

fprintf('Posición estimada:\n');
fprintf('R1 = (%.3f, %.3f) m\n', R1x, R1y);
fprintf('R2 = (%.3f, %.3f) m\n', R2x, R2y);


%% === Gráfico de geometría TDOA ===
figure; hold on; grid on; axis equal;

% Transmisores (en línea superior)
T1x = -D/2; T1y = 0;
T2x =  D/2; T2y = 0;

% Receptores (calculados)
R1 = [R1x, R1y];
R2 = [R2x, R2y];

T1 = [T1x, T1y]
T2 = [T2x, T2y]

% Dibujar transmisores y receptores
plot(T1x, T1y, 'bo', 'MarkerFaceColor', 'b', 'DisplayName','T1');
plot(T2x, T2y, 'bo', 'MarkerFaceColor', 'b', 'DisplayName','T2');
plot(R1x, R1y, 'ro', 'MarkerFaceColor', 'r', 'DisplayName','R1 estimado');
plot(R2x, R2y, 'ro', 'MarkerFaceColor', 'r', 'DisplayName','R2 estimado');

% Líneas de trayectoria
plot([T1x R1x], [T1y R1y], 'r--', 'DisplayName','Trayectoria T1→R1');
plot([T1x R2x], [T1y R2y], 'r--');
plot([T2x R1x], [T2y R1y], 'g--', 'DisplayName','Trayectoria T2→R1');
plot([T2x R2x], [T2y R2y], 'g--');

% Dibujar base y referencias
plot([T1x T2x], [T1y T2y], 'k-', 'LineWidth', 1.2, 'DisplayName','Línea de transmisores');
plot([R1x R2x], [R1y R2y], 'k-', 'LineWidth', 1.2, 'DisplayName','Línea de receptores');

% Añadir anotaciones
text(T1x, T1y-0.05*D, 'T1', 'HorizontalAlignment','center');
text(T2x, T2y-0.05*D, 'T2', 'HorizontalAlignment','center');
text(R1x, R1y+0.05*D, 'R1', 'HorizontalAlignment','center');
text(R2x, R2y+0.05*D, 'R2', 'HorizontalAlignment','center');

% Mostrar ángulos aproximados
quiver(R1x, R1y, cos(theta1), sin(theta1), 0.3, 'r', 'LineWidth',1, 'DisplayName','θ₁');
quiver(R2x, R2y, cos(pi - theta2), sin(theta2), 0.3, 'g', 'LineWidth',1, 'DisplayName','θ₂');

% Ajustes visuales
xlabel('x [m]');
ylabel('y [m]');
title('Geometría estimada del sistema TDOA');
legend('Location','bestoutside');



