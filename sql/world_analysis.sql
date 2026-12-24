-- Global Population & Geographic Insights Using SQL (Sapphire IQ)
-- Student: Varun Suthar
-- Database: MySQL World sample database. Load world.sql first.
USE world;

-- ================= Objective 1: Explore countries and cities =================
-- 1.1 All countries
SELECT Name FROM country ORDER BY Name;

-- 1.2 First 10 countries (alphabetical) with population
SELECT Name, Population FROM country ORDER BY Name LIMIT 10;

-- 1.3 Countries in Asia, Europe and Africa
SELECT Name, Continent FROM country
WHERE Continent IN ('Asia','Europe','Africa') ORDER BY Continent, Name;

-- 1.4 Cities with more than 5 million people
SELECT Name, CountryCode, Population FROM city
WHERE Population > 5000000 ORDER BY Population DESC;

-- ================= Objective 2: Connect multiple tables =================
-- 2.1 Each city with its country
SELECT ci.Name AS City, co.Name AS Country
FROM city ci JOIN country co ON co.Code = ci.CountryCode
ORDER BY Country, City;

-- 2.2 Each country with its capital (LEFT JOIN keeps countries without one)
SELECT co.Name AS Country, ci.Name AS Capital
FROM country co LEFT JOIN city ci ON ci.ID = co.Capital
ORDER BY Country;

-- 2.3 Country, city and language
-- Languages are recorded per country, so each city repeats once per language.
SELECT co.Name AS Country, ci.Name AS City, cl.Language
FROM country co
JOIN city ci ON ci.CountryCode = co.Code
JOIN countrylanguage cl ON cl.CountryCode = co.Code
ORDER BY Country, City, cl.Language;

-- 2.4 Countries with no city in the city table
SELECT co.Name AS Country
FROM country co LEFT JOIN city ci ON ci.CountryCode = co.Code
WHERE ci.ID IS NULL ORDER BY Country;

-- ================= Objective 3: Population reports =================
-- 3.1 Number of countries per continent
SELECT Continent, COUNT(*) AS Total_Countries FROM country
GROUP BY Continent ORDER BY Total_Countries DESC;

-- 3.2 Total population per continent
SELECT Continent, SUM(Population) AS Total_Population FROM country
GROUP BY Continent ORDER BY Total_Population DESC;

-- 3.3 Average country population per continent
SELECT Continent, ROUND(AVG(Population)) AS Avg_Population FROM country
GROUP BY Continent ORDER BY Avg_Population DESC;

-- 3.4 Continents with more than 500 million people
SELECT Continent, SUM(Population) AS Total_Population FROM country
GROUP BY Continent HAVING SUM(Population) > 500000000
ORDER BY Total_Population DESC;

-- ================= Objective 4: Advanced analysis =================
-- 4.1 Countries with more than 100 million people
SELECT Name, Continent, Population FROM country
WHERE Population > 100000000 ORDER BY Population DESC;

-- 4.2 Top 5 most populated countries in each continent
SELECT Continent, Name, Population, Position
FROM (SELECT Continent, Name, Population,
             ROW_NUMBER() OVER (PARTITION BY Continent ORDER BY Population DESC, Name) AS Position
      FROM country) ranked
WHERE Position <= 5 ORDER BY Continent, Position;

-- 4.3 Each country's share of its continent's population
SELECT Continent, Name, Population,
       ROUND(100 * Population / NULLIF(SUM(Population) OVER (PARTITION BY Continent), 0), 2) AS Share_Percent
FROM country ORDER BY Continent, Share_Percent DESC;

-- 4.4 Countries above their continent's average population
SELECT Continent, Name, Population, ROUND(Continent_Avg) AS Continent_Avg
FROM (SELECT Continent, Name, Population,
             AVG(Population) OVER (PARTITION BY Continent) AS Continent_Avg
      FROM country) t
WHERE Population > Continent_Avg ORDER BY Continent, Population DESC;

-- ================= Objective 5: Stored procedures =================
DROP PROCEDURE IF EXISTS CountriesByContinent;
DROP PROCEDURE IF EXISTS TopCitiesByCountry;
DROP PROCEDURE IF EXISTS OfficialLanguageCount;
DROP PROCEDURE IF EXISTS ContinentSummary;
DELIMITER //
-- 5.1 Countries in a chosen continent
CREATE PROCEDURE CountriesByContinent(IN p_continent VARCHAR(20))
BEGIN
  SELECT Name, Region, Population FROM country
  WHERE Continent = p_continent ORDER BY Name;
END //

-- 5.2 Top 5 cities of a chosen country (3-letter code)
CREATE PROCEDURE TopCitiesByCountry(IN p_code CHAR(3))
BEGIN
  SELECT Name, District, Population FROM city
  WHERE CountryCode = p_code ORDER BY Population DESC LIMIT 5;
END //

-- 5.3 Number of official languages per country (0 if none recorded)
CREATE PROCEDURE OfficialLanguageCount()
BEGIN
  SELECT co.Name AS Country, COUNT(cl.Language) AS Official_Languages
  FROM country co
  LEFT JOIN countrylanguage cl ON cl.CountryCode = co.Code AND cl.IsOfficial = 'T'
  GROUP BY co.Code, co.Name ORDER BY Official_Languages DESC, co.Name;
END //

-- 5.4 Population summary of a chosen continent
CREATE PROCEDURE ContinentSummary(IN p_continent VARCHAR(20))
BEGIN
  SELECT p_continent AS Continent, COUNT(*) AS Total_Countries,
         SUM(Population) AS Total_Population, ROUND(AVG(Population)) AS Avg_Population,
         MAX(Population) AS Highest_Population, MIN(Population) AS Lowest_Population
  FROM country WHERE Continent = p_continent;
END //
DELIMITER ;

CALL CountriesByContinent('Asia');
CALL TopCitiesByCountry('IND');
CALL OfficialLanguageCount();
CALL ContinentSummary('Europe');

-- ================= Objective 6: Track population changes =================
-- 6.1 Audit table
CREATE TABLE IF NOT EXISTS city_population_audit (
  Audit_ID INT AUTO_INCREMENT PRIMARY KEY,
  City_ID INT NOT NULL,
  City_Name CHAR(35) NOT NULL,
  Old_Population INT NOT NULL,
  New_Population INT NOT NULL,
  Changed_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 6.2 Trigger: record old and new population when it changes
DROP TRIGGER IF EXISTS trg_city_population_audit;
DELIMITER //
CREATE TRIGGER trg_city_population_audit AFTER UPDATE ON city
FOR EACH ROW
BEGIN
  IF OLD.Population <> NEW.Population THEN
    INSERT INTO city_population_audit (City_ID, City_Name, Old_Population, New_Population)
    VALUES (OLD.ID, OLD.Name, OLD.Population, NEW.Population);
  END IF;
END //
DELIMITER ;

-- 6.3 Update one city and check the audit table (+1000 is a demo value)
UPDATE city SET Population = Population + 1000 WHERE ID = 1024;
SELECT * FROM city_population_audit WHERE City_ID = 1024;

-- 6.4 Full change history
SELECT Audit_ID, City_Name, Old_Population, New_Population,
       New_Population - Old_Population AS Change_In_Population, Changed_At
FROM city_population_audit ORDER BY Changed_At, Audit_ID;
