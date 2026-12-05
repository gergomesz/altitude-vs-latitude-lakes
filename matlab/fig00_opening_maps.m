%% fig00_opening_maps.m  -  the two maps on presentation slides 1 and 2
%   a: Washington, DC to Toronto (north of 33 N: lakes get colder going north)
%   b: Hong Kong to Shanghai (south of 33 N: lakes stay the same temperature)
% needs only coast.csv (Natural Earth coastline, already in this folder)

clear; close all
C = lake_style();

maps = struct( ...
    'ext',   {[-86 -68 30 47], [106 126 14 38]}, ...
    'names', {{'Washington, DC', 'Toronto'}, {'Hong Kong', 'Shanghai'}}, ...
    'lon',   {[-77.04 -79.38], [114.17 121.47]}, ...
    'lat',   {[38.91 43.65], [22.32 31.23]}, ...
    'title', {'a  Washington, DC to Toronto: about 480 km north', ...
              'b  Hong Kong to Shanghai: about 1,000 km north'});

figure;
for i = 1:2
    subplot(1, 2, i); hold on
    M = maps(i);
    draw_land(M.ext, C.wash);
    % the 33 N line where latitude starts to matter for July lake temperature
    plot(M.ext(1:2), [33 33], '--', 'Color', C.alps, 'LineWidth', 1.4);
    text(M.ext(1) + 0.4, 33.6, '33°N', 'Color', C.alps, 'FontWeight', 'bold');
    % the trip
    plot(M.lon, M.lat, '-', 'Color', C.ink, 'LineWidth', 1.6);
    plot(M.lon, M.lat, 'o', 'MarkerFaceColor', C.ink, 'MarkerEdgeColor', 'w', 'MarkerSize', 8);
    for j = 1:2
        text(M.lon(j) + 0.5, M.lat(j), M.names{j}, 'FontSize', 10, 'FontWeight', 'bold');
    end
    xlabel('Longitude (°)'); ylabel('Latitude (°N)');
    title(M.title, 'FontWeight', 'normal');
    daspect([1 cosd(mean(M.ext(3:4))) 1]);
end
sgtitle('Map data: Natural Earth', 'FontSize', 9, 'Color', C.grey);
save_fig('fig00_opening_maps');
