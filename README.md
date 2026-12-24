# Global Population & Geographic Insights Using SQL

**Student:** Varun Suthar | **Tool used:** SQL (MySQL World sample database)

## 1. Project overview
Sapphire IQ wants to understand how population is spread across countries, cities and continents, and which languages are spoken. This project answers that with SQL reports for management.

## 2. Dataset
`data/world.sql` has three tables: `country`, `city` and `countrylanguage`, linked by country code.

## 3. What is covered
All queries are in `sql/world_analysis.sql`.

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
Rendered from the query output.

![Continents](screenshot/Screenshot 2026-12-24 154032.png)
![Large countries](screenshot/<img width="1918" height="1026" alt="Screenshot 2026-12-24 154024" src="https://github.com/user-attachments/assets/1147a057-ce5d-4bdb-94a3-2aec957c7226" />
.png)
![Large cities](screenshots/large_cities.png)
![Top cities of India](screenshots/india_top_cities.png)
![Audit history](screenshots/audit_history.png)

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

## 8. How to run
1. In MySQL Workbench, run `data/world.sql`.
2. Run `sql/world_analysis.sql`.

## 9. Limitations
- The sample data is old and does not show current population.
- Languages are recorded per country, not per city.
- Task 6.3 adds 1,000 to Mumbai's population as a test, on every run.
