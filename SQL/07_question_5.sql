/* 5. výzkumná otázka: Má výška HDP vliv na změny ve mzdách a cenách potravin? Pokud HDP vzroste výrazněji v jednom roce, projeví se to na cenách potravin či mzdách ve stejném nebo následujícím roce?
 * využití dalšího view pro přehlednost a efektivitu
 */


CREATE OR REPLACE VIEW v_monika_rydlova_annual_economic_changes AS
WITH gdp_cz AS (
	SELECT
		tmrpssf."year",
		tmrpssf.gdp 		
	FROM t_monika_rydlova_project_sql_secondary_final tmrpssf
	WHERE tmrpssf.country = 'Czech Republic'
	),
gdp_comparison AS (
	SELECT
		gcz."year",
		gcz.gdp ,
		LAG(gcz.gdp) OVER (
			ORDER BY gcz."year") AS previous_year_gdp   -- meziroční srovnání CZ HDP
	FROM gdp_cz gcz 
	),
gdp_changes AS (
	SELECT 
		gcom."year" ,			                        -- meziroční %ní změna CZ HDP
		(gcom.gdp - gcom.previous_year_gdp)/ gcom.previous_year_gdp * 100 AS gdp_change_pct 
	FROM gdp_comparison gcom
	)
SELECT
	gdpch.year,
	gdpch.gdp_change_pct,
	v.avg_price_change_pct,
	v.wage_change_pct
FROM gdp_changes gdpch
JOIN v_monika_rydlova_annual_price_wage_changes v ON gdpch."year" = v."year";


/* doplnění meziročních změn mezd a cen v následujícím roce
 * ve 3 letech (2007, 2015, 2017) HDP rostlo nad 5 %, to z dostupných dat považuji za výraznější růst
 * mzdy ve všech 3 případech rostly a jejich růst v následujícím roce ještě zrychlil
 * u cen potravin nevidím jednoznačnou souvislost
 */

SELECT 
	*,
	LEAD(avg_price_change_pct) OVER (
		ORDER BY vech."year" ) AS next_year_price_change_pct,
	LEAD(wage_change_pct) OVER (
		ORDER BY vech."year" ) AS next_year_wage_change_pct	
FROM v_monika_rydlova_annual_economic_changes vech
ORDER BY vech."year" ;


--doplnění korelace se změnou mezd a cen ve stejném i následujícím roce

WITH annual_changes AS (
    SELECT
        gdp_change_pct,
        wage_change_pct,
        avg_price_change_pct,
        LEAD(wage_change_pct) OVER (ORDER BY "year") AS next_year_wage_change_pct,
        LEAD(avg_price_change_pct) OVER (ORDER BY "year") AS next_year_price_change_pct
    FROM v_monika_rydlova_annual_economic_changes
)
SELECT
    CORR(gdp_change_pct, wage_change_pct) AS corr_wages_same_year,
    CORR(gdp_change_pct, avg_price_change_pct) AS corr_prices_same_year,
    CORR(gdp_change_pct, next_year_wage_change_pct) AS corr_wages_next_year,
    CORR(gdp_change_pct, next_year_price_change_pct) AS corr_prices_next_year
FROM annual_changes;
