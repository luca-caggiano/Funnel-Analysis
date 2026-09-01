from dotenv import load_dotenv
import psycopg2
import os
from tqdm import tqdm

# LOAD DATA PATH AND CREATE CSV FILE PATHS
print("LOADING PATHS...")

load_dotenv()
raw_folder = os.getenv("raw_data")
files = os.listdir(raw_folder)
paths = [os.path.join(raw_folder, file) for file in files ] # all the paths to all the raw csv

# connect to the database
conn = psycopg2.connect(
    dbname = os.getenv('dbname'),
    user = os.getenv('user'),
    password = os.getenv('password'),
    host = os.getenv('host'),
    port = os.getenv('port')
)

print("CONNECTION ESTABLISHED")

# CREATE REQUIRED TABLES
with open("Scripts/SQL/tables.sql") as f:
    tables = f.read()
cur = conn.cursor()
cur.execute(tables)  # execute tables.sql

print("TABLES CREATED")

# LOAD CSV
names = dict(zip(paths, ["jan_2020", "dec_2019", "feb_2020", "nov_2019", "oct_2019"])) # file path : sql table name pairs, to reference each file to its respective database table
cur.execute("SET search_path TO source;") # search into 'source' schema

for file_path, table_name in names.items():
    file_size = os.path.getsize(file_path)
    with open(file_path) as f:
        next(f)    
        with tqdm.wrapattr(f, "read", total=file_size, desc=table_name, unit='B', unit_scale=True) as file_progress: 
            cur.copy_from(file_progress, table_name, sep=",")
    print(f"{file_path.split("/")[-1]} loaded to {table_name}\n")

conn.commit()

print("✅ Import completed")