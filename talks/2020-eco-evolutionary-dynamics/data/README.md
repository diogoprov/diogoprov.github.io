# abaco-coast.gpkg

Coastline of central Abaco, The Bahamas, used in the map of Iron Cay (`../figures.R`).

- **Source:** OpenStreetMap (`natural=coastline`), via the Overpass API, downloaded on 31 December 2026. © OpenStreetMap contributors, [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/).
- **Processing:** lines closed into polygons, reprojected from EPSG:4326, cropped to 25 km around Iron Cay, islets under 0.4 ha dropped, simplified with a 20 m tolerance.
- **CRS:** EPSG:32618 (WGS 84 / UTM zone 18N), metres.
- **Fields:** `name` is "Iron Cay" for that island (OSM way 29091056) and `NA` for all others, which were not named.
- **Caveat:** for illustration only. The seven founder islands are not marked, because their coordinates were not checked.
