# SQL projekt – Dostupnost základních potravin v České republice

[English version](README.en.md)

## 1. Cíl projektu

Projekt jsem zpracovala na základě zadání v rámci kurzu Datová akademie (Engeto).

Cílem projektu bylo připravit spolehlivé datové podklady pro analýzu vývoje průměrných mezd a cen vybraných potravin v České republice a vyhodnotit změny jejich dostupnosti v čase.

Pomocí připravených dat jsem odpověděla na pět výzkumných otázek:

1. Rostou mzdy ve všech odvětvích, nebo v některých dochází k jejich poklesu?
2. Kolik litrů mléka a kilogramů chleba bylo možné koupit za průměrnou mzdu v prvním a posledním srovnatelném období?
3. Která kategorie potravin vykazuje nejnižší průměrný meziroční procentuální růst cen?
4. Existoval rok, ve kterém růst cen potravin převýšil růst mezd o více než 10 procentních bodů?
5. Existuje souvislost mezi vývojem HDP a změnami mezd a cen potravin ve stejném nebo následujícím roce?

Pro zpracování projektu jsem vytvořila dvě databázové tabulky: primární tabulku s údaji o mzdách a cenách potravin v ČR a sekundární tabulku s ekonomickými ukazateli evropských států.

## 2. Použité datové zdroje

Při zpracování projektu jsem využila následující databázové tabulky:

**Data o mzdách:**
- `czechia_payroll` – údaje o mzdách v jednotlivých odvětvích.
- `czechia_payroll_value_type` – číselník typů hodnot.
- `czechia_payroll_calculation` – číselník způsobů výpočtu.
- `czechia_payroll_unit` – číselník jednotek.
- `czechia_payroll_industry_branch` – číselník odvětví.

**Data o cenách potravin:**
- `czechia_price` – cenová pozorování vybraných potravin.
- `czechia_price_category` – číselník potravinových kategorií.
- `czechia_region` – číselník krajů České republiky.

**Doplňující ekonomická data:**
- `countries` – informace o jednotlivých státech.
- `economies` – ekonomické ukazatele, například HDP, GINI koeficient a populace.

Primární údaje o mzdách a cenách potravin pocházejí z Portálu otevřených dat České republiky.

Původní zdrojové tabulky jsem nijak neupravovala. Všechny transformace a výpočty jsem prováděla pomocí SQL dotazů, nových tabulek a databázových pohledů.

## 3. Průzkum a kontrola vstupních dat

Před vytvořením výsledných tabulek jsem prozkoumala strukturu a obsah zdrojových dat.

Zaměřila jsem se zejména na:
- dostupná časová období,
- význam jednotlivých sloupců a číselníků,
- výskyt chybějících hodnot,
- četnost a úplnost cenových pozorování,
- regionální členění cenových údajů,
- sezónnost vybraných potravin.

### 3.1 Mzdová data – `czechia_payroll`

Tabulka obsahuje údaje od prvního čtvrtletí roku 2000 do druhého čtvrtletí roku 2021, členěné podle roku, čtvrtletí, odvětví a dalších parametrů.

Při průzkumu jsem zjistila, že tabulka obsahuje dva typy hodnot:

| Kód | Význam |
|---|---|
| 316 | Průměrný počet zaměstnanců |
| 5958 | Průměrná hrubá mzda |

Ve sloupci `value` jsem našla **3 096 chybějících hodnot (NULL)**. Tyto hodnoty se vyskytují pouze u typu 316.

U hodnot odpovídajících průměrné hrubé mzdě (`value_type_code = 5958`) jsem nezjistila chybějící hodnoty.

Tabulka dále rozlišuje:
- jednotky měření (Kč a tisíce osob),
- způsob výpočtu (fyzický a přepočtený počet zaměstnanců),
- jednotlivá odvětví.

**Rozhodnutí pro další zpracování:**

Pro analýzu jsem použila údaje o průměrné hrubé mzdě (`value_type_code = 5958`) a přepočtený způsob výpočtu na plný úvazek (`calculation_code = 200`). Ten jsem zvolila proto, aby bylo možné lépe porovnávat mzdy mezi odvětvími bez zkreslení způsobeného rozdílnými pracovními úvazky.

Ověřila jsem, že pro období 2006–2018 jsou dostupná všechna čtyři čtvrtletí a u vybraných mzdových údajů nechybí hodnoty.

Průměrnou měsíční mzdu za jednotlivé roky jsem vypočítala jako aritmetický průměr čtyř čtvrtletních hodnot.

### 3.2 Cenová data – `czechia_price`

Tabulka obsahuje údaje o cenách vybraných potravin za období **2006–2018**.

Nejstarší dostupné cenové období začíná 2. 1. 2006, poslední končí 16. 12. 2018.

Ve sloupci `value` jsem nezjistila chybějící hodnoty.

Datová sada obsahuje celkem 27 kategorií potravin, jejichž dostupnost se v jednotlivých letech mírně liší.

#### Četnost cenových pozorování

Při průzkumu jsem zjistila výrazné změny v počtu cenových období.

| Rok | Počet cenových záznamů | Počet různých cenových období |
|---|---:|---:|
| 2006 | 18 795 | 50 |
| 2007 | 18 042 | 48 |
| 2008 | 17 277 | 46 |
| 2009 | 9 030 | 24 |
| 2010 | 8 265 | 22 |
| 2011 | 4 515 | 12 |
| 2012 | 4 515 | 12 |
| 2013 | 4 515 | 12 |
| 2014 | 4 515 | 12 |
| 2015 | 4 695 | 12 |
| 2016 | 4 695 | 12 |
| 2017 | 4 695 | 12 |
| 2018 | 4 695 | 12 |

Z výsledků vyplývá, že četnost dostupných cenových pozorování se postupně snižovala:

- **2006–2008:** přibližně týdenní sledování.
- **2009–2010:** přibližně dvoutýdenní sledování.
- **2011–2018:** měsíční sledování.

Od roku 2011 obsahuje každý rok 12 různých počátečních dat cenových období.

Rok 2018 má stejné počty cenových záznamů i období jako roky 2015–2017. Nenašla jsem proto důvod jej z analýzy vyřadit.

Rozdílnou četnost pozorování jsem zahrnula mezi metodická omezení projektu.

### 3.3 Regionální a celorepublikové ceny

Sloupec `region_code` obsahuje kódy jednotlivých krajů a hodnoty `NULL`.

Pro ověření významu těchto hodnot jsem porovnala počty cenových záznamů, období a kategorií u obou skupin.

Zjistila jsem, že:
- obě skupiny mají shodné počty cenových období,
- obě skupiny obsahují stejný počet potravinových kategorií v jednotlivých letech,
- na jeden záznam bez uvedeného regionu připadá 14 regionálních záznamů.

Například v roce 2018:

| Ukazatel | Bez uvedeného regionu | Regionální údaje |
|---|---:|---:|
| Počet záznamů | 313 | 4 382 |
| Počet cenových období | 12 | 12 |
| Počet kategorií | 27 | 27 |

Poměr regionálních a neregionálních záznamů odpovídá počtu 14 krajů České republiky.

Oficiální zdroj ČSÚ rozlišuje celorepublikové a krajské údaje.

Na základě těchto zjištění předpokládám, že záznamy s `region_code IS NULL` představují celorepublikové ceny.

Tento předpoklad jsem nemohla přímo potvrdit z dokumentace transformace původních dat do výukové databáze.

**Pro další analýzu jsem použila záznamy s `region_code IS NULL`.**

### 3.4 Dostupnost potravinových kategorií

V letech 2006–2014 obsahují data 26 kategorií potravin.

Od roku 2015 je dostupných 27 kategorií.

Při kontrole úplnosti cenových údajů za rok 2018 jsem zjistila:

- 26 kategorií obsahuje 12 cenových období.
- Jedna kategorie obsahuje pouze jedno cenové období.

Touto kategorií je **Kapr živý** (`category_code = 2000001`).

#### Sezónnost ceny kapra

Podrobnějším průzkumem jsem zjistila, že kapr je sledován ve všech letech 2006–2018, avšak pouze v listopadu a prosinci.

Četnost měření se během sledovaného období měnila.

Od roku 2010 obsahují data jedno prosincové cenové měření ročně.

V roce 2009 byla zaznamenána:
- listopadová cena 82,85 Kč/kg,
- prosincová cena 81,14 Kč/kg.

Rozdíl činil 1,71 Kč/kg, tedy přibližně 2,1 % vzhledem k listopadové ceně.

Tato kontrola mi potvrdila sezónní charakter cenových pozorování kapra.

**Rozhodnutí pro další analýzu:**

Kategorii Kapr živý jsem v analýze ponechala, protože její ceny jsou dostupné ve všech sledovaných letech.

Při interpretaci výsledků je ale potřeba zohlednit, že její roční cena vychází z omezeného počtu sezónních pozorování.

### 3.5 Společné období cen a mezd

Porovnáním dostupných roků obou datových sad jsem zjistila:

| Datová sada | Dostupné období |
|---|---|
| Mzdy | 2000–2021 |
| Ceny potravin | 2006–2018 |
| **Společné období** | **2006–2018** |

Pro vytvoření primární výsledné tabulky jsem zvolila období **2006–2018**.

Toto období umožňuje porovnávat vývoj průměrných mezd a cen potravin za stejné kalendářní roky.

## 4. Příprava dat pro analýzu

Pro další analýzu jsem vytvořila dvě výsledné databázové tabulky za období 2006–2018.

### 4.1 Primární tabulka – mzdy a ceny potravin

**Tabulka:** `t_monika_rydlova_project_sql_primary_final`

Pro vytvoření primární tabulky jsem nejprve samostatně připravila roční údaje o mzdách a cenách potravin za období 2006–2018.

U mezd jsem pro jednotlivá odvětví vypočítala průměrnou měsíční hrubou mzdu za rok ze čtyř čtvrtletních hodnot. Ponechala jsem také souhrnné mzdy za všechna odvětví, které jsou ve zdrojových datech označené `industry_branch_code IS NULL`. Význam těchto záznamů jsem ověřila porovnáním mzdových údajů za rok 2018 s údaji ČSÚ.

U potravin jsem vypočítala průměrnou roční cenu jednotlivých kategorií z dostupných cenových pozorování.

Obě datové sady jsem připravila pomocí CTE (`wages` a `prices`) a poté propojila podle společného roku.

Zkontrolovala jsem také propojení s číselníky odvětví a potravin. Ke všem vyplněným kódům jsem našla odpovídající názvy.

**Struktura výsledné tabulky:**

| Sloupec | Význam |
|---|---|
| `year` | Kalendářní rok |
| `industry_branch_code` | Kód odvětví |
| `industry_name` | Název odvětví |
| `avg_monthly_wage` | Průměrná měsíční hrubá mzda za daný rok v Kč |
| `category_code` | Kód potravinové kategorie |
| `category_name` | Název potravinové kategorie |
| `avg_annual_price` | Průměrná roční cena potraviny v Kč za danou jednotku |

Každý řádek představuje kombinaci roku, odvětví (nebo souhrnu za celou ČR) a potravinové kategorie. Mzdy se proto opakují pro jednotlivé potraviny a ceny pro jednotlivá odvětví. Při tvorbě SQL dotazů jsem s tím počítala, aby opakující se údaje nezkreslovaly výsledky.

Hodnoty `NULL` ve sloupcích `industry_branch_code` a `industry_name` u souhrnných mezd označují údaje za celou ČR, ne chybějící mzdy.

**Výsledná tabulka obsahuje 6 840 záznamů** a slouží jako podklad pro analýzu vývoje mezd, cen a dostupnosti potravin v ČR.

### 4.2 Sekundární tabulka – ekonomické údaje evropských států

**Tabulka:** `t_monika_rydlova_project_sql_secondary_final`

Pro vytvoření sekundární tabulky jsem použila údaje z tabulek `economies` a `countries` za období 2006–2018.

Nejdříve jsem ověřila možnost propojení obou tabulek podle názvu země. Zjistila jsem, že 68 unikátních názvů z `economies` nemá odpovídající záznam v `countries`. Jedná se především o souhrnné geografické a ekonomické oblasti, ale také o některé státy a území.

Pro výslednou tabulku jsem proto použila `INNER JOIN` a vybrala pouze evropské státy podle sloupce `continent`.

Získala jsem **45 evropských států**, u kterých jsem ověřila úplnost časového pokrytí a duplicitní záznamy. Každý stát má záznam za všech 13 let a žádná kombinace státu a roku se neopakuje.

**Struktura výsledné tabulky:**

| Sloupec | Význam |
|---|---|
| `country` | Název státu |
| `year` | Kalendářní rok |
| `gdp` | Hrubý domácí produkt |
| `gini` | GINI koeficient |
| `population` | Počet obyvatel |

Při kontrole chybějících hodnot jsem zjistila:

| Ukazatel | Chybějící záznamy |
|---|---:|
| HDP | 37 |
| GINI koeficient | 124 |
| Populace | 0 |

Chybějící hodnoty jsem ponechala jako `NULL` a nenahrazovala je odhady.

Údaje o HDP České republiky, které jsem využila v páté výzkumné otázce, jsou kompletní.

**Výsledná tabulka obsahuje 585 záznamů** (45 států × 13 let) a zahrnuje HDP, GINI koeficient a počet obyvatel jednotlivých států.

### 4.3 Metodická omezení

Při interpretaci výsledků je potřeba zohlednit několik omezení vstupních dat a zvolené metodiky:

- **Mzdy:** Pracovala jsem s průměrnými hrubými mzdami, ne s čistými příjmy. Výsledky dostupnosti potravin proto představují orientační srovnání.
- **Výpočet průměrné mzdy:** Průměrnou měsíční mzdu za jednotlivé roky jsem vypočítala jako prostý aritmetický průměr čtyř čtvrtletních hodnot bez zohlednění počtu zaměstnanců.
- **Ceny potravin:** Četnost cenových pozorování se během sledovaného období měnila. Roční průměry tak vycházejí z různého počtu měření.
- **Sezónnost:** U kapra jsou dostupná pouze listopadová a prosincová měření, což může ovlivnit meziroční porovnání.
- **Potravinové kategorie:** Od roku 2015 přibyla jedna kategorie. Od roku 2016 proto do výpočtu průměrných meziročních změn cen vstupuje o jednu kategorii více.
- **Porovnání cen potravin:** Všechny zahrnuté kategorie mají při výpočtu stejnou váhu. Výsledky proto nepředstavují oficiální míru inflace.
- **Celorepublikové ceny:** Použila jsem záznamy s `region_code IS NULL`, u kterých na základě průzkumu předpokládám, že představují ceny za celou ČR.
- **Ekonomické údaje:** Některé hodnoty HDP a GINI koeficientu chybí. V sekundární tabulce jsem je ponechala jako `NULL`.

## 5. SQL skripty v repozitáři

Projekt jsem zpracovala v jazyce SQL v databázovém systému PostgreSQL s využitím nástroje DBeaver.

Všechny SQL skripty jsem uložila do složky `SQL`. Kromě finálních dotazů jsem ponechala také průběžné kontroly a poznámky, které dokumentují můj postup při práci s daty.

| Soubor | Obsah |
|---|---|
| [00_data_exploration.sql](SQL/00_data_exploration.sql) | Průzkum zdrojových dat a kontrola jejich úplnosti |
| [01_data_payrol_price.sql](SQL/01_data_payrol_price.sql) | Příprava a propojení údajů o mzdách a cenách potravin |
| [02_data_countries_economies.sql](SQL/02_data_countries_economies.sql) | Průzkum ekonomických údajů evropských států |
| [t_monika_rydlova_project_sql_primary_final.sql](SQL/t_monika_rydlova_project_sql_primary_final.sql) | Vytvoření primární tabulky |
| [t_monika_rydlova_project_sql_secondary_final.sql](SQL/t_monika_rydlova_project_sql_secondary_final.sql) | Vytvoření sekundární tabulky |
| [03_question_1.sql](SQL/03_question_1.sql) | Vývoj mezd v jednotlivých odvětvích |
| [04_question_2.sql](SQL/04_question_2.sql) | Dostupnost mléka a chleba |
| [05_question_3.sql](SQL/05_question_3.sql) | Vývoj cen jednotlivých kategorií potravin |
| [06_question_4.sql](SQL/06_question_4.sql) | Porovnání růstu cen a mezd |
| [07_question_5.sql](SQL/07_question_5.sql) | Souvislost vývoje HDP, mezd a cen potravin |

### Postup spuštění projektu

Pro spuštění projektu je potřeba mít k dispozici zdrojové tabulky uvedené v kapitole 2.

1. Vytvořit primární tabulku pomocí příslušného skriptu.
2. Vytvořit sekundární tabulku pomocí příslušného skriptu.
3. Spustit skripty s výzkumnými otázkami od `03_question_1.sql` po `07_question_5.sql`. Skript k otázce 4 spusť před skriptem k otázce 5, který využívá pohled vytvořený v otázce 4.

Skripty pro vytvoření tabulek jsou určené k jejich prvnímu vytvoření v databázi. První tři skripty dokumentují průzkum a přípravu dat a pro získání finálních výsledků je není potřeba spouštět.

## 6. Výzkumné otázky a výsledky

Ke každé výzkumné otázce jsem připravila samostatný SQL skript. Odkazy jsou v přehledu skriptů výše.

### 6.1 Rostou mzdy ve všech odvětvích, nebo v některých letech dochází k jejich poklesu?

**Postup:** Nejprve jsem ověřila, že se v primární tabulce neopakuje žádná kombinace roku, odvětví a potravinové kategorie. Dále jsem ověřila, že je průměrná měsíční mzda pro každý rok a odvětví vyplněná a má stejnou hodnotu u všech potravinových kategorií. Opakované mzdové údaje jsem sloučila pomocí `GROUP BY`. Pomocí funkce `LAG()` jsem pro každé odvětví zjistila mzdu předchozího roku a vypočítala meziroční procentuální změnu. Poté jsem zjistila, ve kterých odvětvích mzdy klesaly a ve kterých ne.

**Výsledky za období 2006–2018:**

- Alespoň jeden meziroční pokles průměrné mzdy zaznamenalo **16 z 19 odvětví (84,2 %)**.
- Ve **3 odvětvích** nebyl zaznamenán žádný meziroční pokles: **zpracovatelský průmysl (C)**, **zdravotní a sociální péče (Q)** a **ostatní činnosti (S)**.
- Nejvýraznější meziroční poklesy se soustředily do roku **2013**.

**Pět největších jednotlivých meziročních poklesů:**

| Odvětví | Rok | Meziroční změna mzdy |
|---|---:|---:|
| Peněžnictví a pojišťovnictví | 2013 | −8,83 % |
| Výroba a rozvod elektřiny, plynu, tepla a klimatizovaného vzduchu | 2013 | −4,44 % |
| Těžba a dobývání | 2013 | −3,24 % |
| Těžba a dobývání | 2009 | −3,12 % |
| Profesní, vědecké a technické činnosti | 2013 | −3,02 % |

**Interpretace roku 2013:** Vzhledem k tomu, že se největší meziroční poklesy mezd soustředily do roku 2013, zajímalo mě, co mohlo tento vývoj ovlivnit.

Podle Českého statistického úřadu byl meziroční vývoj průměrných mezd v roce 2013 ovlivněn mimo jiné tím, že některé podniky vyplatily mimořádné manažerské odměny předčasně ve 4. čtvrtletí 2012 v očekávání zavedení solidárního zvýšení daně. Toto 7% solidární zvýšení daně z příjmů nad stanovenou hranici skutečně začalo platit od 1. ledna 2013. Přesun odměn zvýšil průměrné mzdy v roce 2012, což mohlo přispět k jejich meziročnímu poklesu v roce 2013. Tím ale nelze automaticky vysvětlit všechny poklesy mezd v jednotlivých odvětvích.

Zdroj k interpretaci: [Český statistický úřad – Komu se přidalo a komu zase ubralo](https://statistikaamy.csu.gov.cz/komu-se-pridalo-a-komu-zase-ubralo).

**Závěr:** Zjistila jsem, že průměrné mzdy nerostly ve všech odvětvích nepřetržitě. Ve většině odvětví došlo během sledovaného období alespoň jednou k meziročnímu poklesu. Výsledky zachycují vývoj ročních průměrných hrubých mezd, ne vývoj mezd jednotlivých zaměstnanců nebo jednotlivých čtvrtletí.


### 6.2 Kolik litrů mléka a kilogramů chleba bylo možné koupit za průměrnou mzdu v prvním a posledním srovnatelném období?

**Postup:** Z primární tabulky jsem vybrala údaje za první a poslední rok společného období (2006 a 2018) pro kategorie Mléko polotučné pasterované a Chléb konzumní kmínový. Pro výpočet jsem použila celorepublikovou průměrnou hrubou měsíční mzdu (`industry_branch_code IS NULL`). Dostupné množství jednotlivých potravin jsem vypočítala jako podíl průměrné měsíční mzdy a průměrné roční ceny dané potraviny.

**Výsledky za roky 2006 a 2018:**

| Ukazatel | 2006 | 2018 |
|---|---:|---:|
| Průměrná měsíční mzda (Kč) | 19 536 | 32 043 |
| Průměrná cena chleba (Kč/kg) | 16,12 | 24,24 |
| Průměrná cena mléka (Kč/l) | 14,44 | 19,82 |
| Dostupné množství chleba (kg) | 1 211,66 | 1 322,00 |
| Dostupné množství mléka (l) | 1 353,10 | 1 616,77 |

- Průměrná měsíční mzda vzrostla přibližně o 64 %.
- V roce 2018 bylo možné za průměrnou měsíční mzdu koupit o **9,11 % více chleba**, tedy přibližně o 110 kg více než v roce 2006.
- U mléka se dostupné množství zvýšilo o **19,49 %**, tedy přibližně o 264 litrů.
- Průměrná mzda rostla rychleji než ceny obou sledovaných potravin.

**Závěr:** Dostupnost obou sledovaných potravin se mezi lety 2006 a 2018 zvýšila, přičemž výraznější zlepšení jsem zaznamenala u mléka. Výsledky ukazují, kolik potravin by si člověk teoreticky mohl koupit za jednu průměrnou hrubou měsíční mzdu. Nezohledňují zdanění příjmů ani ostatní životní náklady.


### 6.3 Která kategorie potravin vykazuje nejnižší průměrný meziroční procentuální růst cen?

**Postup:** Nejprve jsem ověřila, že je průměrná roční cena pro každý rok a potravinovou kategorii vyplněná a má stejnou hodnotu napříč odvětvími. Řádky se stejnou roční cenou jsem poté sloučila pomocí `GROUP BY`. Pomocí funkce `LAG()` jsem pro každou kategorii zjistila cenu předchozího roku a vypočítala meziroční procentuální změnu. Poté jsem pro jednotlivé kategorie vypočítala aritmetický průměr meziročních procentuálních změn a výsledky seřadila vzestupně. Současně jsem ověřila počet dostupných meziročních srovnání.

**Výsledky za období 2006–2018:**

- Ze 27 kategorií potravin zaznamenaly **2 kategorie zápornou** průměrnou meziroční změnu ceny.
- U zbývajících 25 kategorií byla průměrná meziroční změna ceny kladná.
- Nejnižší průměrnou meziroční změnu ceny zaznamenal **cukr krystalový (−1,92 %)**.
- Z kategorií s kladným průměrným růstem ceny zdražovaly nejpomaleji **banány žluté (+0,81 %)**.

**Pět kategorií s nejnižší průměrnou meziroční změnou ceny:**

| Kategorie potravin | Průměrná meziroční změna ceny |
|---|---:|
| Cukr krystalový | −1,92 % |
| Rajská jablka červená kulatá | −0,74 % |
| Banány žluté | +0,81 % |
| Vepřová pečeně s kostí | +0,99 % |
| Přírodní minerální voda uhličitá | +1,03 % |

Naopak nejvyšší průměrný meziroční růst ceny zaznamenaly papriky (+7,29 %) a máslo (+6,67 %).

**Metodické omezení:** U 26 kategorií bylo k dispozici všech 12 meziročních srovnání. Výjimkou byla kategorie Jakostní víno bílé, u které byla dostupná pouze tři meziroční srovnání. Výsledek této kategorie proto vychází z kratšího období než u ostatních potravin. U kategorie Kapr živý je rovněž nutné zohlednit sezónní charakter cenových pozorování.

**Závěr:** Nejnižší průměrnou meziroční procentuální změnu ceny zaznamenal cukr krystalový, jehož cena v průměru klesala. Pokud posuzujeme pouze kategorie s kladným průměrným růstem ceny, nejpomaleji zdražovaly banány žluté.


### 6.4 Existoval rok, ve kterém růst cen potravin převýšil růst mezd o více než 10 procentních bodů?

**Postup:** Hranici 10 % uvedenou v zadání jsem interpretovala jako rozdíl 10 procentních bodů mezi meziroční změnou cen potravin a meziroční změnou mezd.

Z primární tabulky jsem získala jedinečné údaje o průměrných ročních cenách jednotlivých potravin a celorepublikových průměrných hrubých měsíčních mzdách. Pomocí funkce `LAG()` jsem vypočítala meziroční procentuální změny cen a mezd.

Pro každý rok jsem poté vypočítala aritmetický průměr meziročních procentuálních změn cen jednotlivých potravinových kategorií. Výsledky jsem propojila s meziročními změnami mezd podle roku a vypočítala jejich rozdíl v procentních bodech. Pro další využití těchto údajů jsem vytvořila databázový pohled `v_monika_rydlova_annual_price_wage_changes`.

**Výsledky za období 2007–2018:**

- V 6 letech rostly ceny potravin rychleji než mzdy.
- V 6 letech byl vývoj mezd příznivější než vývoj cen potravin.
- Nejvyšší rozdíl ve prospěch růstu cen jsem zaznamenala v roce 2013 (+6,14 p. b.).
- Nejvyšší rozdíl ve prospěch vývoje mezd jsem zaznamenala v roce 2009 (−9,94 p. b.).

**Tři roky s nejvyšším rozdílem ve prospěch růstu cen:**

| Rok | Průměrná změna cen (%) | Změna mezd (%) | Rozdíl (p. b.) |
|---|---:|---:|---:|
| 2013 | 6,01 | −0,13 | 6,14 |
| 2012 | 7,47 | 2,50 | 4,97 |
| 2011 | 4,84 | 2,49 | 2,35 |

**Metodické omezení:** Všechny potravinové kategorie mají při výpočtu stejnou váhu bez ohledu na jejich zastoupení ve spotřebním koši domácností. Výsledky proto nepředstavují oficiální míru inflace. Rok 2006 jsem do meziročního srovnání nezahrnula, protože údaje za předchozí rok nejsou k dispozici.

**Závěr:** Ve sledovaném období jsem nenašla žádný rok, ve kterém by průměrný meziroční růst cen potravin převýšil růst mezd o více než 10 procentních bodů. Nejvíce se této hranici přiblížil rok 2013, kdy současně došlo k růstu cen potravin a poklesu průměrné mzdy.

### 6.5 Existuje souvislost mezi vývojem HDP a změnami mezd a cen potravin ve stejném nebo následujícím roce?

**Postup:** Ze sekundární tabulky jsem vybrala údaje o HDP České republiky a pomocí funkce `LAG()` vypočítala meziroční procentuální změny. Ty jsem podle roku propojila s meziročními změnami celorepublikové průměrné hrubé mzdy a cen potravin z předchozí otázky. Pomocí funkce `LEAD()` jsem doplnila změny mezd a cen v následujícím roce.

Meziroční změny HDP vypočtené z `economies.gdp` se za roky 2007–2018 po zaokrouhlení na jedno desetinné místo shodují s růstem HDP ve stálých cenách podle ČSÚ. V analýze je proto interpretuji jako změny reálného HDP. [ČSÚ – Základní ukazatele národního hospodářství v České republice, tabulka 04.01](https://csu.gov.cz/docs/107508/092388e7-d4f8-2326-54c7-761e8f9ce8d9/32018121_0401.pdf?version=1.0#page=1)

Pomocí funkce `CORR()` jsem zjišťovala, jak spolu souvisejí meziroční změny HDP a změny mezd a cen potravin ve stejném i následujícím roce. Pro stejný rok jsem použila 12 dvojic hodnot a pro následující rok 11 dvojic.

**Výsledky:**

| Meziroční změna porovnávaná se změnou HDP | Stejný rok | Následující rok |
|---|---:|---:|
| Průměrná hrubá mzda | 0,486 | 0,700 |
| Ceny potravin | 0,425 | 0,054 |

Nejvyšší kladnou korelaci jsem zjistila mezi změnou HDP a změnou mezd v následujícím roce (0,700). U cen potravin vyšla kladná korelace ve stejném roce (0,425). V následujícím roce byla téměř nulová (0,054).

Pro ilustraci uvádím také tři roky, ve kterých růst HDP překročil 5 %. Ve všech třech případech mzdy rostly už ve stejném roce a v tom následujícím jejich růst zrychlil.

| Rok | Změna HDP (%) | Změna mezd (%) | Změna mezd v následujícím roce (%) | Změna cen (%) | Změna cen v následujícím roce (%) |
|---|---:|---:|---:|---:|---:|
| 2007 | 5,57 | 7,22 | 7,85 | 9,26 | 8,91 |
| 2015 | 5,39 | 3,19 | 4,42 | −0,69 | −1,41 |
| 2017 | 5,17 | 6,74 | 8,16 | 7,06 | 2,41 |

**Metodické omezení:** Výsledky vycházejí z krátké časové řady a v analýze jsem nezohlednila další faktory, které mohly ovlivnit vývoj mezd a cen. Pro rok 2006 jsem neměla údaje za předchozí rok a pro rok 2018 jsem neměla údaje o změnách mezd a cen v následujícím roce. Ze shody meziročních změn s údaji ČSÚ jsem nemohla určit měnu, základní rok ani původní zdroj hodnot v tabulce `economies`.

**Závěr:** Ve sledovaném období byla souvislost mezi změnami HDP a mezd výraznější při posunu o jeden rok. U cen potravin se při stejném posunu lineární souvislost téměř neprojevila. Korelace popisují vztahy ve sledovaných datech a nedokládají příčinný vliv HDP.

## 7. Závěr

V projektu jsem připravila dvě výsledné databázové tabulky a na jejich základě analyzovala vývoj průměrných mezd a cen vybraných potravin v České republice v letech 2006–2018.

Zjistila jsem, že přestože se celorepubliková průměrná mzda ve sledovaném období zvýšila, růst mezd nebyl ve všech odvětvích nepřetržitý. Alespoň jeden meziroční pokles zaznamenalo 16 z 19 sledovaných odvětví.

V roce 2018 bylo možné za průměrnou hrubou měsíční mzdu koupit přibližně o 9 % více chleba a o 19,5 % více mléka než v roce 2006. Dostupnost obou sledovaných potravin se tedy zvýšila.

Vývoj cen jednotlivých potravin se výrazně lišil. U některých kategorií ceny v průměru klesaly, jiné zaznamenaly poměrně vysoký průměrný meziroční růst.

Nenašla jsem žádný rok, ve kterém by průměrný růst cen potravin převýšil růst mezd o více než 10 procentních bodů. Nejvíce se této hranici přiblížil rok 2013.

Nejsilnější souvislost jsem ve sledovaném období zjistila mezi meziročními změnami reálného HDP a změnami mezd v následujícím roce. U cen potravin byla korelace ve stejném roce kladná a v následujícím roce téměř nulová. Výsledky vycházejí z krátké časové řady, proto je považuji za orientační.

Při interpretaci výsledků je potřeba počítat s omezeními vstupních dat a zvolené metodiky. Pracovala jsem s průměrnými hrubými mzdami a vybranými potravinovými kategoriemi. Skutečné disponibilní příjmy a celkové výdaje domácností jsem do analýzy nezahrnula.

Při zpracování projektu jsem si prakticky vyzkoušela celý proces datové analýzy od průzkumu a kontroly zdrojových dat přes jejich přípravu a propojení až po vyhodnocení výzkumných otázek a interpretaci výsledků.
