select*
from CovidDeaths
order by 3,4

select*
from CovidVaccinations
order by 3,4



select location,date,total_cases,new_cases,total_deaths,population
from CovidDeaths
order by  1,2

--looking at total cases vs total Deaths
--shows likelihood of dying if you contract covid in your country
select location,date,total_cases,total_deaths,(total_deaths/total_cases)*100 as deathpercentage
from CovidDeaths
where location like'%states%'
order by 1,2

--looking at total cases vs population
--shows what percentage of population have got covid

select location,date,population,total_cases,(total_cases/population)*100 as percentpopulationinfected
from CovidDeaths
where location like'%states%'
order by 1,2

--looking at countries with highest infection rate compared to pupulation
select location ,population,max(total_cases)as highestinfectioncount,
max((total_cases/population))*100 as percentofpopulationinfected
from CovidDeaths
--where location like '%k%e%n%y%a%'
group by location,population
order by location asc

--showing countries with highest death count per population
select location,max(cast(Total_deaths as int)) as totalDeathcount
from CovidDeaths
where continent is not null
group by location
order by totalDeathcount desc

--lets break things down by continent
select continent ,max(cast(Total_deaths as int)) as totaldeathcount
from CovidDeaths
where continent is  not null
group by continent
order by totaldeathcount desc

--showing coninents with highest death count
select continent ,max(cast(Total_deaths as int)) as totaldeathcount
from CovidDeaths
where continent is  not null
group by continent
order by totaldeathcount desc

--global numbers
select date,sum(new_cases) as Totalnewcases,sum(cast(new_deaths as int)) as Totaldeaths
from CovidDeaths
where continent is not null
group by date
order by 1,2



select*
from  [portfolio project].dbo.CovidDeaths
join   [portfolio project].dbo.CovidVaccinations
 on CovidDeaths.date= CovidVaccinations.date

 --looking at total population vs vaccination
 select dea.continent,dea.location, dea.date, dea.population,vac.new_vaccinations
 ,sum(cast(vac.new_vaccinations as int)) over(partition by dea.location order by dea.location
 ,dea.date) as rollingpeoplevaccinated
 from [portfolio project].dbo.CovidDeaths dea 
  join [portfolio project].dbo.CovidVaccinations vac
    on dea.location=vac.location
	 and dea.date=vac.date
	 where dea.continent is not null
	 order by 2,3
--temp table
drop table if exists #percentpopulationvaccinated
create table #percentpopulationvaccinated
(
continent nvarchar(255),
location nvarchar (255),
Date datetime,
population numeric,
new_vaccinations numeric,
Rollingpeoplevaccinated numeric
)

insert into #percentpopulationvaccinated
select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations
,sum(convert(int,vac.new_vaccinations)) over (partition by dea.location order by dea.location,
dea.date) as rollingpeoplevaccinated
from [portfolio project].dbo.CovidDeaths dea
join [portfolio project].dbo.CovidVaccinations vac
 on dea.location=vac.location
 and dea.date =vac.date
 where dea.continent is not null
 order by 2,3

 select*,(rollingpeoplevaccinated/population)*100
 from #percentpopulationvaccinated

