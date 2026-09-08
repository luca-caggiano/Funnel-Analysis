import os

import duckdb
from dotenv import load_dotenv
from tqdm import tqdm

def import_tables():
    load_dotenv()
    oct_2019 = os.getenv("oct_2019")
    nov_2019 = os.getenv("nov_2019")
    dec_2019 = os.getenv("dec_2019")
    jan_2020 = os.getenv("jan_2020")
    feb_2020 = os.getenv("feb_2020")
    db = os.getenv("db")

    with duckdb.connect(db) as con:
        con.sql("CREATE SCHEMA IF NOT EXISTS source")

        files = [
            ("oct_2019", oct_2019),
            ("nov_2019", nov_2019),
            ("dec_2019", dec_2019),
            ("jan_2020", jan_2020),
            ("feb_2020", feb_2020),
        ]

        for table_name, file_path in tqdm(files, desc="Loading files", unit="file"):
            con.sql(
                f"CREATE TABLE IF NOT EXISTS source.{table_name} AS SELECT * FROM read_csv_auto('{file_path}')")