%% fig24_era5_air.m  -  Figure 24 (backup slide): is a lake just following the air?
%   a: R squared of lake temperature against ERA5 2 m air temperature of the same month and 1-3 months earlier
%   b: how far each depth class lags the air (months)
% needs year.mat (step0_load_year) and the ERA5 file from ../era5/download_era5.py:
%   era5_t2m_monthly_2013_2021.nc  (put it in this folder or in ../era5)
% LakeTEMP gives one average per calendar month (2013-2021), so each lake's 12 months are compared
% with the ERA5 2013-2021 average for the same months, at the ERA5 cell the lake sits in.
% Only ice-free months are used (LakeTEMP stores frozen months as 0). Preliminary.

clear; close all
Y = load('year.mat');  C = lake_style();

%% 1. ERA5: monthly 2 m temperature, averaged into 12 calendar months
nc = 'era5_t2m_monthly_2013_2021.nc';
if ~isfile(nc), nc = fullfile('..', 'era5', nc); end
if ~isfile(nc), error('download the ERA5 file first: see era5/README.md'); end
info = ncinfo(nc);  vars = {info.Variables.Name};
lonE = double(ncread(nc, 'longitude'));  latE = double(ncread(nc, 'latitude'));
t2m  = double(ncread(nc, 't2m')) - 273.15;            % lon x lat x time, kelvin -> C
t2m  = reshape(t2m, numel(lonE), numel(latE), []);    % drops any extra (expver) dimension
if any(strcmp(vars, 'valid_time')), t = double(ncread(nc, 'valid_time')); tt = datetime(1970, 1, 1) + seconds(t);
else, t = double(ncread(nc, 'time')); tt = datetime(1900, 1, 1) + hours(t); end
clim = zeros(numel(lonE), numel(latE), 12);
for m = 1:12, clim(:, :, m) = mean(t2m(:, :, month(tt) == m), 3, 'omitnan'); end

%% 2. air temperature at each lake (nearest ERA5 cell)
i = interp1(lonE, 1:numel(lonE), mod(Y.lon, 360), 'nearest', 'extrap');
j = interp1(latE, 1:numel(latE), Y.lat, 'nearest', 'extrap');
air = zeros(numel(Y.lat), 12);
for m = 1:12, cm = clim(:, :, m); air(:, m) = cm(sub2ind(size(cm), i, j)); end

%% 3. which month's air matches the lake?
lag  = @(k) air(:, mod((1:12) - 1 - k, 12) + 1);      % air k months earlier (n x 12)
A    = cat(3, lag(0), lag(1), lag(2), lag(3));        % n x 12 x 4
Af   = reshape(A, [], 4);                             % one row per lake-month, column k = k-1 months earlier
open = Y.T > 0 & all(isfinite(A), 3);                 % ice-free months only
y    = Y.T(open);
Av   = Af(open(:), :);
R2   = zeros(1, 4);
for k = 1:4
    X = [ones(size(y)), Av(:, k)];
    e = y - X * (X \ y);
    R2(k) = 1 - sum(e.^2) / sum((y - mean(y)).^2);
    fprintf('air %d month(s) earlier: R2 = %.2f, typical error %.1f C\n', k - 1, R2(k), sqrt(mean(e.^2)));
end
w = [ones(size(y)), Av] \ y;
fprintf('all four months together, weights: same %.2f, -1 %.2f, -2 %.2f, -3 %.2f\n', w(2:5));

% does latitude or altitude add anything once air is known?
row = repmat((1:numel(Y.lat))', 1, 12);  row = row(open);
Xa  = [ones(size(y)), Av(:, 1:2)];
add = {'air only', zeros(numel(y), 0), 'air + latitude', abs(Y.lat(row)), ...
       'air + altitude', Y.elev(row) / 1000, 'air + both', [abs(Y.lat(row)), Y.elev(row) / 1000]};
for q = 1:2:numel(add)
    X = [Xa, add{q + 1}];  e = y - X * (X \ y);
    fprintf('%-16s R2 = %.4f   typical error %.2f C\n', add{q}, 1 - sum(e.^2) / sum((y - mean(y)).^2), sqrt(mean(e.^2)));
end

%% 4. lag by depth: share of the weight on the previous month (0 = same month, 1 = a whole month behind)
cls = {'< 10 m', [0 10]; '30–100 m', [30 100]; '> 100 m', [100 Inf]};
L = zeros(1, size(cls, 1));
for c = 1:size(cls, 1)
    k = Y.depth >= cls{c, 2}(1) & Y.depth < cls{c, 2}(2);
    o = open & k;                                     % k (n x 1) expands across the 12 months
    b = [ones(sum(o(:)), 1), Af(o(:), 1:2)] \ Y.T(o);
    L(c) = b(3) / (b(2) + b(3));
    fprintf('depth %-9s lag %.2f months (%s lakes)\n', cls{c, 1}, L(c), commas(sum(k)));
end

%% 5. figure
figure;
subplot(1, 2, 1); hold on
barh(4:-1:1, R2, 0.6, 'FaceColor', C.ink, 'EdgeColor', 'none');
barh(4, R2(1), 0.6, 'FaceColor', C.alps, 'EdgeColor', 'none');
for k = 1:4, text(R2(k) + 0.02, 5 - k, sprintf('%.2f', R2(k))); end
set(gca, 'YTick', 1:4, 'YTickLabel', {'3 months earlier', '2 months earlier', '1 month earlier', 'Same month'});
xlim([0 1]); xlabel('R² · lake temperature vs air temperature');
title('a  Which month''s air matches the lake?', 'FontWeight', 'normal');

subplot(1, 2, 2); hold on
bar(1:numel(L), L, 0.6, 'FaceColor', C.ink, 'EdgeColor', 'none');
for c = 1:numel(L), text(c, L(c), sprintf('%.2f', L(c)), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom'); end
set(gca, 'XTick', 1:numel(L), 'XTickLabel', cls(:, 1));
xlabel('Lake depth'); ylabel('Lag (months)');
title('b  Deeper lakes lag the air longer', 'FontWeight', 'normal');
save_fig('fig24_era5_air');
