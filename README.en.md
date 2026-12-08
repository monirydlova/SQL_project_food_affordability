# Food Affordability in Czechia

[Czech version](README.md)

I completed this project as part of the Engeto Data Academy. I used PostgreSQL and DBeaver to analyse how average gross wages and selected food prices changed in Czechia from 2006 to 2018, and what those changes meant for the affordability of bread and milk.

## Key findings

| Research question | Finding |
|---|---|
| [Did wages fall in any industry?](SQL/03_question_1.sql) | Average wages fell year on year at least once in **16 of 19 industries**. |
| [Did bread and milk become more affordable?](SQL/04_question_2.sql) | In 2018, the average gross monthly wage could buy **9.1% more bread** and **19.5% more milk** than in 2006. |
| [Which food prices rose most slowly?](SQL/05_question_3.sql) | Granulated sugar had the lowest average year-on-year price change (**−1.92%**). Among categories with an average price increase, bananas rose most slowly (**+0.81%**). |
| [Did food price growth outpace wage growth by more than 10 percentage points?](SQL/06_question_4.sql) | The largest gap was **6.14 percentage points in 2013**, below the 10-point threshold. |
| [How were GDP changes related to wages and food prices?](SQL/07_question_5.sql) | The highest correlation was between GDP growth and wage growth **in the following year (0.700)**. The corresponding correlation for food prices was **0.054**. |

## Data and approach

I built a primary table combining annual wage and food price data for Czechia, and a secondary table with GDP, Gini coefficients and population data for European countries. I checked for duplicate year–industry–food category combinations and verified that repeated wage and price values were consistent before grouping the data. I used window functions to compare years and SQL views to bring together changes in wages, food prices and GDP.

For the GDP analysis, I used `CORR()` to compare year-on-year GDP changes with changes in wages and food prices in the same year and the following year. The GDP growth rates matched the Czech Statistical Office’s real GDP growth rates for 2007–2018 when rounded to one decimal place. I therefore interpreted them as changes in real GDP. The correlations are based on 12 annual pairs for the same year and 11 for the following year. They describe relationships in this dataset and cannot establish causation. [Czech Statistical Office, Table 04.01](https://csu.gov.cz/docs/107508/092388e7-d4f8-2326-54c7-761e8f9ce8d9/32018121_0401.pdf?version=1.0#page=1)

My affordability estimates use the average gross monthly wage and annual average food prices. The overall food price measure gives equal weight to each included category.

## Running the project

1. Use a PostgreSQL database containing the source tables listed in the [Czech README](README.md).
2. Run the scripts to create the [primary table](SQL/t_monika_rydlova_project_sql_primary_final.sql) and [secondary table](SQL/t_monika_rydlova_project_sql_secondary_final.sql).
3. Run the five research scripts in order. Question 5 uses the view created in question 4.
