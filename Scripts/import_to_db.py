import os

import duckdb
from dotenv import load_dotenv
from tqdm import tqdm


def import_tables():
    load_dotenv()
    raw_folder = os.getenv("raw_data")
    table_paths = []
    table_names = []
    
    for table in os.listdir(raw_folder): # list the csv files in the folder, e.g. 2019-Dec.csv
        table_paths.append(os.path.join(raw_folder, table)) # build and append the complete path for each csv table
        name = table.replace(".csv", "")
        table_names.append(f"{name[-3:].lower()}_{name[:4]}") # create and append the sql table name, e.g. 2019-Dec -> dec_2019
        
    paths_names_pairs = dict(zip(table_paths, table_names)) # maps each csv path to its respective table name
    
    db = os.getenv("db")

    with duckdb.connect(db) as con:
        con.sql("CREATE SCHEMA IF NOT EXISTS source")
        for path, name in tqdm(paths_names_pairs.items(), desc="Loading files", unit="file"):
            con.sql(
                f"CREATE TABLE IF NOT EXISTS source.{name} AS SELECT * FROM read_csv_auto('{path}')")
                