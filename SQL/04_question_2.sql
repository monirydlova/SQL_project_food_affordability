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
