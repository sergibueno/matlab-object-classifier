%% Demo: classificació d'objectes en una sola imatge
% Mostra els passos del preprocessat i les deteccions sobre la imatge
% binaritzada i sobre l'original.

clear; close all; clc;

nom_imatge = fullfile('imatges', 'IMATGE 22.jpg');   % canvia-la per provar-ne una altra

IM = imread(nom_imatge);
[objectes, passos] = classificar_objectes(IM);

% Passos del preprocessat
figure('Name', 'Preprocessat');
subplot(2,3,1), imshow(passos.BW),       title('1. Binaritzada');
subplot(2,3,2), imshow(passos.BW_plena), title('2. Fill');
subplot(2,3,3), imshow(passos.BW_open),  title('3. Open');
subplot(2,3,5), imshow(passos.BW_close), title('4. Close');

% Deteccions
figure('Name', 'Binaritzada');
dibuixar_deteccions(passos.BW_close, objectes, 'Detecció sobre imatge binaritzada');

figure('Name', 'Original');
dibuixar_deteccions(passos.IM, objectes, 'Detecció sobre imatge original');

% Resum per consola
fprintf('%s: %d monedes, %d bolis, %d ulleres\n', nom_imatge, ...
    sum(strcmp({objectes.classe}, 'Moneda')), ...
    sum(strcmp({objectes.classe}, 'Boli')), ...
    sum(strcmp({objectes.classe}, 'Ulleres')));
