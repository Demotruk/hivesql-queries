"""
Run a SQL query against HiveSQL and output results as CSV.

Usage:
    python run_query.py "SELECT TOP 10 * FROM Comments"
    python run_query.py --file query.sql
    python run_query.py --file query.sql --output results.csv
"""

import sys
import os
import csv
import argparse
import pyodbc
from dotenv import load_dotenv

load_dotenv()


def get_connection():
    conn_str = os.environ.get("HIVESQL_CONNECTION_STRING")
    if not conn_str or conn_str == "your_connection_string_here":
        print("ERROR: Set HIVESQL_CONNECTION_STRING in .env file", file=sys.stderr)
        sys.exit(1)
    # Translate ADO.NET-style keywords to ODBC-style
    replacements = {
        "data source": "server",
        "initial catalog": "database",
        "user id": "uid",
        "password": "pwd",
    }
    parts = [p.strip() for p in conn_str.split(";") if p.strip()]
    odbc_parts = []
    for part in parts:
        key, _, val = part.partition("=")
        key_lower = key.strip().lower()
        odbc_key = replacements.get(key_lower, key.strip())
        odbc_parts.append(f"{odbc_key}={val.strip()}")
    if not any(p.lower().startswith("driver") for p in odbc_parts):
        odbc_parts.insert(0, "driver={ODBC Driver 17 for SQL Server}")
    return pyodbc.connect(";".join(odbc_parts))


def run_query(sql, output_file=None):
    conn = get_connection()
    cursor = conn.cursor()
    print(f"Executing query...", file=sys.stderr)
    cursor.execute(sql)

    columns = [desc[0] for desc in cursor.description]
    rows = cursor.fetchall()
    print(f"Returned {len(rows)} rows.", file=sys.stderr)

    if output_file:
        out = open(output_file, "w", newline="", encoding="utf-8")
    else:
        out = open(sys.stdout.fileno(), "w", newline="", encoding="utf-8", closefd=False)
    writer = csv.writer(out)
    writer.writerow(columns)
    for row in rows:
        writer.writerow(list(row))

    if output_file:
        out.close()
        print(f"Results written to {output_file}", file=sys.stderr)

    cursor.close()
    conn.close()


def main():
    parser = argparse.ArgumentParser(description="Run SQL against HiveSQL")
    parser.add_argument("sql", nargs="?", help="SQL query string")
    parser.add_argument("--file", "-f", help="Path to .sql file")
    parser.add_argument("--output", "-o", help="Output CSV file path")
    args = parser.parse_args()

    if args.file:
        with open(args.file, "r", encoding="utf-8") as f:
            sql = f.read()
    elif args.sql:
        sql = args.sql
    else:
        parser.error("Provide a SQL query or --file")

    run_query(sql, args.output)


if __name__ == "__main__":
    main()
