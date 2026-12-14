import sys
import duckdb

with duckdb.connect("flights.duckdb", read_only=True) as con:
    con.sql(sys.argv[1]).show()