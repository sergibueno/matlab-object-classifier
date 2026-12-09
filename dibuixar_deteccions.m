function dibuixar_deteccions(imatge, objectes, titol)
%DIBUIXAR_DETECCIONS Dibuixa bounding boxes, centroides i etiquetes
%   sobre la figura actual.
%
%   dibuixar_deteccions(imatge, objectes, titol)

    imshow(imatge);
    title(titol);
    hold on;

    for k = 1:numel(objectes)
        o  = objectes(k);
        bb = o.bbox;

        plot(o.centroide(1), o.centroide(2), 'r.', 'MarkerSize', 20);
        rectangle('Position', bb, 'EdgeColor', o.color, ...
                  'LineWidth', 2, 'LineStyle', '--');
        text(bb(1) + bb(3)/2, bb(2), o.classe, ...
             'Color', o.color, 'FontSize', 12, 'FontWeight', 'bold', ...
             'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
    end

    hold off;
end
