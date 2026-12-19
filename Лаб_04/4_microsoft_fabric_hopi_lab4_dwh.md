# Microsoft Fabric Data Engineering — Лабораторна робота №4

**Дисципліна:** Моделювання інформаційних процесів та системи обробки великих даних  
**Тема:** Реалізація аналітичної моделі Data Warehouse у Microsoft Fabric: підготовка CSV-даних, завантаження до OneLake та Fabric Data Warehouse, реалізація Star Schema і виконання аналітичних SQL-запитів  
**Виконав:** студент групи ІПЗм-26-1 Ліщук Олег Вікторович  
**Варіант:** HOPI s.r.o.  
**Робоча область:** `HOPI_Lab4_DWH` | **Сховище:** `HOPI_DWH_Lab4` | **Семантична модель:** `HOPI_Lab4_Model`

---

## 1. Тема, мета та індивідуальний варіант

**Мета роботи:** сформувати практичні навички реалізації аналітичної моделі сховища даних (*Data Warehouse*) у хмарному середовищі Microsoft Fabric, включаючи підготовку джерельних CSV-файлів, побудову ETL/ELT-конвеєра за допомогою Dataflow Gen2, розгортання схеми «зірка» (*Star Schema*) та виконання багатовимірних аналітичних SQL-запитів.

**Індивідуальний варіант (HOPI s.r.o.):** модель охоплює роботу двох типів високопідіймальної техніки — `SYSTEMAK` (автоматизовані штабелери-крани) та `RETRAK` (висотні річтраки), які виконують базові операції розміщення палет (`PUTAWAY`) та вилучення палет (`RETRIEVAL`) в автоматизованому (`AUTOMATED`) або ручному (`MANUAL`) режимах.

- **Гранульованість (Grain):** один рядок у таблиці фактів відповідає одній завершеній складській операції з однією палетою.
- **Базові показники (Measures):** кількість операцій (`operation_count`), кількість палет (`pallet_count`), тривалість операції у хвилинах (`duration_minutes`).

---

## 2. Робоча область `HOPI_Lab4_DWH` та структура даних

Робоча область `HOPI_Lab4_DWH` об’єднує проміжне озеро даних `HOPI_Lakehouse`, цільове реляційне сховище `HOPI_DWH_Lab4`, потік `Load_HOPI_Data`, семантичну модель `HOPI_Lab4_Model` та звіт Power BI (`Report`).

![Рис. 1. Склад робочої області HOPI_Lab4_DWH у середовищі Microsoft Fabric.](image_f31841.png)  
*Рис. 1. Склад робочої області `HOPI_Lab4_DWH` у середовищі Microsoft Fabric.*

### Відповідність CSV-файлів таблицям Star Schema

| CSV-файл | Таблиця DWH | Роль у моделі | Ключові поля | Рядків |
| :--- | :--- | :--- | :--- | :---: |
| `dim_date.csv` | `dbo.dim_date` | Вимір часу | `date_key` (PK), `full_date`, `day`, `month`, `quarter`, `year` | **6** |
| `dim_equipment.csv` | `dbo.dim_equipment` | Вимір техніки | `equipment_key` (PK), `equipment_id`, `equipment_type` | **2** |
| `dim_location.csv` | `dbo.dim_location` | Вимір адрес | `location_key` (PK), `location_id`, `aisle_number`, `level_number`, `position_number` | **12** |
| `dim_operation_type.csv` | `dbo.dim_operation_type` | Вимір типів операцій | `operation_type_key` (PK), `operation_type`, `execution_mode` | **4** |
| `dim_operator.csv` | `dbo.dim_operator` | Вимір персоналу | `operator_key` (PK), `operator_id`, `full_name`, `shift` | **6** |
| `dim_pallet.csv` | `dbo.dim_pallet` | Вимір палет | `pallet_key` (PK), `pallet_id`, `barcode` | **18** |
| `fact_warehouse_operations.csv` | `dbo.fact_warehouse_operations` | Таблиця фактів | 6 зовнішніх ключів (FK), `operation_count`, `pallet_count`, `duration_minutes` | **36** |

---

## 3. Семантична модель (Star Schema) та звіт Power BI

Центральна таблиця фактів `dbo.fact_warehouse_operations` напряму пов’язана зовнішніми ключами (`*:1`) із шістьма денормалізованими таблицями вимірів.

![Рис. 2. Схема «Зірка» семантичної моделі HOPI_Lab4_Model.](image_f31559.png)  
*Рис. 2. Схема «Зірка» семантичної моделі `HOPI_Lab4_Model`.*

На основі семантичної моделі `HOPI_Lab4_Model` побудовано дашборд Power BI, який візуалізує кількість `pallet_key` за типом операції (`PUTAWAY` / `RETRIEVAL`), розподіл за операторами (`1`–`6`), загальну тривалість операцій (**`418,50`** хв) та динаміку `duration_minutes` за датами (10–15 травня).

![Рис. 3. Аналітичний звіт Power BI на основі моделі HOPI_Lab4_Model.](image_f318be.png)  
*Рис. 3. Аналітичний звіт Power BI на основі моделі `HOPI_Lab4_Model`.*

---

## 4. Завантаження даних (Dataflow Gen2) та очищення дублікатів

Завантаження 7 CSV-файлів із `HOPI_Lakehouse` до `HOPI_DWH_Lab4` реалізовано через потік **`Load_HOPI_Data`**. Для виправлення дублікатів, що утворилися під час повторного запуску в режимі *Append*, використано T-SQL скрипт із віконною функцією `ROW_NUMBER()`:

```sql
WITH cte AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY date_key ORDER BY (SELECT NULL)) AS rn FROM dbo.dim_date)
DELETE FROM cte WHERE rn > 1;

WITH cte AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY equipment_key ORDER BY (SELECT NULL)) AS rn FROM dbo.dim_equipment)
DELETE FROM cte WHERE rn > 1;

WITH cte AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY location_key ORDER BY (SELECT NULL)) AS rn FROM dbo.dim_location)
DELETE FROM cte WHERE rn > 1;

WITH cte AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY operation_type_key ORDER BY (SELECT NULL)) AS rn FROM dbo.dim_operation_type)
DELETE FROM cte WHERE rn > 1;

WITH cte AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY operator_key ORDER BY (SELECT NULL)) AS rn FROM dbo.dim_operator)
DELETE FROM cte WHERE rn > 1;

WITH cte AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY pallet_key ORDER BY (SELECT NULL)) AS rn FROM dbo.dim_pallet)
DELETE FROM cte WHERE rn > 1;

WITH cte AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY date_key, operator_key, equipment_key, pallet_key, location_key, operation_type_key ORDER BY (SELECT NULL)) AS rn FROM dbo.fact_warehouse_operations)
DELETE FROM cte WHERE rn > 1;
```

### Контрольна перевірка кількості рядків (`COUNT(*)`)

```sql
SELECT 'dim_date' AS table_name, COUNT(*) AS row_count FROM dbo.dim_date
UNION ALL SELECT 'dim_equipment', COUNT(*) FROM dbo.dim_equipment
UNION ALL SELECT 'dim_location', COUNT(*) FROM dbo.dim_location
UNION ALL SELECT 'dim_operation_type', COUNT(*) FROM dbo.dim_operation_type
UNION ALL SELECT 'dim_operator', COUNT(*) FROM dbo.dim_operator
UNION ALL SELECT 'dim_pallet', COUNT(*) FROM dbo.dim_pallet
UNION ALL SELECT 'fact_warehouse_operations', COUNT(*) FROM dbo.fact_warehouse_operations;
```

![Рис. 4. Очищення дублікатів та контрольна перевірка COUNT(*) у HOPI_DWH_Lab4.](image_f323be.png)  
*Рис. 4. Очищення дублікатів та контрольна перевірка `COUNT(*)` у `HOPI_DWH_Lab4`: 6, 2, 12, 4, 6, 18 і 36 рядків.*

---

## 5. Аналітичні SQL-запити та результати

### Запит 1: Аналіз операцій за типом (БВ-1, БВ-4)

```sql
SELECT
    dot.operation_type,
    SUM(f.operation_count) AS operations,
    SUM(f.pallet_count) AS pallets,
    ROUND(AVG(f.duration_minutes), 2) AS avg_duration
FROM dbo.fact_warehouse_operations f
JOIN dbo.dim_operation_type dot
    ON f.operation_type_key = dot.operation_type_key
GROUP BY dot.operation_type;
```

| `operation_type` | `operations` | `pallets` | `avg_duration` (хв) |
| :--- | :---: | :---: | :---: |
| `PUTAWAY` | 18 | 18 | 10.81 |
| `RETRIEVAL` | 18 | 18 | 12.44 |

![Рис. 5. Результат Запиту 1 у Microsoft Fabric (SQL query 5, Результат 1).](image_f31ffd.png)  
*Рис. 5. Результат Запиту 1 у Microsoft Fabric (`SQL query 5`, Результат 1).*

### Запит 2: Порівняння ефективності обладнання та режиму виконання (БВ-3)

```sql
SELECT
    e.equipment_type,
    ot.execution_mode,
    COUNT(*) AS ops_count,
    ROUND(AVG(f.duration_minutes), 2) AS avg_duration_minutes,
    ROUND(SUM(f.duration_minutes), 2) AS total_minutes
FROM dbo.fact_warehouse_operations f
JOIN dbo.dim_equipment e ON f.equipment_key = e.equipment_key
JOIN dbo.dim_operation_type ot ON f.operation_type_key = ot.operation_type_key
GROUP BY e.equipment_type, ot.execution_mode;
```

| `equipment_type` | `execution_mode` | `ops_count` | `avg_duration_minutes` | `total_minutes` |
| :--- | :--- | :---: | :---: | :---: |
| `RETRAK` | `MANUAL` | 18 | 14.36 | 258.50 |
| `RETRAK` | `AUTOMATED` | 1 | 12.00 | 12.00 |
| `SYSTEMAK` | `AUTOMATED` | 17 | 8.71 | 148.00 |

### Запит 3: Аналіз продуктивності операторів і робочих змін (БВ-2)

```sql
SELECT
    o.full_name,
    o.shift,
    SUM(f.operation_count) AS total_operations,
    ROUND(AVG(f.duration_minutes), 2) AS avg_duration_minutes
FROM dbo.fact_warehouse_operations f
JOIN dbo.dim_operator o ON f.operator_key = o.operator_key
GROUP BY o.full_name, o.shift
ORDER BY avg_duration_minutes ASC;
```

| `full_name` | `shift` | `total_operations` | `avg_duration_minutes` |
| :--- | :--- | :---: | :---: |
| Оператор 1 | `DAY` | 6 | 8.17 |
| Оператор 5 | `DAY` | 6 | 8.92 |
| Оператор 3 | `DAY` | 6 | 9.58 |
| Оператор 2 | `NIGHT` | 6 | 13.92 |
| Оператор 6 | `NIGHT` | 6 | 14.58 |
| Оператор 4 | `NIGHT` | 6 | 14.58 |

### Запит 4: Завантаженість проходів складу (БВ-5)

```sql
SELECT
    dl.aisle_number,
    dot.operation_type,
    SUM(f.operation_count) AS operations,
    SUM(f.pallet_count) AS pallets
FROM dbo.fact_warehouse_operations f
JOIN dbo.dim_location dl
    ON f.location_key = dl.location_key
JOIN dbo.dim_operation_type dot
    ON f.operation_type_key = dot.operation_type_key
GROUP BY dl.aisle_number, dot.operation_type
ORDER BY dl.aisle_number;
```

| `aisle_number` | `operation_type` | `operations` | `pallets` |
| :---: | :--- | :---: | :---: |
| 12 | `PUTAWAY` / `RETRIEVAL` | 3 / 3 (разом 6) | 3 / 3 (разом 6) |
| 13 | `PUTAWAY` / `RETRIEVAL` | 3 / 3 (разом 6) | 3 / 3 (разом 6) |
| 14 | `PUTAWAY` / `RETRIEVAL` | 3 / 3 (разом 6) | 3 / 3 (разом 6) |
| 15 | `PUTAWAY` / `RETRIEVAL` | 3 / 3 (разом 6) | 3 / 3 (разом 6) |
| 16 | `PUTAWAY` / `RETRIEVAL` | 3 / 3 (разом 6) | 3 / 3 (разом 6) |
| 17 | `PUTAWAY` / `RETRIEVAL` | 3 / 3 (разом 6) | 3 / 3 (разом 6) |

![Рис. 6. Результат Запиту 4 у Microsoft Fabric (SQL query 5, Результат 2).](image_f3233f.png)  
*Рис. 6. Результат Запиту 4 у Microsoft Fabric (`SQL query 5`, Результат 2).*

---

## 6. Висновки

- У хмарному середовищі **Microsoft Fabric** успішно реалізовано аналітичну модель сховища даних для складської логістики компанії **HOPI s.r.o.** (`HOPI_Lakehouse` → `Load_HOPI_Data` → `HOPI_DWH_Lab4` → `HOPI_Lab4_Model` → Power BI Report).
- Проблему дублікатів у режимі *Append* повністю усунено за допомогою `ROW_NUMBER()` у T-SQL; контрольний `COUNT(*)` підтвердив чистоту всіх 7 таблиць (6, 2, 12, 4, 6, 18 і 36 рядків).
- Автоматизовані штабелери **`SYSTEMAK` (`AUTOMATED`)** виконують операції майже на **40% швидше**, ніж ручні річтраки **`RETRAK` (`MANUAL`)** (8,71 хв проти 14,36 хв у середньому).
- Навантаження між проходами складу № 12–17 та операторами розподілено рівномірно (по 6 операцій), «вузьких місць» не виявлено.