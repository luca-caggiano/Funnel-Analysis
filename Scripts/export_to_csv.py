import os

import duckdb
from dotenv import load_dotenv

def export_tables():
    load_dotenv()
    path = os.getenv("export_path")
    db = os.getenv('db')
    tables = ['dim_customers', 'dim_date', 'dim_products', 'products_daily', 'sessions']

    with duckdb.connect(db) as dd:
        for table in tables:
            name = f"{table}.csv"
            dd.sql(f"copy marts.{table} to '{os.path.join(path, name)}' (header, delimiter ',')")
            print(f"table {table} exported")
            
            