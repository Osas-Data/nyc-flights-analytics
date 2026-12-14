import subprocess
import sys
from pathlib import Path

import duckdb
import streamlit as st

ROOT = Path(__file__).parent
DB = ROOT / "flights.duckdb"


@st.cache_resource(show_spinner="Building the data (first run only)...")
def build_database():
    if not DB.exists():
        subprocess.run([sys.executable, "scripts/load_raw.py"], cwd=ROOT, check=True)
        subprocess.run(
            [sys.executable, "-m", "dbt.cli.main", "build", "--profiles-dir", "."],
            cwd=ROOT,
            check=True,
        )


def query(sql, params=None):
    with duckdb.connect(str(DB), read_only=True) as con:
        return con.execute(sql, params or []).df()


LATE_PCT = """round(100.0 * count(*) filter (where arrival_status = 'late')
    / nullif(count(*) filter (where arrival_status in ('on time', 'late')), 0), 1)"""

st.set_page_config(page_title="NYC Flight Delays", layout="wide")
build_database()

st.title("NYC Flight Delays, 2013")
st.caption("A flight is late if it arrives 15 or more minutes after schedule.")

# The choices shown in the sidebar
airports = query("select distinct origin_code from main_marts.fct_flights order by 1")["origin_code"].tolist()
airlines = query("select airline_name from main_marts.dim_airlines order by 1")["airline_name"].tolist()

chosen_airports = st.sidebar.multiselect("Departure airport", airports, default=airports)
chosen_airlines = st.sidebar.multiselect("Airline", airlines, placeholder="All airlines")

if not chosen_airports:
    st.info("Choose at least one departure airport.")
    st.stop()

# Build the filter: one ? for each chosen value
where = f"f.origin_code in ({','.join('?' * len(chosen_airports))})"
params = list(chosen_airports)
if chosen_airlines:
    where += f" and a.airline_name in ({','.join('?' * len(chosen_airlines))})"
    params += chosen_airlines

source = f"""main_marts.fct_flights as f
    join main_marts.dim_airlines as a using (carrier_code)
    where {where}"""

totals = query(
    f"""select count(*) as flights, {LATE_PCT} as late_pct,
        round(100.0 * count(*) filter (where is_cancelled) / nullif(count(*), 0), 1) as cancelled_pct
    from {source}""",
    params,
).iloc[0]

if totals["flights"] == 0:
    st.warning("No flights match these filters.")
    st.stop()

col1, col2, col3 = st.columns(3)
col1.metric("Scheduled flights", f"{int(totals['flights']):,}")
col2.metric("Late arrivals", f"{totals['late_pct']:.1f}%")
col3.metric("Cancelled", f"{totals['cancelled_pct']:.1f}%")
st.subheader("Late arrivals by scheduled departure hour")
hourly = query(
    f"""select scheduled_departure_hour as hour, {LATE_PCT} as late_pct
    from {source}
    group by 1 having count(*) >= 100 order by 1""",
    params,
)
st.bar_chart(hourly, x="hour", y="late_pct", x_label="Departure hour", y_label="Late (%)")
st.caption("Hours with fewer than 100 flights are hidden.")

st.subheader("Airline comparison")
carriers = query(
    f"""select a.airline_name as Airline, count(*) as Flights, {LATE_PCT} as "Late (%)"
    from {source}
    group by 1 order by 3""",
    params,
)
st.dataframe(carriers, hide_index=True, width="stretch")