# hivesql-queries

SQL queries used in [@demotruk's user retention series](https://peakd.com/hive-110144/@demotruk/series-on-user-retention) on Hive. All queries run against [HiveSQL](https://hivesql.io/), the public SQL Server instance maintained by [@arcange](https://peakd.com/@arcange).

## Setup

1. Get HiveSQL access at [hivesql.io](https://hivesql.io/)
2. Install dependencies:
   ```
   pip install -r requirements.txt
   ```
3. Copy `.env.example` to `.env` and add your connection string:
   ```
   cp .env.example .env
   ```
4. Install [ODBC Driver 17 for SQL Server](https://learn.microsoft.com/en-us/sql/connect/odbc/download-odbc-driver-for-sql-server)

## Usage

```bash
# Run a query from a file
python run_query.py --file queries/08_app_retention/cohort_app_retention.sql

# Run inline SQL
python run_query.py "SELECT TOP 10 name FROM Accounts ORDER BY created DESC"

# Save output to CSV
python run_query.py --file queries/01_rewards_retention/query1_first_month.sql --output results.csv
```

## Query Organization

Queries are organized by the post they support:

| Folder | Post |
|--------|------|
| `01_rewards_retention` | [The Single Most Impactful Thing You Can Do For Hive](https://peakd.com/hive-133987/@demotruk/the-single-most-impactful-thing-you-can-do-for-hive-upvote-a-newbie) and earlier retention posts |
| `02_introduceyourself` | [The Rise, Abuse, and Quiet Migration of #introduceyourself](https://peakd.com/hive-107705/@demotruk/the-rise-abuse-and-quiet-migration-of-introduceyourself) |
| `03_community_density` | [Why Spanish-Speakers Stay on Hive](https://peakd.com/hive-107705/@demotruk/why-spanish-speakers-stay-on-hive) |
| `04_users_and_price` | [Is Growing Hive Worth It?](https://peakd.com/hive-107705/@demotruk/is-growing-hive-worth-it) |
| `05_extraction_critique` | [Extracting Value From Hive? What the Data Actually Shows](https://peakd.com/hive-133987/@demotruk/extracting-value-from-hive-what-the-data-actually-shows) |
| `06_meetup_retention` | [The 1.8% Who Met In Person Became 18% of Everyone Who Stayed](https://peakd.com/hive-133987/@demotruk/the-18percent-who-met-in-person-became-18percent-of-everyone-who-stayed) |
| `08_app_retention` | [Does the App You Start On Predict Whether You Stay?](https://peakd.com/hive-133987/@demotruk/does-the-app-you-start-on-predict-whether-you-stay) |

## HiveSQL Etiquette

HiveSQL is a shared community resource. These queries were designed to minimize load:

- All queries are bounded by date ranges
- Large table joins always have a selective filter on at least one side
- Queries that scan `body` or `json_metadata` are limited to one year at a time
- `TOP N` is used for exploration before running full aggregations

If you adapt these queries, please follow the same principles. See [HiveSQL guidelines](https://hivesql.io/) for more.

## License

MIT
