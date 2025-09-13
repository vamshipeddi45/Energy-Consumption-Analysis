Create database Energy;
use Energy
-- 1. country table
CREATE TABLE country (
    CID VARCHAR(10) PRIMARY KEY,
    Country VARCHAR(100) UNIQUE
);

SELECT * FROM COUNTRY;
select count(*) from country;

-- 2. emission_3 table
CREATE TABLE emission_3 (
    country VARCHAR(100),
   energy_type VARCHAR(50),
    year INT,
    emission INT,
    per_capita_emission DOUBLE,
    FOREIGN KEY (country) REFERENCES country(Country)
);

SELECT * FROM EMISSION_3;

desc emission_3;
-- 3. population_3
CREATE TABLE population (
    countries VARCHAR(100),
    year INT,
    Value DOUBLE,
    FOREIGN KEY (countries) REFERENCES country(Country)
);
drop table population;
SELECT * FROM POPULATION;

-- 4. production table
CREATE TABLE production (
    country VARCHAR(100),
    energy VARCHAR(50),
    year INT,
    production INT,
    FOREIGN KEY (country) REFERENCES country(Country)
);
drop table production;

SELECT * FROM PRODUCTION;

-- 5. gdp_3 table
CREATE TABLE gdp_3 (
    Country VARCHAR(100),
    year INT,
    Value DOUBLE,
    FOREIGN KEY (Country) REFERENCES country(Country)
);
drop table gdp_3;
SELECT * FROM GDP_3;

-- 6. consumption table
CREATE TABLE consumption (
    country VARCHAR(100),
    energy VARCHAR(50),
    year INT,
        consumption INT,
    FOREIGN KEY (country) REFERENCES country(Country)
);

SELECT * FROM CONSUMPTION;

-- Data Analysis questions --
-- 1-- What is the total emission per country for the most recent year available?
select * from emission_3 where year = 2023 order by emission desc;




-- 2--What are the top 5 countries by GDP in the most recent year?
select * from gdp_3 where year = 2024 order by value desc limit 5;

-- 3--Compare energy production and consumption by country and year. 
SELECT p.country, p.year, SUM(p.production) AS total_production,
       SUM(c.consumption) AS total_consumption
FROM production p
JOIN consumption c 
  ON p.country=c.country AND p.year=c.year AND p.energy=c.energy
GROUP BY p.country, p.year;


-- 4. Which energy types contributing most to global emissions ?
SELECT energy_type, SUM(emission) AS total_emission
FROM emission_3
GROUP BY energy_type
ORDER BY total_emission DESC;


-- 5. Global emissions changing  year by year ?
SELECT year, SUM(emission) AS GlobalEmission
FROM emission_3
GROUP BY year
ORDER BY year;



-- 6. Trends of global GDP ?
SELECT Country, year, MAX(Value) AS GDP
FROM gdp_3
GROUP BY Country, year
ORDER BY Country, year;



-- 7. effects of population growth on global emission ?
SELECT p.countries, p.year, MAX(p.Value) AS POPULATION,
       SUM(e.emission) AS total_emission
FROM population p
JOIN emission_3 e ON p.countries=e.country AND p.year=e.year
GROUP BY p.countries, p.year
ORDER BY p.countries, p.year;



-- 8. Energy consumption trend for major economies ?
SELECT country, year, SUM(consumption) AS Total_Consumption
FROM consumption
WHERE country IN ('USA','China','India','Germany','Japan')
GROUP BY country, year
ORDER BY country, year;


-- 9. Average yearly change in per capita emissions (each country) ?
SELECT country, AVG(per_capita_emission) AS Avg_percapita_consumption
FROM emission_3
GROUP BY country;



-- 10. Emission-to-GDP ratio (Each country by year) ?
SELECT e.country, e.year,
       SUM(e.emission)/MAX(g.Value) AS emission_to_gdp
FROM emission_3 e
JOIN gdp_3 g ON e.country=g.Country AND e.year=g.year
GROUP BY e.country, e.year;




-- 11. Energy consumption per capita last decade ?
SELECT c.country, c.year,
       SUM(c.consumption)/MAX(p.Value) AS cons_per_capita
FROM consumption c
JOIN population p ON c.country=p.countries AND c.year=p.year
WHERE c.year >= (SELECT MAX(year)-10 FROM consumption)
GROUP BY c.country, c.year;



-- 12. Production per capita vary across countries ?
SELECT pr.country, pr.year,
       SUM(pr.production)/MAX(p.Value) AS prod_per_capita
FROM production pr
JOIN population p ON pr.country=p.countries AND pr.year=p.year
GROUP BY pr.country, pr.year;

-- 13. Highest energy consumption relative to GDP ?
SELECT c.country, c.year,
       SUM(c.consumption)/MAX(g.Value) AS Consum_to_GDP
FROM consumption c
JOIN gdp_3 g ON c.country=g.Country AND c.year=g.year
GROUP BY c.country, c.year
ORDER BY Consum_to_GDP DESC
LIMIT 10;



-- 14. Relation between GDP and Production ?
SELECT g.Country, g.year, MAX(g.Value) AS GDP,
       SUM(p.production) AS total_production
FROM gdp_3 g
JOIN production p ON g.Country=p.country AND g.year=p.year
GROUP BY g.Country, g.year
ORDER BY g.Country, g.year;



-- 15. Top 10 countries by population vs  emissions ?
SELECT DISTINCT p.year
FROM population p
JOIN emission_3 e 
  ON (p.countries)=(e.country)
 AND p.year=e.year
ORDER BY p.year DESC limit 10;



-- 16. Countries reduced per capita emissions over the last decade ?
SELECT country,
       MAX(per_capita_emission) - MIN(per_capita_emission) AS diff_emission
FROM emission_3
WHERE year >= (SELECT MAX(year)-10 FROM emission_3)
GROUP BY country
ORDER BY diff_emission ASC;

-- 17. Global share of emissions by countries ?
SELECT country,
       SUM(emission) * 100.0 / (SELECT SUM(emission) FROM emission_3) AS share_pct
FROM emission_3
GROUP BY country
ORDER BY share_pct DESC;


-- 18. What is the Global average GDP, emissions and population by year ?
SELECT g.year,
       AVG(g.Value) AS Avg_gdp,
       AVG(e.emission) AS Avg_emission,
       AVG(p.Value) AS Avg_population
FROM gdp_3 g
JOIN emission_3 e ON g.Country=e.country AND g.year=e.year
JOIN population p ON g.Country=p.countries AND g.year=p.year
GROUP BY g.year
ORDER BY g.year;
