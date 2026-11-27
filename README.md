# SQL projekt – Dostupnost základních potravin v České republice

## 1. Cíl projektu

Projekt jsem samostatně zpracovala jako součást kurzu Datová akademie od společnosti Engeto.

Cílem projektu je analyzovat vývoj průměrných mezd a cen vybraných základních potravin v České republice a vyhodnotit změny jejich dostupnosti v čase.

Analýza se zaměřuje na následující výzkumné otázky:

1. Rostou mzdy ve všech odvětvích, nebo v některých dochází k jejich poklesu?
2. Kolik litrů mléka a kilogramů chleba bylo možné koupit za průměrnou mzdu v prvním a posledním srovnatelném období?
3. Která kategorie potravin vykazuje nejnižší průměrný meziroční procentuální růst cen?
4. Existoval rok, ve kterém růst cen potravin převýšil růst mezd o více než 10 procentních bodů?
5. Existuje souvislost mezi vývojem HDP a změnami mezd a cen potravin ve stejném nebo následujícím roce?

Pro zpracování projektu jsem vytvořila dvě databázové tabulky: primární tabulku s údaji o mzdách a cenách potravin v ČR a sekundární tabulku s ekonomickými ukazateli evropských států.

## 2. Použité datové zdroje

Projekt využívá následující databázové tabulky:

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

Primární údaje o mzdách a cenách potravin pocházejí z otevřených dat České republiky.

## 3. Průzkum a kontrola vstupních dat

Před vytvořením výsledných tabulek jsem provedla průzkum struktury a obsahu zdrojových dat.

Kontrola byla zaměřena zejména na:
- dostupná časová období,
- význam jednotlivých sloupců a číselníků,
- výskyt chybějících hodnot,
- četnost a úplnost cenových pozorování,
- regionální členění cenových údajů,
- sezónnost vybraných potravin.

### 3.1 Mzdová data – `czechia_payroll`

Tabulka obsahuje údaje za období **2000–2021**, členěné podle roku, čtvrtletí, odvětví a dalších parametrů.

Při průzkumu jsem identifikovala dva typy hodnot:

| Kód | Význam |
|---|---|
| 316 | Průměrný počet zaměstnanců |
| 5958 | Průměrná hrubá mzda |

Ve sloupci `value` bylo identifikováno **3 096 chybějících hodnot (NULL)**. Tyto hodnoty se vyskytují pouze u typu 316.

U hodnot odpovídajících průměrné hrubé mzdě (`value_type_code = 5958`) jsem nezjistila chybějící hodnoty.

Tabulka dále rozlišuje:
- jednotky měření (Kč a tisíce osob),
- způsob výpočtu (fyzický a přepočtený počet zaměstnanců),
- jednotlivá odvětví.

**Rozhodnutí pro další zpracování:**

Pro analýzu jsem použila údaje o průměrné hrubé mzdě (`value_type_code = 5958`) a přepočtený způsob výpočtu na plný úvazek (`calculation_code = 200`). Ten jsem zvolila proto, aby bylo možné lépe porovnávat mzdy mezi odvětvími bez zkreslení způsobeného rozdílnými pracovními úvazky.

Ověřila jsem, že pro období 2006–2018 jsou dostupná všechna čtyři čtvrtletí a u vybraných mzdových údajů nechybí hodnoty.

Průměrnou měsíční mzdu za jednotlivé roky počítám jako aritmetický průměr čtyř čtvrtletních hodnot.

### 3.2 Cenová data – `czechia_price`

Tabulka obsahuje údaje o cenách vybraných potravin za období **2006–2018**.

Nejstarší dostupné cenové období začíná 2. 1. 2006, poslední končí 16. 12. 2018.

Ve sloupci `value` jsem nezjistila chybějící hodnoty.

Datová sada obsahuje celkem 27 kategorií potravin, jejichž dostupnost se v jednotlivých letech mírně liší.

#### Četnost cenových pozorování

Průzkum ukázal výrazné změny v počtu cenových období.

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

Rok 2018 má stejné počty cenových záznamů i období jako roky 2015–2017. Z tohoto hlediska není důvod jej automaticky vyřazovat z analýzy.

Rozdílnou četnost pozorování zohledním při interpretaci ročních průměrných cen.

### 3.3 Regionální a celorepublikové ceny

Sloupec `region_code` obsahuje kódy jednotlivých krajů a hodnoty `NULL`.

Pro ověření významu těchto hodnot jsem porovnala počty cenových záznamů, období a kategorií u obou skupin.

Bylo zjištěno, že:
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

Tento předpoklad nebylo možné přímo potvrdit z dokumentace transformace původních dat do výukové databáze.

**Pro další analýzu budou použity záznamy s `region_code IS NULL`.**

### 3.4 Dostupnost potravinových kategorií

V letech 2006–2014 obsahují data 26 kategorií potravin.

Od roku 2015 je dostupných 27 kategorií.

Při kontrole úplnosti cenových údajů za rok 2018 jsem zjistila:

- 26 kategorií obsahuje 12 cenových období.
- Jedna kategorie obsahuje pouze jedno cenové období.

Touto kategorií je **Kapr živý** (`category_code = 2000001`).

#### Sezónnost ceny kapra

Podrobnější průzkum ukázal, že kapr je sledován ve všech letech 2006–2018, avšak pouze v listopadu a prosinci.

Četnost měření se během sledovaného období měnila.

Od roku 2010 obsahují data jedno prosincové cenové měření ročně.

V roce 2009 byla zaznamenána:
- listopadová cena 82,85 Kč/kg,
- prosincová cena 81,14 Kč/kg.

Rozdíl činil 1,71 Kč/kg, tedy přibližně 2,1 % vzhledem k listopadové ceně.

Tato kontrola mi potvrdila sezónní charakter cenových pozorování kapra.

**Rozhodnutí pro další analýzu:**

Kategorie Kapr živý nebude automaticky vyřazena, protože její ceny jsou dostupné ve všech sledovaných letech.

Při interpretaci meziročního vývoje ale zohledním, že její roční cena vychází z omezeného počtu sezónních pozorování.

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

U mezd jsem pro jednotlivá odvětví vypočítala průměrnou měsíční hrubou mzdu za rok ze čtyř čtvrtletních hodnot. Ponechala jsem také souhrnné mzdy za všechna odvětví, které jsou ve zdrojových datech označené `industry_branch_code IS NULL`.

U potravin jsem vypočítala průměrnou roční cenu jednotlivých kategorií z dostupných cenových pozorování.

Obě datové sady jsem připravila pomocí CTE (`wages` a `prices`) a následně propojila podle společného roku.

Zkontrolovala jsem také propojení s číselníky odvětví a potravin. U všech vyplněných kódů byly nalezeny odpovídající názvy.

**Výsledná tabulka obsahuje 6 840 záznamů** a slouží jako podklad pro analýzu vývoje mezd, cen a dostupnosti potravin v ČR.

### 4.2 Sekundární tabulka – ekonomické údaje evropských států

**Tabulka:** `t_monika_rydlova_project_sql_secondary_final`

Pro vytvoření sekundární tabulky jsem použila údaje z tabulek `economies` a `countries` za období 2006–2018.

Nejdříve jsem ověřila možnost propojení obou tabulek podle názvu země. Zjistila jsem, že 68 unikátních názvů z `economies` nemá odpovídající záznam v `countries`. Jedná se především o souhrnné geografické a ekonomické oblasti, ale také o některé státy a území.

Pro výslednou tabulku jsem proto použila `INNER JOIN` a vybrala pouze evropské státy podle sloupce `continent`.

Získala jsem **45 evropských států**, u kterých jsem ověřila úplnost časového pokrytí a případné duplicity. Každý stát má záznam za všech 13 let a žádná kombinace státu a roku se neopakuje.

Při kontrole chybějících hodnot jsem zjistila:

| Ukazatel | Chybějící záznamy |
|---|---:|
| HDP | 37 |
| GINI koeficient | 124 |
| Populace | 0 |

Chybějící hodnoty jsem ponechala jako `NULL`, abych zachovala ostatní dostupné údaje bez jejich nahrazování odhady.

**Výsledná tabulka obsahuje 585 záznamů** (45 států × 13 let) a zahrnuje HDP, GINI koeficient a počet obyvatel jednotlivých států.

### 4.3 Metodická omezení

Při následné analýze bude potřeba zohlednit několik omezení vstupních dat a zvolené metodiky:

- **Mzdy:** Pracuji s průměrnými hrubými mzdami, ne s čistými příjmy. Výsledky dostupnosti potravin proto budou představovat orientační srovnání.
- **Ceny potravin:** Četnost cenových pozorování se během sledovaného období měnila. Roční průměry tak vycházejí z různého počtu měření.
- **Sezónnost:** U kapra jsou dostupná převážně listopadová a prosincová měření, což může ovlivnit meziroční porovnání.
- **Potravinové kategorie:** Od roku 2015 přibyla jedna kategorie. Při výpočtu meziročních změn bude nutné ověřit dostupnost ceny v předchozím roce.
- **Celorepublikové ceny:** Používám záznamy s `region_code IS NULL`, u kterých na základě průzkumu předpokládám, že představují ceny za celou ČR.
- **Ekonomické údaje:** Některé hodnoty HDP a GINI koeficientu chybí. V sekundární tabulce zůstávají jako `NULL`.

## 5. SQL skripty v repozitáři

Všechny SQL skripty jsou uložené ve složce `SQL`. Kromě finálních dotazů obsahují také průběžné kontroly a moje poznámky k práci s daty.

| Soubor | Obsah |
|---|---|
| `00_data_exploration.sql` | Průzkum zdrojových dat a kontrola jejich úplnosti |
| `01_data_payrol_price.sql` | Příprava a propojení údajů o mzdách a cenách potravin |
| `02_data_countries_economies.sql` | Průzkum ekonomických údajů evropských států |
| `03_research_question_1.sql` | Analýza meziročního vývoje mezd podle odvětví – 1. výzkumná otázka |
| `04_research_questions_2_3.sql` | Analýza dostupnosti mléka a chleba a meziročního vývoje cen potravin – 2. a 3. výzkumná otázka |
| `t_monika_rydlova_project_sql_primary_final.sql` | Vytvoření primární tabulky |
| `t_monika_rydlova_project_sql_secondary_final.sql` | Vytvoření sekundární tabulky |

## 6. Výzkumné otázky a výsledky

### 6.1 Rostou mzdy ve všech odvětvích, nebo v některých letech dochází k jejich poklesu?

**Postup:** Z primární tabulky jsem získala jedinečné kombinace roku, odvětví a průměrné měsíční mzdy, aby se mzdové údaje neopakovaly pro jednotlivé potravinové kategorie. Pomocí funkce `LAG()` jsem pro každé odvětví zjistila mzdu předchozího roku a vypočítala meziroční procentuální změnu. Následně jsem vyhledala poklesy a identifikovala odvětví, ve kterých k poklesu nedošlo.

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

**Interpretace roku 2013:** Podle Českého statistického úřadu byl meziroční vývoj průměrných mezd v roce 2013 ovlivněn mimo jiné tím, že některé podniky vyplatily mimořádné manažerské odměny předčasně ve 4. čtvrtletí 2012 v očekávání zavedení solidárního zvýšení daně. Toto 7% solidární zvýšení daně z příjmů nad stanovenou hranici skutečně začalo platit od 1. ledna 2013. Přesun odměn zvýšil srovnávací základnu roku 2012 a mohl tak přispět k vykázaným meziročním poklesům v roce 2013. Nelze jím však automaticky vysvětlovat každý pokles v jednotlivých odvětvích.

Zdroj k interpretaci: [Český statistický úřad – Komu se přidalo a komu zase ubralo](https://statistikaamy.csu.gov.cz/komu-se-pridalo-a-komu-zase-ubralo).

**Závěr:** Průměrné mzdy nerostly ve všech odvětvích nepřetržitě. Ve většině odvětví došlo během sledovaného období alespoň jednou k meziročnímu poklesu. Výsledky se vztahují k ročním průměrným hrubým mzdám, nikoliv k vývoji mzdy každého zaměstnance nebo každého čtvrtletí.

SQL postup je uložen v souboru [`SQL/03_research_question_1.sql`](SQL/03_research_question_1.sql).

### 6.2 Kolik litrů mléka a kilogramů chleba bylo možné koupit za průměrnou mzdu v prvním a posledním srovnatelném období?

**Postup:** Z primární tabulky jsem vybrala údaje za první a poslední rok společného období (2006 a 2018) pro kategorie Mléko polotučné pasterované a Chléb konzumní kmínový. Pro výpočet jsem použila celorepublikovou průměrnou hrubou měsíční mzdu (`industry_branch_code IS NULL`). Dostupné množství jednotlivých potravin jsem vypočítala jako podíl průměrné měsíční mzdy a průměrné roční ceny příslušné potraviny.

**Výsledky za roky 2006 a 2018:**

| Ukazatel | 2006 | 2018 | Procentuální změna |
|---|---:|---:|---:|
| Průměrná měsíční mzda (Kč) | 19 536 | 32 043 | +64,02 % |
| Průměrná cena chleba (Kč/kg) | 16,12 | 24,24 | |
| Průměrná cena mléka (Kč/l) | 14,44 | 19,82 | |
| Dostupné množství chleba (kg) | 1 211,66 | 1 322,00 | +9,11 % |
| Dostupné množství mléka (l) | 1 353,10 | 1 616,77 | +19,49 % |

- V roce 2018 bylo možné za průměrnou měsíční mzdu koupit přibližně o **110 kg chleba** více než v roce 2006.
- U mléka se dostupné množství zvýšilo přibližně o **264 litrů**.
- Průměrná mzda rostla rychleji než ceny obou sledovaných potravin.

**Závěr:** Dostupnost obou sledovaných potravin se mezi lety 2006 a 2018 zvýšila, přičemž výraznější zlepšení bylo zaznamenáno u mléka. Výsledky představují teoretické množství potravin dostupné za jednu průměrnou hrubou měsíční mzdu a nezohledňují zdanění příjmů ani ostatní životní náklady.

SQL postup je uložen v souboru [`SQL/04_research_questions_2_3.sql`](SQL/04_research_questions_2_3.sql).

### 6.3 Která kategorie potravin vykazuje nejnižší průměrný meziroční procentuální růst cen?

**Postup:** Z primární tabulky jsem získala jedinečné kombinace roku, potravinové kategorie a průměrné roční ceny, aby se cenové údaje neopakovaly pro jednotlivá mzdová odvětví. Pomocí funkce `LAG()` jsem pro každou kategorii zjistila cenu předchozího roku a vypočítala meziroční procentuální změnu. Následně jsem pro jednotlivé kategorie vypočítala aritmetický průměr meziročních procentuálních změn a výsledky seřadila vzestupně. Současně jsem ověřila počet dostupných meziročních srovnání.

**Výsledky za období 2006–2018:**

- Ze 27 kategorií potravin vykázaly **2 kategorie zápornou** průměrnou meziroční změnu ceny.
- U zbývajících 25 kategorií byla průměrná meziroční změna ceny kladná.
- Nejnižší průměrnou meziroční změnu ceny vykázal **cukr krystalový (−1,92 %)**.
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

**Metodické omezení:** U 26 kategorií bylo k dispozici všech 12 meziročních srovnání. Výjimkou byla kategorie Jakostní víno bílé, u které byla dostupná pouze tři meziroční srovnání. Výsledek této kategorie proto není plně časově srovnatelný s ostatními kategoriemi. U kategorie Kapr živý je rovněž nutné zohlednit sezónní charakter cenových pozorování.

**Závěr:** Nejnižší průměrnou meziroční procentuální změnu ceny vykázal cukr krystalový, jehož cena v průměru klesala. Pokud posuzujeme pouze kategorie s kladným průměrným růstem ceny, nejpomaleji zdražovaly banány žluté.

SQL postup je uložen v souboru [`SQL/04_research_questions_2_3.sql`](SQL/04_research_questions_2_3.sql).

### 6.4 Existoval rok, ve kterém růst cen potravin převýšil růst mezd o více než 10 procentních bodů?

**Postup:** Z primární tabulky jsem získala jedinečné údaje o průměrných ročních cenách jednotlivých potravin a celorepublikových průměrných hrubých měsíčních mzdách. Pomocí funkce `LAG()` jsem vypočítala meziroční procentuální změny cen a mezd.

Pro každý rok jsem následně vypočítala aritmetický průměr meziročních procentuálních změn cen jednotlivých potravinových kategorií. Výsledky jsem propojila s meziročními změnami mezd podle roku a vypočítala jejich rozdíl v procentních bodech.

**Výsledky za období 2007–2018:**

- V 6 letech rostly ceny potravin rychleji než mzdy.
- V 6 letech byl vývoj mezd příznivější než vývoj cen potravin.
- Nejvyšší rozdíl ve prospěch růstu cen byl zaznamenán v roce 2013 (+6,14 p. b.).
- Nejvyšší rozdíl ve prospěch vývoje mezd byl zaznamenán v roce 2009 (−9,94 p. b.).

**Tři roky s nejvyšším rozdílem ve prospěch růstu cen:**

| Rok | Průměrná změna cen (%) | Změna mezd (%) | Rozdíl (p. b.) |
|---|---:|---:|---:|
| 2013 | 6,01 | −0,13 | 6,14 |
| 2012 | 7,47 | 2,50 | 4,97 |
| 2011 | 4,84 | 2,49 | 2,35 |

**Metodické omezení:** Všechny potravinové kategorie mají při výpočtu stejnou váhu bez ohledu na jejich zastoupení ve spotřebním koši domácností. Výsledky proto nepředstavují oficiální míru inflace. Rok 2006 nebyl zahrnut do meziročního srovnání z důvodu absence údajů za předchozí rok.

**Závěr:** Ve sledovaném období nebyl identifikován žádný rok, ve kterém by průměrný meziroční růst cen potravin převýšil růst mezd o více než 10 procentních bodů. Nejvíce se této hranici přiblížil rok 2013, kdy současně došlo k růstu cen potravin a poklesu průměrné mzdy.

*Výsledky dalších výzkumných otázek budou doplněny postupně.*

## 7. Závěr

*Tato část bude doplněna po vyhodnocení všech výzkumných otázek.*
