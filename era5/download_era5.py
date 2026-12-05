# downloads the ERA5 air temperature used for Figure 24 (backup slide "Is a lake just following the air?")
#
# dataset : ERA5 monthly averaged data on single levels from 1940 to present (Copernicus Climate Data Store)
#           https://cds.climate.copernicus.eu/datasets/reanalysis-era5-single-levels-monthly-means
# what    : 2 m temperature (and geopotential = ERA5's own ground height), every month 2013-2021,
#           the same years as LakeTEMP, whole globe, 0.25 degree grid, NetCDF
#
# before running:
#   1. make a free account at https://cds.climate.copernicus.eu and accept the ERA5 licence on the dataset page
#   2. put your API key in ~/.cdsapirc (instructions: https://cds.climate.copernicus.eu/how-to-api)
#   3. pip install cdsapi
#
#   python download_era5.py
#
# makes era5_t2m_monthly_2013_2021.nc (about 400 MB) and era5_geopotential.nc in this folder.
# Then copy (or leave) them next to the MATLAB scripts and run matlab/fig24_era5_air.m.
import cdsapi

c = cdsapi.Client()
common = {
    "product_type": ["monthly_averaged_reanalysis"],
    "year": [str(y) for y in range(2013, 2022)],
    "month": [f"{m:02d}" for m in range(1, 13)],
    "time": ["00:00"],
    "data_format": "netcdf",
    "download_format": "unarchived",
}

c.retrieve("reanalysis-era5-single-levels-monthly-means",
           {**common, "variable": ["2m_temperature"]},
           "era5_t2m_monthly_2013_2021.nc")

# ground height of each ERA5 cell (geopotential / 9.80665 = metres); only one month is needed
c.retrieve("reanalysis-era5-single-levels-monthly-means",
           {**common, "variable": ["geopotential"], "year": ["2013"], "month": ["01"]},
           "era5_geopotential.nc")
