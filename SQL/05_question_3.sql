/* 3. výzkumná otázka: Která kategorie potravin zdražuje nejpomaleji (je u ní nejnižší percentuální meziroční nárůst)?
 */

-- validace dat: stejná roční cena jedné potraviny u  všech odvětví (výsledek = prázdná tab)
SELECT
    tmrpspf."year" ,
    tmrpspf.category_code
FROM t_monika_rydlova_project_sql_primary_final tmrpspf
GROUP BY
	tmrpspf."year",
    tmrpspf.category_code
HAVING MIN(tmrpspf.avg_annual_price) <> MAX(tmrpspf.avg_annual_price )
    OR COUNT(tmrpspf.avg_annual_price) <> COUNT(*);

-- vytvoření 3 pomocných CTE

WITH prices AS (            
	SELECT
    	tmrpspf."year" ,
    	tmrpspf.category_code,
    	tmrpspf.category_name ,
    	tmrpspf.avg_annual_price 
	FROM t_monika_rydlova_project_sql_primary_final tmrpspf
	GROUP BY
		tmrpspf."year",
    	tmrpspf.category_code,
    	tmrpspf.category_name,
    	tmrpspf.avg_annual_price 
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
