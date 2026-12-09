function [objectes, passos] = classificar_objectes(IM)
%CLASSIFICAR_OBJECTES Detecta i classifica monedes, bolis i ulleres d'una imatge.
%
%   [objectes, passos] = classificar_objectes(IM)
%
%   IM       Imatge RGB (tal com la retorna imread).
%   objectes Struct array amb un element per objecte detectat:
%              .classe    'Moneda' | 'Boli' | 'Ulleres'
%              .color     color de la caixa ('y', 'b', 'g')
%              .bbox      [x y amplada alçada]
%              .centroide [x y]
%              .circularitat, .excentricitat
%   passos   Struct amb les imatges intermèdies del preprocessat
%            (.IM, .BW, .BW_plena, .BW_open, .BW_close).
%
%   Autors: Sergi Bueno Pont i Jan de Tuero Caballero (UdG)

    % --- Fase 1: preprocessat -------------------------------------------
    % Totes les imatges a 800x600 perquè els llindars d'àrea siguin comparables
    IM = imresize(IM, [800, 600]);

    % Escala de grisos i binarització (llindar 0.45, ajustat amb el dataset
    % d'entrenament: fons fosc i objectes clars)
    BG = rgb2gray(IM);
    BW = imbinarize(BG, 0.45);

    % Element estructural: disc de radi 3
    se = strel('disk', 3);

    % Omplir forats (sobretot els "vidres" de les ulleres)
    BW_plena = imfill(BW, 'holes');

    % Eliminar el soroll del fons: objectes de menys de 150 píxels
    BW_open = bwareaopen(BW_plena, 150);

    % Tancament (dilate + erode) per tapar petits talls dins dels objectes
    BW_close = imclose(BW_open, se);

    passos = struct('IM', IM, 'BW', BW, 'BW_plena', BW_plena, ...
                    'BW_open', BW_open, 'BW_close', BW_close);

    % --- Fases 2 i 3: etiquetatge i mètriques ---------------------------
    S = regionprops(BW_close, 'Area', 'Eccentricity', 'Circularity', ...
                    'BoundingBox', 'Centroid');

    % --- Fase 4: classificació amb arbre de decisió ---------------------
    objectes = struct('classe', {}, 'color', {}, 'bbox', {}, ...
                      'centroide', {}, 'circularitat', {}, 'excentricitat', {});

    for k = 1:numel(S)
        % Última mesura anti-soroll
        if S(k).Area <= 200
            continue
        end

        circularitat  = S(k).Circularity;   % invariant a rotació i escala
        excentricitat = S(k).Eccentricity;  % invariant a rotació i escala

        if circularitat > 0.75
            % Pràcticament rodó. En teoria el llindar seria més proper a 1,
            % però l'imresize a 800x600 aixafa una mica les monedes.
            classe = 'Moneda';  color = 'y';
        elseif excentricitat > 0.98
            % Objecte molt allargat
            classe = 'Boli';    color = 'b';
        else
            % Ni rodó ni molt allargat
            classe = 'Ulleres'; color = 'g';
        end

        objectes(end+1) = struct('classe', classe, 'color', color, ...
            'bbox', S(k).BoundingBox, 'centroide', S(k).Centroid, ...
            'circularitat', circularitat, 'excentricitat', excentricitat); %#ok<AGROW>
    end
end
