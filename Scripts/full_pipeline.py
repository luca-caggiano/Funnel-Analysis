from import_to_db import import_tables
from export_to_csv import export_tables

import os
import re
from dotenv import load_dotenv
import duckdb
from tqdm import tqdm

# SET ALL THE PATHS IN THE .env FILE BEFORE RUNNING THIS SCRIPT

load_dotenv()
db = os.getenv("db")

import_tables()

def run_queries(sql_file):
    with open(sql_file) as f:
        queries = [query.strip() for query in f.read().split(";") if query.strip()]        
            
    with duckdb.connect(db) as dd:
        dd.sql("SET enable_progress_bar = false")

        file_name = os.path.basename(sql_file)
        with tqdm(total=len(queries), desc=f"Running {file_name}", unit="query") as progress:
            for query in queries:
                dd.sql(query)
                progress.update(1)
            
run_queries('Scripts/data_preparation.sql')
run_queries('Scripts/normalization.sql')

print("EXPORTING TABLES...")
export_tables()

print("DATA PREPARATION ENDED")