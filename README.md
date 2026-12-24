# Global Population & Geographic Insights Using SQL

**Student:** Varun Suthar | **Tool used:** SQL (MySQL World sample database)

## 1. Project overview
Sapphire IQ wants to understand how population is spread across countries, cities and continents, and which languages are spoken. This project answers that with SQL reports for management.

## 2. Dataset
`data/world.sql` has three tables: `country`, `city` and `countrylanguage`, linked by country code.

## 3. What is covered
All queries are in `sql/world_analysis.sql`. `sql/world_complete_project.sql` combines the data and queries.

| Objective | Topic | SQL used |
|---|---|---|
| 1 | Explore countries and cities | SELECT, WHERE, ORDER BY, LIMIT |
| 2 | Connect tables | JOIN, LEFT JOIN |
| 3 | Population reports | GROUP BY, HAVING, aggregates |
| 4 | Advanced analysis | Window functions, subqueries |
| 5 | Automated reports | Stored procedures |
| 6 | Track changes | Audit table, trigger |

## 4. Metric definitions
- Continent population = SUM of country populations
- Average population = AVG of country populations in a continent
- Share % = 100 x country population / continent population

## 5. Result previews
MySQL Workbench screenshots:

![All countries](screenshots/all_countries.png)
![Countries by continent](screenshots/countries_by_continent.png)
![Audit history](screenshots/audit_history.png)

Tables rendered from query output:

![Continents](screenshots/continent_population.png)
![Large countries](screenshots/large_countries.png)
![Large cities](screenshots/large_cities.png)
![Top cities of India](screenshots/india_top_cities.png)

## 6. Key findings
1. Asia holds about 61% of the population in this database, followed by Africa (12.9%) and Europe (12.0%).
2. China and India together account for about 37.7% of the total.
3. Only 10 countries have more than 100 million people.
4. 24 cities have more than 5 million people; Mumbai is the largest at 10.5 million.
5. 7 countries have no city listed.

## 7. Recommendations
1. For population-based planning, look at Asia first, since it has most of the population.
2. Fill in or flag the missing city data before comparing countries at city level.
3. Refresh the data from a current source before making real business decisions.

## Result and conclusion
The database holds 239 countries, 4,079 cities and 984 country-language records. All six objectives (24 tasks) were carried out.

| Measure | Result |
|---|---|
| Most populated continent | Asia, 3.71 billion (about 61%) |
| Second and third | Africa, 784 million; Europe, 730 million |
| Most populated countries | China, 1.28 billion; India, 1.01 billion |
| Most populated city | Mumbai, 10.5 million |
| Countries above 100 million | 10 |
| Cities above 5 million | 24 |
| Countries with no city listed | 7 |

Joins produced combined country, city and language reports. Aggregate and window functions compared continents and ranked countries. Four stored procedures made reports reusable, and a trigger recorded a test update to Mumbai's population (10,500,000 to 10,501,000).

**Conclusion:** Population is heavily concentrated in Asia, with China and India holding about 37.7% of the total. The sample data is old, so current data should be used for real business decisions.

## 8. How to run
Open `sql/world_complete_project.sql` in MySQL Workbench and run it. It imports the data and runs every task. It reloads the `world` database from scratch.

Alternatively, run `data/world.sql`, then `sql/world_analysis.sql`. Output from a test run on MariaDB is in `results/query_results.txt`.

## 9. Limitations
- The sample data is old and does not show current population.
- Languages are recorded per country, not per city.
- Task 6.3 adds 1,000 to Mumbai's population as a test when the queries are run.
