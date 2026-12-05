# ERA5 air temperature (backup analysis)

Used only for **Figure 24** (backup slide "Is a lake just following the air?"). It is not part of the main results.

**Data:** [ERA5 monthly averaged data on single levels](https://cds.climate.copernicus.eu/datasets/reanalysis-era5-single-levels-monthly-means), Copernicus Climate Change Service. Variables: 2 m temperature and geopotential, every month from 2013 to 2021, whole globe, NetCDF.

Hersbach, H., et al. (2020). The ERA5 global reanalysis. *Quarterly Journal of the Royal Meteorological Society, 146*(730), 1999–2049. https://doi.org/10.1002/qj.3803

## Download

1. Make a free account at the [Climate Data Store](https://cds.climate.copernicus.eu) and accept the ERA5 licence on the dataset page.
2. Save your API key in `~/.cdsapirc` as described in the [CDS API guide](https://cds.climate.copernicus.eu/how-to-api).
3. Run:

```
pip install cdsapi
python download_era5.py
```

This makes `era5_t2m_monthly_2013_2021.nc` and `era5_geopotential.nc` in this folder. The files are too large for GitHub, so they are not included here.

## Run the figure

In MATLAB, from the `matlab` folder, run `step0_load_year` once (it needs `laketemp_clean.csv.gz`), then `fig24_era5_air`. The script:

- averages ERA5 into 12 calendar months (2013–2021), the same way LakeTEMP stores one average per month;
- takes the ERA5 cell each lake sits in;
- compares ice-free lake months with the air of the same month and of 1–3 months earlier (R²);
- estimates each depth class's lag as the share of weight on the previous month's air.

The results are preliminary: the same month's air explains about 92% of lake temperature, and deeper lakes lag the air by up to about half a month.
