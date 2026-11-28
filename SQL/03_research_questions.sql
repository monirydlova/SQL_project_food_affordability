
/* 1. výzkumná otázka: 
 * Rostou mzdy ve všech odvětvích, nebo v některých letech dochází k jejich poklesu?
 */

-- 2 pomocná CTE, abych mohla spočítat meziroční %ní změnu ve mzdách v jednotlivých odvětvích
 

WITH wages AS (
	SELECT DISTINCT 
    		tmrpspf."year" ,
    		tmrpspf.industry_branch_code ,
    		tmrpspf.industry_name ,
    		tmrpspf.avg_monthly_wage
		FROM t_monika_rydlova_project_sql_primary_final tmrpspf
	),
wage_comparison AS (	
	SELECT
		w."year" ,
    		w.industry_branch_code ,
    		w.industry_name ,
    		w.avg_monthly_wage,
    		LAG(w.avg_monthly_wage) OVER (
    			PARTITION BY w.industry_branch_code 
    			ORDER BY w."year") AS previous_year_wage 
		FROM wages w
	)
SELECT 
	wc."year" ,
	wc.industry_branch_code ,
	wc.industry_name ,
	wc.avg_monthly_wage ,
	ROUND(((wc.avg_monthly_wage - wc.previous_year_wage)/wc.previous_year_wage *100)::NUMERIC, 2) 
	AS wage_change_percentage
FROM wage_comparison wc
WHERE wc.avg_monthly_wage < wc.previous_year_wage
ORDER BY wc.industry_branch_code , wc."year" ;


-- průzkum 5-ti největších %ních poklesů

WITH wages AS (
	SELECT DISTINCT 
    		tmrpspf."year" ,
    		tmrpspf.industry_branch_code ,
    		tmrpspf.industry_name ,
    		tmrpspf.avg_monthly_wage
		FROM t_monika_rydlova_project_sql_primary_final tmrpspf
	),
wage_comparison AS (	
	SELECT
		w."year" ,
    		w.industry_branch_code ,
    		w.industry_name ,
    		w.avg_monthly_wage,
    		LAG(w.avg_monthly_wage) OVER (
    			PARTITION BY w.industry_branch_code 
    			ORDER BY w."year") AS previous_year_wage 
		FROM wages w
	)
SELECT 
	wc."year" ,
	wc.industry_branch_code ,
	wc.industry_name ,
	wc.avg_monthly_wage ,
	ROUND(((wc.avg_monthly_wage - wc.previous_year_wage)/wc.previous_year_wage *100)::NUMERIC, 2) 
	AS wage_change_percentage
FROM wage_comparison wc
WHERE wc.avg_monthly_wage < wc.previous_year_wage
ORDER BY wage_change_percentage ASC
LIMIT 5;


/* kolik odvětví zaznamenalo alespoň jeden meziroční pokles za sledované období?
 * 16 z 19 odvětví
 */

WITH wages AS (
	SELECT DISTINCT 
    		tmrpspf."year" ,
    		tmrpspf.industry_branch_code ,
    		tmrpspf.industry_name ,
    		tmrpspf.avg_monthly_wage
		FROM t_monika_rydlova_project_sql_primary_final tmrpspf
	),
wage_comparison AS (	
	SELECT
		w."year" ,
    		w.industry_branch_code ,
    		w.industry_name ,
    		w.avg_monthly_wage,
    		LAG(w.avg_monthly_wage) OVER (
    			PARTITION BY w.industry_branch_code 
    			ORDER BY w."year") AS previous_year_wage 
		FROM wages w
	)
SELECT 
	COUNT(DISTINCT wc.industry_branch_code) AS number_of_branches  -- nepočítá NULL položky
FROM wage_comparison wc
WHERE wc.avg_monthly_wage < wc.previous_year_wage;
	

/* která 3 odvětví pokles meziroční pokles nezaznamenala?
 * S, C, Q
 */

WITH wages AS (
	SELECT DISTINCT 
    		tmrpspf."year" ,
    		tmrpspf.industry_branch_code ,
    		tmrpspf.industry_name ,
    		tmrpspf.avg_monthly_wage
		FROM t_monika_rydlova_project_sql_primary_final tmrpspf
	),
wage_comparison AS (	
	SELECT
		w."year" ,
    		w.industry_branch_code ,
    		w.industry_name ,
    		w.avg_monthly_wage,
    		LAG(w.avg_monthly_wage) OVER (
    			PARTITION BY w.industry_branch_code 
    			ORDER BY w."year") AS previous_year_wage 
		FROM wages w
	)
SELECT 
	wc.industry_branch_code ,
	wc.industry_name
FROM wage_comparison wc
WHERE wc.industry_branch_code NOT IN (
	SELECT 
		wc.industry_branch_code
     FROM wage_comparison wc
    	WHERE wc.avg_monthly_wage < wc.previous_year_wage 
    		AND industry_branch_code IS NOT NULL 
    	)
GROUP BY
	wc.industry_branch_code ,
	wc.industry_name ;
	




/* 2. výzkumná otázka: Kolik litrů mléka a kilogramů chleba je možné koupit za průměrnou mzdu v prvním a posledním srovnatelném období dostupných dat?
 * výběr prvního a posledního srovnatelného období, použití celorepublikových průměrných mezd a ceny mléka a chleba v daném období
 * mléko 114201
 * chléb 111301
 */


SELECT 
	tmrpspf."year" ,
	tmrpspf.category_name ,
	tmrpspf.avg_monthly_wage ,
	tmrpspf.avg_annual_price ,
	ROUND ((tmrpspf.avg_monthly_wage / tmrpspf.avg_annual_price ):: NUMERIC, 2) AS affordable_quantity
FROM t_monika_rydlova_project_sql_primary_final tmrpspf 
WHERE tmrpspf.industry_branch_code IS NULL 
	AND tmrpspf.category_code IN ('114201', '111301')
	AND tmrpspf."year" IN (2006, 2018)
ORDER BY tmrpspf.category_name , tmrpspf."year" ;

	
/* 3. výzkumná otázka: Která kategorie potravin zdražuje nejpomaleji (je u ní nejnižší percentuální meziroční nárůst)?
 * vytvoření 3 pomocných CTE
 */


WITH prices AS (            -- odstranění duplicit
	SELECT DISTINCT 
		tmrpspf."year" ,
		tmrpspf.category_code ,
		tmrpspf.category_name,
		tmrpspf.avg_annual_price 
	FROM t_monika_rydlova_project_sql_primary_final tmrpspf 
	),
price_comparison AS (
	SELECT
		p."year" ,
		p.category_code ,
		p.category_name,
		p.avg_annual_price,		
		LAG(p.avg_annual_price) OVER (
			PARTITION BY p.category_code 
			ORDER BY p."year"
		) AS previous_year_price      -- cena z minulého roku
	FROM prices p  
	),
price_changes AS (
	SELECT 
		pc."year" ,
		pc.category_code,
		pc.category_name,
		(pc.avg_annual_price - pc.previous_year_price)/pc.previous_year_price * 100 AS price_change_pct 
	FROM price_comparison pc           -- %ní změna oproti  minulému roku
	)	
SELECT 
	pch.category_code ,
	pch.category_name ,
	ROUND (AVG(pch.price_change_pct):: NUMERIC, 2) AS avg_price_change_pct,   -- průměrná %ní změna
	COUNT (pch.price_change_pct) AS comparison_count                          --zjištění zda kompletních 12 let
FROM price_changes pch
GROUP BY pch.category_code , pch.category_name 
ORDER BY avg_price_change_pct ;


/* 4. výzkumná otázka: Existoval rok, ve kterém růst cen potravin převýšil růst mezd o více než 10 procentních bodů?
 * použila jsem již  vytvořená CTE a doplnila další - kvůli přehlednosti a opakovatelnému využití jsem vytvořila VIEW (pro otázky č. 4 a 5).
 */
	
CREATE OR REPLACE VIEW v_monika_rydlova_annual_price_wage_changes AS
WITH prices AS (            
	SELECT DISTINCT 
		tmrpspf."year" ,
		tmrpspf.category_code ,
		tmrpspf.category_name,
		tmrpspf.avg_annual_price 
	FROM t_monika_rydlova_project_sql_primary_final tmrpspf 
	),
price_comparison AS (
	SELECT
		p."year" ,
		p.category_code ,
		p.category_name,
		p.avg_annual_price,		
		LAG(p.avg_annual_price) OVER (
			PARTITION BY p.category_code 
			ORDER BY p."year"
		) AS previous_year_price     
	FROM prices p  
	),
price_changes AS (
	SELECT 
		pc."year" ,
		pc.category_code,
		pc.category_name,
		(pc.avg_annual_price - pc.previous_year_price)/pc.previous_year_price * 100 AS price_change_pct 
	FROM price_comparison pc           
	),	
annual_price_changes AS (
	SELECT 
		pch."year",
		AVG(pch.price_change_pct) AS avg_price_change_pct   
	FROM price_changes pch
	GROUP BY pch."year" 
	),
wages AS (
	SELECT DISTINCT 
    		tmrpspf."year" ,
    		tmrpspf.avg_monthly_wage
	FROM t_monika_rydlova_project_sql_primary_final tmrpspf
	WHERE tmrpspf.industry_branch_code IS NULL     -- celorepublikové údaje
	),
wage_comparison AS (	
	SELECT
		w."year",     	
    		w.avg_monthly_wage,
    		LAG(w.avg_monthly_wage) OVER (ORDER BY w."year") AS previous_year_wage 
	FROM wages w
	),
wage_changes AS (
	SELECT
		wc."year" ,
		(wc.avg_monthly_wage - wc.previous_year_wage)/wc.previous_year_wage  * 100 AS wage_change_pct 
	FROM wage_comparison wc 
	)	
SELECT
	apc."year",
	apc.avg_price_change_pct,
	wch.wage_change_pct
FROM annual_price_changes apc
JOIN wage_changes wch ON apc."year" = wch."year";

	
SELECT 
	vmrapwc."year" ,
	ROUND(vmrapwc.avg_price_change_pct:: NUMERIC, 2) AS avg_price_change_pct,
	ROUND(vmrapwc.wage_change_pct:: NUMERIC, 2) AS wage_change_pct,
	ROUND((vmrapwc.avg_price_change_pct - vmrapwc.wage_change_pct):: NUMERIC, 2) AS difference_pp
FROM v_monika_rydlova_annual_price_wage_changes vmrapwc 
WHERE vmrapwc.avg_price_change_pct IS NOT NULL  -- nechci tam rok 2006 s null hodnotami
	AND vmrapwc.wage_change_pct IS NOT NULL 
ORDER BY difference_pp DESC;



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



	