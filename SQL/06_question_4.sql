/* 4. výzkumná otázka: Existoval rok, ve kterém růst cen potravin převýšil růst mezd o více než 10 procentních bodů?
 * použila jsem již  vytvořená CTE a doplnila další - kvůli přehlednosti a opakovatelnému využití jsem vytvořila VIEW (pro otázky č. 4 a 5).
 */
	
CREATE OR REPLACE VIEW v_monika_rydlova_annual_price_wage_changes AS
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
	SELECT  
    	tmrpspf."year" ,
    	tmrpspf.avg_monthly_wage
	FROM t_monika_rydlova_project_sql_primary_final tmrpspf
	WHERE tmrpspf.industry_branch_code IS NULL     -- celorepublikové údaje
	GROUP BY tmrpspf."year", tmrpspf.avg_monthly_wage 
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
