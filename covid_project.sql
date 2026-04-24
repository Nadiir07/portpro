select location, date, total_cases, total_deaths, population,
 (total_deaths/ total_cases) * 100 as infected_pp_prct
from covid_deaths where location like '%brazil%' and continent is not null
order by 1, 2;

##highest infection rate 

select location, max(total_cases) as highest_infections, population,
 max((total_deaths/ total_cases) * 100) as max_infections_ppl_prct
from covid_deaths where continent is not null
 group by location, population 
 order by max_infections_ppl_prct desc;
 
 ##highest death rate by location
 select location, max(cast(total_deaths as signed)) as total_Deaths
from covid_deaths
where continent is not null
group by location
order by total_Deaths desc;
 ##highest death rate by continent

select continent, max(cast(total_deaths as signed)) as total_Deaths
from covid_deaths
group by continent
order by total_Deaths desc;

select location, max(cast(total_deaths as signed)) as total_Deaths
from covid_deaths where continent is not null
group by location
order by total_Deaths desc; 


##global numbers 

select sum(new_cases)as total_cases, 
sum(cast(new_deaths as signed)) as total_deaths,
sum(cast(new_deaths as signed))/ sum(new_cases) * 100 as total_deaths_pcts
from covid_deaths
where continent is not null;  

## joining and total population vs vaccination
select 
    dea.location, dea.continent,dea.date, dea.population, vac.new_vaccinations,
    sum(cast(vac.new_vaccinations as signed)) over(partition by dea.location order by dea.date) as updated_vaccinated_ppl
from covid_deaths dea
join covid_vaccinations vac
    on dea.location = vac.location 
    and dea.date = vac.date
where dea.continent is not null 
  and vac.new_vaccinations is not null
order by 1, 3; 

##using it as a CTE 

with vacupdated (location, continent,date,population, new_vaccination, updated_vaccinated_ppl) 
as (
select 
    dea.location, dea.continent,dea.date, dea.population, vac.new_vaccinations,
    sum(cast(vac.new_vaccinations as signed)) over(partition by dea.location order by dea.date) as updated_vaccinated_ppl
from covid_deaths dea
join covid_vaccinations vac
    on dea.location = vac.location 
    and dea.date = vac.date
where dea.continent is not null 
  and vac.new_vaccinations is not null
order by 1, 3
)
select *, (updated_vaccinated_ppl/population)*100 from vacUpdated;

##creating temp table 
###ROP TEMPORARY TABLE IF EXISTS temp_vac_updated;

CREATE TEMPORARY TABLE temp_vac_updated AS
SELECT 
    dea.location, 
    dea.continent, 
    dea.date, 
    dea.population, 
    IFNULL(NULLIF(vac.new_vaccinations, ''), 0) AS new_vaccinations,
    SUM(CAST(IFNULL(NULLIF(vac.new_vaccinations, ''), 0) AS SIGNED)) 
        OVER(PARTITION BY dea.location ORDER BY dea.date) AS updated_vaccinated_ppl
FROM covid_deaths dea
JOIN covid_vaccinations vac
    ON dea.location = vac.location 
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

SELECT *, (updated_vaccinated_ppl/population)*100 AS percent_vaccinated
FROM temp_vac_updated;



###create a view for it: 

CREATE VIEW percent_population_vaccinated AS
SELECT 
    dea.location, 
    dea.continent, 
    dea.date, 
    dea.population, 
    IFNULL(NULLIF(vac.new_vaccinations, ''), 0) AS new_vaccinations,
    SUM(CAST(IFNULL(NULLIF(vac.new_vaccinations, ''), 0) AS SIGNED)) 
        OVER(PARTITION BY dea.location ORDER BY dea.date) AS rolling_total_vaccinated
FROM covid_deaths dea
JOIN covid_vaccinations vac
    ON dea.location = vac.location 
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;