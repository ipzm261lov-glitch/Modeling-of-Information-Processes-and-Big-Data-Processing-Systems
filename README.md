# Modeling-of-Information-Processes-and-Big-Data-Processing-Systems
## BPMN

Репозиторій містить виконані лабораторні роботи з моделювання інформаційних процесів, BPMN 2.0, OLTP/DWH проєктування та аналітики даних (**HOPI s.r.o. ( навчальна модель ) **).

## 📑 Зміст (Лабораторні роботи)

| № | Тема / Процес | Папка | Матеріали / Схеми | Звіт (PDF) |
|---|---|---|---|---|
| 1 | Моделювання BPMN 2.0 у Camunda Modeler | [`lab_1`](./lab_1) | [Сертифікат Camunda](./lab_1/certificate-iw28298yuhdj-1791497559.pdf) • [BPMN (PNG)](./lab_1/hopi_warehouse_etl_process.png) | [PDF](./lab_1/Звіт%20Лабораторна%201%20—%20Моделювання%20BPMN%202.0%20у%20Camunda%20Modeler.pdf) |
| 2 | HOPI Warehouse Operations & Fabric DWH ETL (Camunda 8) | [`lab_2`](./lab_2) | [`files/`](./lab_2/files) • [BPMN](./lab_2/hopi_warehouse_etl_process.bpmn) | [Відкрити папку](./lab_2) |
| 3 | Багатовимірне моделювання (OLTP ERD & Star Schema) | [`lab_3`](./lab_3) | [`sql/`](./lab_3/sql) • [OLTP ERD](./lab_3/OLTP%20ERD.png) • [Star Schema](./lab_3/Star%20Schema.png) | [Відкрити папку](./lab_3) |
| 4 | Сховище даних / DWH (Star Schema) | [`Лаб_04`](./Лаб_04) | [`lab4_csv/`](./Лаб_04/lab4_csv) • [BPMN](./Лаб_04/hopi_warehouse_etl_process.bpmn) | [PDF (ЛР 4–5)](./Лаб_05/Звіт%20Лабораторна%204–5%20—%20Microsoft%20Fabric%20Data%20Engineering.pdf) |
| 5 | Аналітика / ETL та візуалізація | [`Лаб_05`](./Лаб_05) | [ETL Pipeline](./Лаб_05/pl_warehouse_etl.png) • [SQL](./Лаб_05/sql_8-1.png) • [VS Code](./Лаб_05/vs_code.png) | [PDF (ЛР 4–5)](./Лаб_05/Звіт%20Лабораторна%204–5%20—%20Microsoft%20Fabric%20Data%20Engineering.pdf) |
| 6 | Комплексне оцінювання точності, достовірності та якості аналітичних моделей (ML) | [`Лаб_06`](./Лаб_06) | [Діагностика Ridge (PNG)](./Лаб_06/ridge_regression.png) | [Відкрити папку](./Лаб_06) |
| 7 | Інтеграція аналітичної звітності Power BI (Microsoft Fabric) | [`Лаб_07`](./Лаб_07) | [Модель](./Лаб_07/model.png) • [Overview](./Лаб_07/overview.png) • [Operators](./Лаб_07/operators.png) • [Details](./Лаб_07/details.png) | [PDF](./Лаб_07/Звіт%20з%20лабораторної%20роботи%207.pdf) |
| — | Сертифікати проходження курсів Microsoft | [`Certificates`](./Certificates) | [15 сертифікатів (Microsoft Fabric, Power BI, Azure)](./Certificates) | — |
---
---
## 🔄 Результати Лабораторної роботи №1 (`lab_1`)

<details open>
<summary><b>Розгорнути BPMN-схему процесу та матеріали ЛР №1</b></summary>

- **Сертифікат Camunda:** [`certificate-iw28298yuhdj-1791497559.pdf`](./lab_1/certificate-iw28298yuhdj-1791497559.pdf)
- **Звіт (PDF):** [Звіт Лабораторна 1 — Моделювання BPMN 2.0 у Camunda Modeler](./lab_1/Звіт%20Лабораторна%201%20—%20Моделювання%20BPMN%202.0%20у%20Camunda%20Modeler.pdf)

### BPMN-схема процесу (`HOPI_warehouse_etl_process`)
![HOPI Warehouse ETL Process](./lab_1/hopi_warehouse_etl_process.png)

</details>

## ⚙️ Результати Лабораторної роботи №2 (`lab_2`)

<details open>
<summary><b>Розгорнути результати виконання в Camunda 8 (Tasklist)</b></summary>

- **Модель BPMN:** [`hopi_warehouse_etl_process.bpmn`](./lab_2/hopi_warehouse_etl_process.bpmn)
- **Додаткові файли:** [`files/`](./lab_2/files)
- **Звіт:** [Відкрити папку `lab_2`](./lab_2)

### Інтерфейс Camunda 8 Tasklist
| Процеси (`tasklist-processes.png`) | Завдання (`tasklist-tasks.png`) |
| :---: | :---: |
| <img src="./lab_2/tasklist-processes.png" alt="Camunda 8 Tasklist Processes" width="100%"> | <img src="./lab_2/tasklist-tasks.png" alt="Camunda 8 Tasklist Tasks" width="100%"> |

</details>

## 🗄 Архітектура даних та предметна область (`lab_3`)

<details open>
<summary><b>Розгорнути фото техніки (SYSTEMAK / RETRAK), OLTP ERD та Star Schema</b></summary>

### Складська техніка `HOPI s.r.o.`

| `SYSTEMAK` (VNA / AUTOMATED) | `RETRAK` (Річтрак / MANUAL) |
| :---: | :---: |
| <img src="./lab_3/systemak.png" alt="SYSTEMAK" width="100%"> | <img src="./lab_3/retrak.png" alt="RETRAK" width="100%"> |
| Середній час операції: **8.71 хв** ( умовно ) | Середній час операції: **14.36 хв** ( умовно ) |

*Саме операції цієї техніки (`PUTAWAY` та `RETRIEVAL` у проходах `12–17`) моделюються у процесі BPMN та фіксуються в таблицях `warehouse_task` / `fact_warehouse_operations`.*

### OLTP ERD
![OLTP ERD](./lab_3/OLTP%20ERD.png)

### Star Schema
![Star Schema](./lab_3/Star%20Schema.png)

</details>

---
## 📊 Результати Лабораторної роботи №4 (`Лаб_04`)
<details open>
<summary><b>Розгорнути еволюцію моделі та фінальний звіт (BPMN → Fabric DWH / Semantic Model → Report)</b></summary>

- **Семантична модель:** `HOPI_Lab4_Model` у Microsoft Fabric (`6` вимірів + `fact_warehouse_operations`)
- **Дані:** CSV-набори у папці [`lab4_csv/`](./Лаб_04/lab4_csv)
- **Статус:** Завантажено, зв’язки побудовано, дублікати очищено (`T-SQL ROW_NUMBER`)

### Реалізована Star Schema у Microsoft Fabric (`HOPI_Lab4_Model`)
![HOPI Lab 4 Semantic Model Evolution](./Лаб_04/hopi_warehouse_evolution.png)

### Аналітичний звіт / Дашборд (`report.png`)
![HOPI Lab 4 Report](./Лаб_04/report.png)

</details>

---
## 📈 Результати Лабораторної роботи №5 (`Лаб_05`)
<details open>
<summary><b>Розгорнути аналітику та результати ЛР №5</b></summary>

- **Аналітичні запити (БВ-1..БВ-5):**
  - `PUTAWAY`: 18 оп. (10.81 хв) | `RETRIEVAL`: 18 оп. (12.44 хв)
  - `SYSTEMAK (AUTOMATED)`: 8.71 хв | `RETRAK (MANUAL)`: 14.36 хв

| | |
| :---: | :---: |
| <img src="./Лаб_05/pl_warehouse_etl.png" alt="pl_warehouse_etl" width="100%"><br><b>`pl_warehouse_etl.png`</b> | <img src="./Лаб_05/vs_code.png" alt="vs_code" width="100%"><br><b>`vs_code.png`</b> |
| <img src="./Лаб_05/sql_8-1.png" alt="sql_8-1" width="100%"><br><b>`sql_8-1.png`</b> | <img src="./Лаб_05/sql_8-2.png" alt="sql_8-2" width="100%"><br><b>`sql_8-2.png`</b> |
| <img src="./Лаб_05/duration_minutes.png" alt="duration_minutes" width="100%"><br><b>`duration_minutes.png`</b> | <img src="./Лаб_05/rejected_rows.png" alt="rejected_rows" width="100%"><br><b>`rejected_rows.png`</b> |

</details>

---
## 🤖 Результати Лабораторної роботи №6 (`Лаб_06`)
<details open>
<summary><b>Розгорнути оцінювання ML-моделей, метрики та результати тесту робастності</b></summary>

- **Середовище:** Microsoft Fabric (окрема робоча область `Lab6_ML`, Lakehouse `lh_lab6_ml` із ярликом OneLake на очищені дані `baseline/fact_warehouse_operations.csv`).
- **Задача:** Регресія — прогнозування тривалості складської операції (`duration_minutes`).
- **Дані:** `36` валідних рядків, `10` колонок (`0` пропусків, `0` дублікатів), діапазон `duration_minutes`: `7.00–16.50` хв (середнє `11.62` хв, std `3.00` хв).
- **Валідація:** `TimeSeriesSplit` (`3` спліти) та `RepeatedKFold` (`5×5`); логування експерименту виконано в MLflow.

### Порівняння моделей (метрики та стабільність)

| Модель | TimeSeries MAE (mean ± std), хв | TimeSeries RMSE, хв | Train MAE (TS), хв | RepeatedKFold MAE (mean ± std), хв | RepeatedKFold R² |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Baseline (Mean)** | 2.777 ± 0.046 | 3.047 | 2.714 | 2.842 ± 0.427 | −0.285 |
| **Ridge Regression** | 1.109 ± 0.318 | 1.264 | 0.456 | **0.891 ± 0.234** | **0.815** |
| **Random Forest (d=3)** | **0.961 ± 0.121** | **1.176** | 0.424 | 0.946 ± 0.194 | 0.798 |

### Діагностика та тест робастності (`Ridge Regression`)
- **Якість за підгрупами (`operation_type_key`):**
  - Тип `1` (n=2): mean MAE = **0.660 хв** (max `0.807` хв)
  - Тип `2` (n=1): mean MAE = **0.458 хв** (max `0.458` хв)
  - Тип `3` (n=2): mean MAE = **1.470 хв** (max `1.757` хв)
  - Тип `4` (n=4): mean MAE = **1.280 хв** (max `1.715` хв)
- **Тест робастності** (гаусівський шум σ = `1.0` на `date_key` + невідомий `operator_key = 99`):
  - MAE (чисті дані): **1.093 хв**
  - MAE (шум + нова категорія): **0.985 хв** *(пайплайн із `OneHotEncoder(handle_unknown="ignore")` працює стабільно без збоїв і деградації)*
- **Фінальний вибір:** **`Ridge Regression`** — найкраща середня якість на `RepeatedKFold` (MAE = `0.891` хв, R² = `0.815`), висока інтерпретованість і стійкість до нових категорій.

### Діагностика моделі (`ridge_regression.png`)
![Ridge Regression Diagnostics](./Лаб_06/ridge_regression.png)

</details>

---
## 📉 Результати Лабораторної роботи №7 (`Лаб_07`)
<details open>
<summary><b>Розгорнути інтеграцію Power BI, семантичну модель та 3-сторінковий звіт</b></summary>

- **Середовище:** Microsoft Fabric (`lh_lab7_pbi` Lakehouse → семантична модель `Lab7_HOPI_Model` → інтерактивний звіт `Report_Power-BI`).
- **Звіт (PDF):** [Звіт з лабораторної роботи 7.pdf](./Лаб_07/Звіт%20з%20лабораторної%20роботи%207.pdf)
- **Основні KPI (без фільтрів):** `Total Operations` = **36**, `Total Pallets` = **36**, `Total Duration (min)` = **418,50**, `Avg Duration (min)` = **11,63**.
- **Структура звіту (3 сторінки):**
  - **`Overview`:** 4 картки KPI, стовпчаста діаграма `Total Operations` за `operation_type` (`PUTAWAY = 18`, `RETRIEVAL = 18`), кільцева діаграма `Operations Share %`, зрізи (`operation_type`, `location_key`).
  - **`Operators`:** лінійчата діаграма завантаження 6 операторів (по 6 операцій) та деталізована таблиця за змінами (`DAY` / `NIGHT`) і типами операцій.
  - **`Details`:** деталізація (`Drillthrough`) за типом операції (`operation_type`) з розбивкою за оператором, зміною та обладнанням (`equipment_id`).

### Семантична модель (`Lab7_HOPI_Model`)
![Lab7 HOPI Semantic Model](./Лаб_07/model.png)

### Сторінки звіту Power BI (`Report_Power-BI`)
| `Overview` (`overview.png`) | `Operators` (`operators.png`) |
| :---: | :---: |
| <img src="./Лаб_07/overview.png" alt="Power BI Overview" width="100%"> | <img src="./Лаб_07/operators.png" alt="Power BI Operators" width="100%"> |

#### Деталізація (`details.png`)
![Power BI Details](./Лаб_07/details.png)

</details>

---
---
## 🎓 Курси (Сертифікати Microsoft & Camunda)

<details open>
<summary><b>Розгорнути сертифікати проходження курсів (Microsoft Fabric, Power BI, Azure, Camunda)</b></summary>

| | |
| :---: | :---: |
| <img src="./Certificates/load-data.png" alt="Load data into a Microsoft Fabric data warehouse" width="100%"><br><b>Load data into a Microsoft Fabric data warehouse</b><br><sub>December 20, 2026</sub> | <img src="./Certificates/lakehouses.png" alt="Get started with lakehouses in Microsoft Fabric" width="100%"><br><b>Get started with lakehouses in Microsoft Fabric</b><br><sub>December 20, 2026</sub> |
| <img src="./Certificates/data-warehouses.png" alt="Get started with data warehouses in Microsoft Fabric" width="100%"><br><b>Get started with data warehouses in Microsoft Fabric</b><br><sub>December 20, 2026</sub> | <img src="./Certificates/azure-introduction.png" alt="Introduction to data engineering on Azure" width="100%"><br><b>Introduction to data engineering on Azure</b><br><sub>December 20, 2026</sub> |
| <img src="./Certificates/end-to-end_analytics.png" alt="Introduction to end-to-end analytics using Microsoft Fabric" width="100%"><br><b>Introduction to end-to-end analytics using Microsoft Fabric</b><br><sub>December 19, 2026</sub> | <img src="./Certificates/real-time-intelligence.png" alt="Get started with Real-Time Intelligence in Microsoft Fabric" width="100%"><br><b>Get started with Real-Time Intelligence in Microsoft Fabric</b><br><sub>December 20, 2026</sub> |
| <img src="./Certificates/get-data-in-power-bi.png" alt="Get data in Power BI" width="100%"><br><b>Get data in Power BI</b><br><sub>December 20, 2026</sub> | <img src="./Certificates/Building_with_Power_BI.png" alt="Get started building with Power BI" width="100%"><br><b>Get started building with Power BI</b><br><sub>December 20, 2026</sub> |
| <img src="./Certificates/explore-data-in-mf.png" alt="Explore data for data science with notebooks in Microsoft Fabric" width="100%"><br><b>Explore data for data science with notebooks in Microsoft Fabric</b><br><sub>December 20, 2026</sub> | <img src="./Certificates/data-science-with-mf.png" alt="Get started with data science in Microsoft Fabric" width="100%"><br><b>Get started with data science in Microsoft Fabric</b><br><sub>December 20, 2026</sub> |
| <img src="./Certificates/azure_storage.png" alt="Azure storage" width="100%"><br><b>Azure storage</b> | <img src="./Certificates/core_data_concepts.png" alt="Core data concepts" width="100%"><br><b>Core data concepts</b> |
| <img src="./Certificates/data_visualization.png" alt="Data visualization" width="100%"><br><b>Data visualization</b> | <img src="./Certificates/fundamental_data_concepts.png" alt="Fundamental data concepts" width="100%"><br><b>Fundamental data concepts</b> |
| <img src="./Certificates/real-time%20analytics.png" alt="Explore fundamentals of real-time analytics" width="100%"><br><b>Explore fundamentals of real-time analytics</b><br><sub>December 20, 2026</sub> | <img src="./Certificates/GEN2.png" alt="Ingest Data with Dataflows Gen2 in Microsoft Fabric" width="100%"><br><b>Ingest Data with Dataflows Gen2 in Microsoft Fabric</b><br><sub>December 20, 2026</sub> |
| <img src="./Certificates/fundamentals_of_large-scale_analytics.png" alt="Fundamentals of large-scale analytics" width="100%"><br><b>Fundamentals of large-scale analytics</b> | <img src="./Certificates/certificat_camunda-bpmn.png" alt="Camunda BPMN Certificate" width="100%"><br><b>Camunda BPMN Certificate</b> |
</details>
```[cite: 18, 19, 20, 21, 22]

Просто скопіюй і встав у `README.md` у корені репозиторію — усі посилання та назви файлів (`model.png`, `overview.png`, `operators.png`, `details.png`, `Звіт з лабораторної роботи 7.pdf`) точно відповідають вмісту папки `Лаб_07` на твоєму скріні[cite: 18].
