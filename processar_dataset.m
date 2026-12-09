%% Processa totes les imatges de la carpeta 'imatges'
% Per a cada imatge: classifica els objectes, desa la imatge anotada a
% 'resultats/' i afegeix una fila amb el recompte per classe a
% 'resultats/recompte.csv'.

clear; close all; clc;

carpeta_in  = 'imatges';
carpeta_out = 'resultats';
if ~exist(carpeta_out, 'dir'), mkdir(carpeta_out); end

fitxers = dir(fullfile(carpeta_in, '*.jpg'));
n = numel(fitxers);

Imatge  = strings(n, 1);
Monedes = zeros(n, 1);
Bolis   = zeros(n, 1);
Ulleres = zeros(n, 1);

for i = 1:n
    nom = fitxers(i).name;
    IM  = imread(fullfile(carpeta_in, nom));

    [objectes, passos] = classificar_objectes(IM);

    classes    = {objectes.classe};
    Imatge(i)  = nom;
    Monedes(i) = sum(strcmp(classes, 'Moneda'));
    Bolis(i)   = sum(strcmp(classes, 'Boli'));
    Ulleres(i) = sum(strcmp(classes, 'Ulleres'));

    f = figure('Visible', 'off');
    dibuixar_deteccions(passos.IM, objectes, nom);
    [~, base] = fileparts(nom);
    exportgraphics(f, fullfile(carpeta_out, [base '_resultat.png']));
    close(f);

    fprintf('%-16s  monedes: %d  bolis: %d  ulleres: %d\n', ...
            nom, Monedes(i), Bolis(i), Ulleres(i));
end

T = table(Imatge, Monedes, Bolis, Ulleres);
writetable(T, fullfile(carpeta_out, 'recompte.csv'));
fprintf('\nFet: %d imatges processades. Resultats a ''%s''.\n', n, carpeta_out);
