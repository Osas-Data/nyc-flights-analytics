import duckdb
import nycflights13

TABLES = ["flights", "airlines", "airports", "planes", "weather"]

with duckdb.connect("flights.duckdb") as con:
    con.execute("create schema if not exists raw")

    for name in TABLES:
        frame = getattr(nycflights13, name)
        con.register("frame", frame)
        con.execute(f"create or replace table raw.{name} as select * from frame")
        con.unregister("frame")
        print(f"raw.{name}: {len(frame):,} rows")