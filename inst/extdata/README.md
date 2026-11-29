# Chart example data

- `holocene-volcanoes.csv.gz` contains the 1,215 Holocene entries in the [May 2026 Smithsonian GVP snapshot distributed by moderndive](https://github.com/moderndive/volcanoes/tree/7afe3f61fbce18173f41cd009a4c53b7468ea407). It retains the volcano ID, name, country, primary volcano type, coordinates and elevation in metres. [Smithsonian Global Volcanism Program terms and attribution](https://volcano.si.edu/gvp_terms.cfm).
- `plate-boundaries.geojson.gz` retains the named lines of [PB2002](https://github.com/fraxen/tectonicplates/blob/339b0c56563c118307b1f4542703047f5f698fae/GeoJSON/PB2002_boundaries.json), simplified at 0.2 degrees and rounded to two decimals for the world map. Peter Bird, converted by Hugo Ahlenius, Nordpil and contributors, [ODC Attribution 1.0](https://opendatacommons.org/licenses/by/1-0/).
- `stars.csv` preserves the 404-star sample used in [Nadieh Bremer's Hertzsprung–Russell diagram](https://bl.ocks.org/nbremer/eb0d1fd4118b731d069e2ff98dfadc47), formerly distributed as `highcharter::stars`.

`stars-field.jpg` is the background photograph [ESO/Digitized Sky Survey 2, around the Hubble Ultra Deep Field](https://www.eso.org/public/images/eso1832b/), credited in the Stars example. The script embeds this local image so it also works outside the website.

`les-miserables.csv` contains 254 weighted co-appearance links among 77
characters from Victor Hugo's novel, compiled by Donald Knuth for the
[Stanford GraphBase](https://www-cs.stanford.edu/~knuth/sgb.html), whose original
programs and data are public domain. It retains only endpoints and weights
from the [JSON snapshot in Mike Bostock's example](https://gist.githubusercontent.com/mbostock/4062045/raw/35f1541d6e814e51eb4b6ddf4d235b4d39012fab/miserables.json).
The CSV renames `source,target,value` to `from,to,weight` and omits the example's
group assignments. The R recipe calculates communities afresh with igraph.
The network describes the novel's characters, rather than a musical production.

`districts.geojson` and `districts.topo.json` encode the same two illustrative
districts in the maps vignette. Their `code` properties are the strings
`"01"` and `"02"`.

`spy-2025.csv` is a fixed snapshot of daily SPDR S&P 500 ETF Trust (SPY)
OHLC, volume and adjusted-close values from Yahoo Finance. Downloaded on
2026-11-16 with:

```r
x <- quantmod::getSymbols("SPY", from = "2025-01-01", to = "2026-01-01",
                         auto.assign = FALSE)
write.csv(data.frame(date = as.Date(zoo::index(x)), zoo::coredata(x)),
          "inst/extdata/spy-2025.csv", row.names = FALSE)
```

It supplies 250 trading days for the closing Stock dashboard. That example
adjusts OHLC using the supplied adjusted close and retains the reported volume.
Source: https://finance.yahoo.com/quote/SPY/history/

`world-tile-grid.csv` supplies the specialized tile-map example. Official
map boundaries and their provenance are documented in `maps/README.md` in the installed package.

`catarina-wind.csv` contains modified Copernicus Climate Change Service
information. Source: Hersbach et al., [ERA5 hourly data on single levels](https://doi.org/10.24381/cds.adbb2d47)
([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)), distributed in
[Google's ARCO-ERA5 archive](https://github.com/google-research/arco-era5).
The 280 grid points sample the eastward and northward 10 m wind components
(`u` and `v` in m/s) at 2004-03-27 18:00 UTC. The following extraction
reproduces the CSV with Python, xarray, gcsfs and Zarr.

```python
import numpy as np
import xarray as xr

store = "gs://gcp-public-data-arco-era5/ar/full_37-1h-0p25deg-chunk-1.zarr-v3"
ds = xr.open_zarr(store, chunks=None, storage_options={"token": "anon"})
field = ds[["10m_u_component_of_wind", "10m_v_component_of_wind"]].sel(
    time="2004-03-27T18:00", latitude=np.arange(-23.25, -33.01, -0.75),
    longitude=np.arange(304.5, 318.76, 0.75)
)
rows = field.to_dataframe().reset_index().rename(columns={
    "longitude": "lon", "latitude": "lat",
    "10m_u_component_of_wind": "u", "10m_v_component_of_wind": "v"
})
rows["lon"] -= 360
rows[["lon", "lat", "u", "v"]].round(2).to_csv("catarina-wind.csv", index=False)
```

`manchester-airport.geojson` retains all 416 geometries from the [POSCON UK
EGCC snapshot](https://github.com/POSCON-United-Kingdom/UK-Radar-Data/blob/6a020b03fbfeffe9f7eb53e4b4559de48134e351/AirfieldGeoJson/EGCC.geojson).
The example keeps `aeroway`, `ref` and `name`. Where the source has no name,
the label uses the feature category and any available reference.

`laguna-seca.geojson` keeps the `surface`, `pit_lane` and `apex` features from
[Track Atlas](https://github.com/tobi/track-atlas/blob/8c12ac414ea74ffe4a3ef74b294a2eafab7ee60d/tracks/laguna-seca/raw/layers/gp.surface.geojson).
Each feature retains its geometry and role and has a label for the tooltip.
[Track Atlas sources and attribution](https://github.com/tobi/track-atlas/blob/8c12ac414ea74ffe4a3ef74b294a2eafab7ee60d/ATTRIBUTION.md).

Both extracts contain data © OpenStreetMap contributors and are distributed
under the [Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/).
