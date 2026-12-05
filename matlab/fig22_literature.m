%% fig22_literature.m  -  Figure 22
% this study (orange) against the published values (black; grey = air), one small panel per comparison
% this study's numbers come from: fig09 (Swiss lakes), fig20 / zone equations (0-35 N),
% Model 1 in step1_heldout_models (cooling per degree past 33 N) and fig03 (climb per degree)
% published values are typed in from the papers (see the references in the README)
% bar = value, line = 95% range where the study gives one

clear; close all
C = lake_style();

P = struct( ...
  'title', {'Swiss lakes below 2,000 m', 'Lakes 0–35°N', 'Cooling per degree past 33°N', 'Climb equal to 1° of latitude'}, ...
  'unit',  {'°C per km', '°C per km', '°C per degree', 'm'}, ...
  'labels',{{'This study', 'Livingstone 2005'}, {'This study', 'Layden 2015 (lakes)', 'Layden 2015 (air)'}, ...
            {'This study', 'Bachmann 2020'}, {'This study', 'Bachmann 2020'}}, ...
  'val',   {[6.6 6.9], [3.47 3.76 4.15], [0.45 0.58], [130 123]}, ...
  'lo',    {[5.9 NaN], [NaN NaN NaN], [NaN NaN], [NaN NaN]}, ...
  'hi',    {[7.3 NaN], [NaN NaN NaN], [NaN NaN], [NaN NaN]});

figure;
for i = 1:4
    subplot(1, 4, i); hold on
    p = P(i);
    for j = 1:numel(p.val)
        if j == 1, c = C.alps; elseif contains(p.labels{j}, 'air'), c = C.grey; else, c = C.ink; end
        bar(j, p.val(j), 0.6, 'FaceColor', c, 'EdgeColor', 'none');
        if isfinite(p.lo(j)), plot([j j], [p.lo(j) p.hi(j)], '-', 'Color', C.grey, 'LineWidth', 2); end
        text(j, p.val(j), sprintf('%g', p.val(j)), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
    end
    set(gca, 'XTick', 1:numel(p.val), 'XTickLabel', p.labels, 'XTickLabelRotation', 30);
    ylabel(p.unit); title(p.title, 'FontWeight', 'normal');
    ylim([0 max(p.val) * 1.25]);
end
save_fig('fig22_literature');
