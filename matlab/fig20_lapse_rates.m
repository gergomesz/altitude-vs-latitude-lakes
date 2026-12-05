%% fig20_lapse_rates.m  -  Figure 20
% How fast lakes cool with altitude (degrees C per km) in each 5 degree zone,
% compared with the air's lapse rates: dry adiabatic, standard atmosphere, moist adiabatic.
% needs only zone_continent_equations.csv (from the downloads folder), not lakes.mat
%
% Lake rate     = -per_km from the zone x region equations ("own fit" rows)
% Dry adiabat   = g / cp = 9.8 C per km
% Standard air  = 6.5 C per km
% Moist adiabat = saturated-air lapse rate (standard formula), with saturation vapour
%                 pressure from Bolton (1980). Air temperature is taken as the sea-level
%                 July lake temperature minus 4 C, because Livingstone et al. (1999) found
%                 Swiss lakes 3-5 C warmer than the air at their altitude. The line is at
%                 850 hPa (about 1.5 km); the shading spans 1000 to 700 hPa.
% Layden et al. (2015): 66 large lakes, 25S-35N, -3.76 C per km

clear; close all
C = lake_style();

%% 1. read the zone x region equations
f = 'zone_continent_equations.csv';
if ~exist(f, 'file'), f = fullfile('..', 'downloads', 'zone_continent_equations.csv'); end
fid = fopen(f, 'r');
fgetl(fid);                                                   % skip header
c = textscan(fid, '%s %s %f %s %f %s %f %f %f %f %f %f %f %f', 'Delimiter', ',');
fclose(fid);
zone_start = c{3};  region = c{4};  lakes = c{5};  source = c{6};  per_km = c{9};
k = strcmp(source, 'own fit');                                % fitted in this study
mid  = zone_start(k) + 2.5;                                   % middle of each 5 degree zone
rate = -per_km(k);                                            % cooling per km, positive
n    = lakes(k);
eu   = strcmp(region(k), 'Europe');

%% 2. the air's lapse rates
g = 9.81; Lv = 2.501e6; Rd = 287.05; cp = 1004.6; ep = 0.622;
es    = @(Tc) 6.112 * exp(17.67 * Tc ./ (Tc + 243.5));        % hPa, Bolton 1980
moist = @(Tc, p) 1000 * g * (1 + Lv * (ep * es(Tc) ./ (p - es(Tc))) ./ (Rd * (Tc + 273.15))) ./ ...
        (cp + Lv^2 * (ep * es(Tc) ./ (p - es(Tc))) * ep ./ (Rd * (Tc + 273.15).^2));   % C per km
dry = 1000 * g / cp;
Tsl  = @(lat) 30.5 - 0.45 * max(lat - 33, 0);                % sea-level July lake temperature (Figure 6)
lat  = (0:0.5:70)';
Tair = Tsl(lat) - 4;
m1000 = moist(Tair, 1000);  m850 = moist(Tair, 850);  m700 = moist(Tair, 700);

%% 3. lake-weighted mean per 5 degree zone
[zones, ~, j] = unique(mid);
wmean = accumarray(j, rate .* n) ./ accumarray(j, n);

%% 4. figure
figure; hold on
plot([0 70], -[dry dry], ':', 'Color', C.grey, 'LineWidth', 1.4);
plot([0 70], [-6.5 -6.5], '--', 'Color', C.grey, 'LineWidth', 1.4);
fill([lat; flipud(lat)], -[m1000; flipud(m700)], C.alps, 'FaceAlpha', 0.18, 'EdgeColor', 'none');
plot(lat, -m850, '-', 'Color', C.alps, 'LineWidth', 2.2);
plot([0 35], [-3.76 -3.76], '-', 'Color', [C.ink 0.35], 'LineWidth', 5);
text(1, -4.35, 'Layden et al. 2015: -3.76 °C/km (66 large lakes, 25°S-35°N)', 'FontSize', 9, 'Color', C.ink);
sz = 18 + sqrt(n) * 0.9;
h1 = scatter(mid(~eu), -rate(~eu), sz(~eu), 'MarkerFaceColor', 'w', 'MarkerEdgeColor', C.ink, 'LineWidth', 1.2);
h2 = scatter(mid(eu),  -rate(eu),  sz(eu),  'MarkerFaceColor', C.ink, 'MarkerEdgeColor', C.ink, 'LineWidth', 1.2);
h3 = plot(zones, -wmean, '-', 'Color', C.ink, 'LineWidth', 1.6);
text(70.8, -dry, {'dry adiabatic', '-9.8 °C/km'}, 'FontSize', 9, 'Color', C.grey);
text(70.8, -6.5, {'standard air', '-6.5 °C/km'}, 'FontSize', 9, 'Color', C.grey);
text(70.8, -m850(end), {'moist adiabatic', '(saturated air,', 'summer temp.)'}, 'FontSize', 9, 'Color', C.alps);
xlim([0 70]); ylim([-11.8 0.2]);
xlabel('Latitude, middle of 5° zone (°N)');
ylabel('°C per km of altitude');
legend([h1 h2 h3], {'zone x region, this study', '... of which Europe', 'lake-weighted mean per 5° zone'}, ...
       'Location', 'southwest', 'Box', 'off');
set(gca, 'Position', [0.08 0.13 0.74 0.82]);
grid on; set(gca, 'XGrid', 'off', 'GridColor', [0.85 0.85 0.83]);
save_fig('fig20_lapse_rates');

%% 5. numbers
fprintf('dry adiabatic: %.2f C per km\n', dry);
for side = 1:2
    if side == 1, s = mid < 33; lab = 'south of 33N'; else, s = mid > 33; lab = 'north of 33N'; end
    m = moist(Tsl(mid(s)) - 4, 850);
    fprintf('%s: lakes cool %.2f C per km (lake-weighted); moist adiabat at 850 hPa %.2f-%.2f\n', ...
            lab, sum(rate(s) .* n(s)) / sum(n(s)), min(m), max(m));
end
