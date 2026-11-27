/* ot. č. 2: Kolik litrů mléka a kilogramů chleba je možné koupit za průměrnou mzdu v prvním 
 * a posledním srovnatelném období dostupných dat?
 * výběr prvního a posledního srovnatelného období, použití celorepublikových   * průměrných mezd a 
 * ceny mléka a chleba v daném období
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

	
/* ot. č. 3: Která kategorie potravin zdražuje nejpomaleji (je u ní nejnižší percentuální meziroční nárůst)?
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
	COUNT (pch.price_change_pct) AS comparison_count  --zjištění zda kompletních 12 let
FROM price_changes pch
GROUP BY pch.category_code , pch.category_name 
ORDER BY avg_price_change_pct ;


	
	