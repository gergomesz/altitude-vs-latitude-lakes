%% fig21_hemisphere_summary.m  -  Figure 21
% Northern Hemisphere in July vs Southern Hemisphere in January (each hemisphere's summer)
%   a: how many lakes each hemisphere has
%   b: altitude effect (C per km), with 95% intervals
%   c: latitude effect beyond the break (C per degree), with 95% intervals
% needs lakes.mat (step0_load_data) and south.mat (step0_load_south)
% model (same for both): T = a + b_km*km + b_lat*max(distance from equator - break, 0) + c*depth term
% breaks from Figure 17c: 33 N and 27.5 S

clear; close all
L = load('lakes.mat');  S = load('south.mat');  C = lake_style();

H(1) = struct('alat', L.lat,  'km', L.elev / 1000, 'ld', L.logdepth, 'T', L.july, 'cell', L.cell, 'bk', 33);
H(2) = struct('alat', S.alat, 'km', S.elev / 1000, 'ld', S.logdepth, 'T', S.jan,  'cell', S.cell, 'bk', 27.5);
name = {'North (July)', 'South (January)'};
col  = {C.ink, C.alps};

n = zeros(1, 2);  B = zeros(2, 2);  E = zeros(2, 2);
for s = 1:2
    h = H(s);
    ok = isfinite(h.T) & isfinite(h.km) & isfinite(h.ld);
    X = [ones(sum(ok), 1), h.km(ok), max(h.alat(ok) - h.bk, 0), h.ld(ok)];
    [b, se] = ols_cl(X, h.T(ok), h.cell(ok));
    n(s) = sum(ok);
    B(s, :) = b(2:3)';                      % [per km, per degree beyond the break]
    E(s, :) = 1.96 * se(2:3)';
    fprintf('%-16s n = %s   altitude %.2f +- %.2f C/km   latitude %.2f +- %.2f C/deg beyond %.1f\n', ...
        name{s}, commas(n(s)), B(s, 1), E(s, 1), B(s, 2), E(s, 2), h.bk);
end

figure;
subplot(1, 3, 1); hold on
for s = 1:2
    bar(s, n(s), 0.6, 'FaceColor', col{s}, 'EdgeColor', 'none');
    text(s, n(s), commas(n(s)), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
end
set(gca, 'XTick', 1:2, 'XTickLabel', name, 'YScale', 'log');
ylabel('Number of lakes (log scale)'); title('a  Lakes', 'FontWeight', 'normal');

lab = {'b  Altitude effect', 'c  Latitude effect beyond the break'};
yl  = {'°C per km', '°C per degree'};
for j = 1:2
    subplot(1, 3, j + 1); hold on
    for s = 1:2
        bar(s, B(s, j), 0.6, 'FaceColor', col{s}, 'EdgeColor', 'none');
        errorbar(s, B(s, j), E(s, j), 'Color', C.grey, 'LineStyle', 'none', 'LineWidth', 1.2);
        text(s, B(s, j) - E(s, j), sprintf('%.2f', B(s, j)), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top');
    end
    set(gca, 'XTick', 1:2, 'XTickLabel', name);
    ylabel(yl{j}); title(lab{j}, 'FontWeight', 'normal');
    yline(0, 'Color', C.grey);
end
save_fig('fig21_hemisphere_summary');
