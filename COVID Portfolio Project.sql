
-- Running a quick test to make sure query is executed
select *
from dbo.CovidDeaths$
order by 3,4

--select data that we are going to use
select location,date,total_cases,new_cases,total_deaths,population
from dbo.CovidDeaths$
order by location asc

-- filtering data to check maximum number of cases, new_cases and total_deaths in a country

select location,max(total_cases) as max_cases,
max(new_cases) as max_new_cases,
max(total_deaths) as max_deaths

from dbo.CovidDeaths$
where location = 'Afghanistan'
group by location

-- looking at total cases and total deaths
select location,max(total_cases) as max_cases,
max(total_deaths) as max_deaths

from dbo.CovidDeaths$
where continent is not null
group by location
order by location asc

-- calculate the death percentage 
select location,max(total_cases) as max_cases,
max(total_deaths) as max_deaths,
(max(total_deaths)/max(total_cases))*100 as death_percentage

from dbo.CovidDeaths$
where total_cases>0 and continent is not null
group by location
order by death_percentage desc

-- looking at total cases vs population
--showing what percentage of population got COVID
-- showing data of countries rather than continents

select location,max(total_cases) as max_cases,population,
(max(total_cases)/population)*100 as infection_percentage
from dbo.CovidDeaths$
where continent is not null
group by location,population
order by infection_percentage desc

-- showing countries with highest death count per population

select location,
max(cast(total_deaths as int)) as total_deaths
from dbo.CovidDeaths$
where continent is not null
group by location
order by total_deaths desc

-- Filtering data by Continent
-- calaculate total deaths count by continent
select location,
max(cast(total_deaths as int)) as total_deaths
from dbo.CovidDeaths$
where continent is null
group by location
order by total_deaths desc


-- looking at total global death count
select sum(country_total_deaths) as global_death_count
from(
select location,
max(cast(total_deaths as int)) as country_total_deaths
from dbo.CovidDeaths$
where continent is not null
group by location
) t

-- showing continents with highest death count per population

select location,population,
max(cast(total_deaths as int)) as max_deaths,
(max(cast(total_deaths as int))/population)*100 as death_population_ratio
from dbo.CovidDeaths$
where continent is null
AND location IN (
    'Asia', 'Europe', 'Africa',
    'North America', 'South America', 'Oceania'
)
group by location,population
order by death_population_ratio desc

-- looking at the dataset of Covid Vaccinations
select * 
from dbo.CovidVaccinations$

 -- Showing maximum total COVID tests conducted per country

 Select location,
       MAX(Cast(total_tests as int)) as max_tests
from dbo.CovidVaccinations$
where continent IS NOT NULL
group by location
order by max_tests DESC

-- Joining CovidDeaths and CovidVaccinations tables on location and date
select *
from dbo.CovidDeaths$ dea
join dbo.CovidVaccinations$ dcv
on dea.location = dcv.location
and dea.date= dcv.date
where dea.continent is not null

-- looking at total population vs total vaccinations per country
select dea.location,max(dea.population) as total_population,max(cast(dcv.total_vaccinations as int)) as total_vaccination
from dbo.CovidDeaths$ dea
join dbo.CovidVaccinations$ dcv
on dea.location = dcv.location
and dea.date = dcv.date
where dea.continent is not null
group by dea.location
order by dea.location

-- showing percentage of people got fully vaccinated per country

select dea.location,max(dea.population) as total_population,max(cast(dcv.people_fully_vaccinated as int)) as fully_vaccinated_people,
(max(cast(dcv.people_fully_vaccinated as int))/max(dea.population))*100 as percentage_vaccinated
from dbo.CovidDeaths$ dea
join dbo.CovidVaccinations$ dcv
on dea.location = dcv.location
and dea.date = dcv.date
where dea.continent is not null
group by dea.location
order by dea.location


-- Calculate rolling COVID vaccination totals and percentage of population vaccinated by country using a CTE

with PopvsVac(continent,location,date,population,new_vaccinations,RollingPeopleVaccinated)
as
(
select dea.continent,dea.location,dea.date,dea.population,dcv.new_vaccinations,
sum(cast(dcv.new_vaccinations as int))  over (partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
from dbo.CovidDeaths$ dea
join dbo.CovidVaccinations$ dcv
on dea.location=dcv.location
and dea.date= dcv.date
where dea.continent is not null
)
select * ,(RollingPeopleVaccinated/population)*100 as percentage_vaccinated_people
from PopvsVac
order by location,date

-- temp table
drop table if exists #PercentagePeopleVaccinated

create table #PercentagePeopleVaccinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
RollingPeopleVaccinated numeric
)

insert into #PercentagePeopleVaccinated
select dea.continent,dea.location,dea.date,dea.population,dcv.new_vaccinations,
sum(cast(dcv.new_vaccinations as int))  over (partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
from dbo.CovidDeaths$ dea
join dbo.CovidVaccinations$ dcv
on dea.location=dcv.location
and dea.date= dcv.date
where dea.continent is not null
select * ,(RollingPeopleVaccinated/population)*100 as percentage_vaccinated_people
from #PercentagePeopleVaccinated
order by location,date

-- creating view to store data for later visualizations

Create View PercentagePeopleVaccinated as
select dea.continent,dea.location,dea.date,dea.population,dcv.new_vaccinations,
sum(cast(dcv.new_vaccinations as int))  over (partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
from dbo.CovidDeaths$ dea
join dbo.CovidVaccinations$ dcv
on dea.location=dcv.location
and dea.date= dcv.date
where dea.continent is not null

select *
from PercentagePeopleVaccinated
order by location,date








































