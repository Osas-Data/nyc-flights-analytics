# NYC Flight Delays: an analytics engineering project

When do flights out of New York arrive late? I used dbt and DuckDB to turn raw data on
336,776 scheduled departures in 2013 into tested models that answer this.

## Findings
- 11.9% of 6am departures arrived late, compared with 37.4% of 9pm departures.
- 46.4% arrived late in rain, snow or low visibility, compared with 22.4% in dry, clear conditions.
- Among airlines with over 10,000 flights, on-time arrival ranged from 67.9% to 81.2%.

Late means 15 or more minutes behind schedule. These are associations, not proof of cause.

## Model layers
Raw, then staging, intermediate, and fact, dimension and summary tables, with 18 data tests.

## Run it
```bash
pip install -r requirements.txt
python scripts/load_raw.py
dbt build --profiles-dir .
**[Live dashboard](https://nyc-flights-analytics-qrgmjfezngapp8miii53zaj.streamlit.app)**
```