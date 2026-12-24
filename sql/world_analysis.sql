-- Global population & geographic insights using sql (sapphire iq)
-- Student: Varun Suthar
-- Database: mysql world sample database. load world.sql first.

use world;

-- ================= Objective 1: Explore countries and cities =================

-- 1.1 All countries
select name from country order by name;

-- 1.2 First 10 countries (alphabetical) with population
select name, population from country order by name limit 10;

-- 1.3 Countries in asia, europe and africa
select name, continent from country
where continent in ('asia','europe','africa')
order by continent, name;

-- 1.4 Cities with more than 5 million people
select name, countrycode, population from city
where population > 5000000
order by population desc;


-- ================= Objective 2: Connect multiple tables =================

-- 2.1 Each city with its country
select ci.name as city, co.name as country
from city ci
join country co on co.code = ci.countrycode
order by country, city;

-- 2.2 Each country with its capital
select co.name as country, ci.name as capital
from country co
left join city ci on ci.id = co.capital
order by country;

-- 2.3 Country, city and language
select co.name as country, ci.name as city, cl.language
from country co
join city ci on ci.countrycode = co.code
join countrylanguage cl on cl.countrycode = co.code
order by country, city, cl.language;

-- 2.4 Countries with no city in the city table
select co.name as country
from country co
left join city ci on ci.countrycode = co.code
where ci.id is null
order by country;


-- ================= Objective 3: Population reports =================

-- 3.1 Number of countries per continent
select continent, count(*) as total_countries
from country
group by continent
order by total_countries desc;

-- 3.2 Total population per continent
select continent, sum(population) as total_population
from country
group by continent
order by total_population desc;

-- 3.3 Average country population per continent
select continent, round(avg(population)) as avg_population
from country
group by continent
order by avg_population desc;

-- 3.4 Continents with more than 500 million people
select continent, sum(population) as total_population
from country
group by continent
having sum(population) > 500000000
order by total_population desc;


-- ================= Objective 4: Advanced analysis =================

-- 4.1 Countries with more than 100 million people
select name, continent, population
from country
where population > 100000000
order by population desc;

-- 4.2 Top 5 most populated countries in each continent
select continent, name, population, position
from (
    select continent, name, population,
           row_number() over (
               partition by continent
               order by population desc, name
           ) as position
    from country
) ranked
where position <= 5
order by continent, position;

-- 4.3 Each country's share of its continent's population
select continent, name, population,
       round(
           100 * population /
           nullif(sum(population) over (partition by continent), 0),
           2
       ) as share_percent
from country
order by continent, share_percent desc;

-- 4.4 Countries above their continent's average population
select continent, name, population,
       round(continent_avg) as continent_avg
from (
    select continent, name, population,
           avg(population) over (
               partition by continent
           ) as continent_avg
    from country
) t
where population > continent_avg
order by continent, population desc;


-- ================= Objective 5: Stored procedures =================

drop procedure if exists countriesbycontinent;
drop procedure if exists topcitiesbycountry;
drop procedure if exists officiallanguagecount;
drop procedure if exists continentsummary;

delimiter //

-- 5.1 Countries in a chosen continent
create procedure countriesbycontinent(in p_continent varchar(20))
begin
    select name, region, population
    from country
    where continent = p_continent
    order by name;
end //

-- 5.2 Top 5 cities of a chosen country
create procedure topcitiesbycountry(in p_code char(3))
begin
    select name, district, population
    from city
    where countrycode = p_code
    order by population desc
    limit 5;
end //

-- 5.3 Number of official languages per country
create procedure officiallanguagecount()
begin
    select co.name as country,
           count(cl.language) as official_languages
    from country co
    left join countrylanguage cl
        on cl.countrycode = co.code
        and cl.isofficial = 't'
    group by co.code, co.name
    order by official_languages desc, co.name;
end //

-- 5.4 Population summary of a chosen continent
create procedure continentsummary(in p_continent varchar(20))
begin
    select p_continent as continent,
           count(*) as total_countries,
           sum(population) as total_population,
           round(avg(population)) as avg_population,
           max(population) as highest_population,
           min(population) as lowest_population
    from country
    where continent = p_continent;
end //

delimiter ;

-- Execute stored procedures
call countriesbycontinent('asia');
call topcitiesbycountry('ind');
call officiallanguagecount();
call continentsummary('europe');


-- ================= Objective 6: Track population changes =================

-- 6.1 Audit table
create table if not exists city_population_audit (
    audit_id int auto_increment primary key,
    city_id int not null,
    city_name char(35) not null,
    old_population int not null,
    new_population int not null,
    changed_at timestamp default current_timestamp
);

-- 6.2 Trigger: Record old and new population when it changes
drop trigger if exists trg_city_population_audit;

delimiter //

create trigger trg_city_population_audit
after update on city
for each row
begin
    if old.population <> new.population then
        insert into city_population_audit (
            city_id,
            city_name,
            old_population,
            new_population
        )
        values (
            old.id,
            old.name,
            old.population,
            new.population
        );
    end if;
end //

delimiter ;

-- 6.3 Update one city and check the audit table
update city
set population = population + 1000
where id = 1024;

select *
from city_population_audit
where city_id = 1024;

-- 6.4 Full change history
select audit_id,
       city_name,
       old_population,
       new_population,
       new_population - old_population as change_in_population,
       changed_at
from city_population_audit
order by changed_at, audit_id;
