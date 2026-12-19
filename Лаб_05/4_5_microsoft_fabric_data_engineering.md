# Microsoft Fabric Data Engineering — Лабораторні роботи №4 та №5

**Тема:** Сховище даних, Power BI та ETL-потоки (SQL Pipeline і Dataflow Gen2)  
**Робочі області:** `HOPI_Lab4_DWH`, `Lab5_StudentRating_ETL`  
**Сховище (Warehouse):** `dwh_lab5`  
**Дата виконання:** 18 грудня 2026 р.

---

## 1. Мета роботи та результати

У межах лабораторних робіт побудовано семантичну модель «Зірка» та аналітичний звіт Power BI на основі сховища Microsoft Fabric, а також реалізовано, перевірено й налагоджено два підходи ETL-обробки даних: **SQL Pipeline** (`PL_Warehouse_Lab5_ETL`) і **Dataflow Gen2** (`DF_Warehouse_Lab5_ETL`) для сховища `dwh_lab5`.

У результаті виконання потоку Dataflow Gen2 вхідний тестовий набір із **41 рядка** (36 базових + 5 штучно внесених дефектів) розділено на два цільових потоки:

| Цільова таблиця | Кількість рядків | Схема та призначення |
| :--- | :---: | :--- |
| `dbo.fact_warehouse_operations_df` | **36** | Валідні записи (10 колонок: 9 типу `Int64`, 1 типу `Decimal` — `duration_minutes`) |
| `dbo.ETL_ErrorRows_df` | **5** | Відхилені рядки у текстовому форматі зі стовпцем причини відхилення `RejectReason` |

---

## 2. Модель даних та Power BI звіт (`HOPI_Lab4_DWH`)

Робоча область `HOPI_Lab4_DWH` об’єднує Lakehouse (`HOPI_Lakehouse`), Warehouse (`HOPI_DWH_Lab4`), потік даних (`Load_HOPI_Data`), семантичну модель (`HOPI_Lab4_Model`) та папку зі звітом Power BI (`Report`).

![Рис. 1. Склад робочої області HOPI_Lab4_DWH у середовищі Microsoft Fabric.](image_f2ac1b.png)  
*Рис. 1. Склад робочої області HOPI_Lab4_DWH у середовищі Microsoft Fabric.*

### Семантична модель (Star Schema)

Центральна таблиця фактів `fact_warehouse_operations` пов’язана відношеннями «багато-до-одного» (`*:1`) із шістьма таблицями вимірів: `dim_date`, `dim_equipment`, `dim_location`, `dim_operation_type`, `dim_operator` та `dim_pallet`.

![Рис. 2. Схема «Зірка» семантичної моделі HOPI_Lab4_Model.](image_f2a7a4.png)  
*Рис. 2. Схема «Зірка» семантичної моделі HOPI_Lab4_Model.*

### Аналітичний звіт Power BI

На дашборді візуалізовано кількість `pallet_key` за типом операції (`PUTAWAY` / `RETRIEVAL`), розподіл кількості `pallet_key` за операторами (`operator_id` від 1 до 6), загальну тривалість операцій (**418,50**) та динаміку `duration_minutes` по датах (10–15 травня).

![Рис. 3. Аналітичний звіт Power BI на основі моделі HOPI_Lab4_Model.](image_f24a02.png)  
*Рис. 3. Аналітичний звіт Power BI на основі моделі HOPI_Lab4_Model.*

---

## 3. Робоча область Lab5 та генерація дефектів (`Notebook_1`)

Робоча область `Lab5_StudentRating_ETL` містить Lakehouse (`lh_lab5_csv`), Warehouse (`dwh_lab5`), PySpark-ноутбук (`Notebook_1`), конвеєр (`PL_Warehouse_Lab5_ETL`) і потік даних (`DF_Warehouse_Lab5_ETL`).

![Рис. 4. Елементи робочої області Lab5_StudentRating_ETL із успішним статусом виконання конвеєра та потоку даних.](image_f2abba.png)  
*Рис. 4. Елементи робочої області Lab5_StudentRating_ETL із успішним статусом виконання конвеєра та потоку даних.*

Для тестування логіки перевірки якості даних (Data Quality) у `Notebook_1` до базових 36 рядків додано 5 штучних дефектів (`NULL` у FK, orphan FK, нечисловий тип, від’ємна тривалість та дублікат `fact_id / grain`):

```python
import shutil, os, pandas as pd

base_dir = "/lakehouse/default/Files/lab5_source/my_var/baseline"
test_dir = "/lakehouse/default/Files/lab5_source/my_var_test"

for f in os.listdir(base_dir):
    if f.endswith(".csv"):
        shutil.copy2(os.path.join(base_dir, f), os.path.join(test_dir, f))

fact_path = os.path.join(test_dir, "fact_warehouse_operations.csv")
df = pd.read_csv(fact_path)

defects = pd.DataFrame([
    {**df.iloc[0].to_dict(), "fact_id": 1001, "operator_key": None},         # 1. NULL у FK
    {**df.iloc[1].to_dict(), "fact_id": 1002, "location_key": 999999},       # 2. Orphan FK
    {**df.iloc[2].to_dict(), "fact_id": 1003, "duration_minutes": "abc"},    # 3. Нечисловий тип
    {**df.iloc[3].to_dict(), "fact_id": 1004, "duration_minutes": -5},       # 4. Від'ємна тривалість
    df.iloc[4].to_dict()                                                     # 5. Дублікат fact_id / grain
])

pd.concat([df, defects], ignore_index=True).to_csv(fact_path, index=False)
print(f"OK! baseline={len(df)}, test={len(df)+len(defects)}")
```

![Рис. 5. Код і результат виконання Notebook_1: OK! baseline=36, test=41.](image_f2a85e.png)  
*Рис. 5. Код і результат виконання Notebook_1: `OK! baseline=36, test=41`.*

---

## 4. SQL Pipeline (`PL_Warehouse_Lab5_ETL`)

Конвеєр реалізує послідовність завантаження CSV у staging (`Copy_Fact_To_Stg`), перевірку якості (`Script_QualityGate`) і завантаження валідних даних (`Script_Load_Valid_Facts`), а у гілці помилки — логування (`Script_Log_Failure`) та зупинку (`Fail`).

![Рис. 6. Схема конвеєра PL_Warehouse_Lab5_ETL у Microsoft Fabric.](image_f2a038.png)  
*Рис. 6. Схема конвеєра PL_Warehouse_Lab5_ETL у Microsoft Fabric.*

---

## 5. Архітектура та код Dataflow Gen2 (`DF_Warehouse_Lab5_ETL`)

Потік у Power Query побудовано з чітким розділенням на етапи читання, валідації та маршрутизації даних у дві таблиці сховища `dwh_lab5`:

| Запит | Призначення та логіка | Призначення даних (Destination) |
| :--- | :--- | :--- |
| `stg_fact_raw` | Вихідний запит із сирими даними операцій складу (41 рядок, 10 колонок). | Проміжний (без вивантаження у таблицю). |
| `fact_checked` | Конвертація числових типів через `Number.From` із локаллю `"en-US"` та додавання колонки перевірки `RejectReason`. | Проміжний етап валідації (41 рядок, 11 колонок). |
| `df_valid_facts` | Фільтрація валідних записів за умовою `[RejectReason] = null` (36 рядків) і типізація колонок. | `dwh_lab5` → `dbo.fact_warehouse_operations_df` (метод: Заменить). |
| `df_rejected_rows` | Фільтрація дефектних записів: `Table.SelectRows(Источник, each ([RejectReason] <> null))` (5 рядків). | `dwh_lab5` → `dbo.ETL_ErrorRows_df` (типи: Текст, метод: Заменить). |

### 5.1. Вихідні дані — `stg_fact_raw`

```powerquery
Table.PromoteHeaders(#"Измененный тип столбца", [PromoteAllScalars = true])
```

![Рис. 7. Запит stg_fact_raw: 10 колонок, 41 рядок.](image_f24d4e.png)  
*Рис. 7. Запит `stg_fact_raw`: 10 колонок, 41 рядок.*

### 5.2. Валідація — `fact_checked`

```powerquery
Table.TransformColumnTypes(Table.AddColumn(Источник, "RejectReason", each let ...), ...)
```

![Рис. 8. Запит fact_checked із доданим стовпцем RejectReason (приклад: DUPLICATE_GRAIN).](image_f24da9.png)  
*Рис. 8. Запит `fact_checked` із доданим стовпцем `RejectReason` (приклад: `DUPLICATE_GRAIN`).*

### 5.3. Валідні дані — `df_valid_facts`

Після фільтрації та видалення допоміжного стовпця `RejectReason` залишаються 36 валідних рядків (9 колонок `Int64` та 1 колонка `Decimal`).

![Рис. 9. Запит df_valid_facts: 10 колонок, 36 валідних рядків.](image_f24e01.png)  
*Рис. 9. Запит `df_valid_facts`: 10 колонок, 36 валідних рядків.*

### 5.4. Відхилені рядки — `df_rejected_rows`

```powerquery
Table.SelectRows(Источник, each ([RejectReason] <> null))
```

![Рис. 10. Запит df_rejected_rows: 11 колонок, 5 дефектних рядків (5.0, 1001.0, 1003.0, 1004.0, 5.0).](image_f24e3f.png)  
*Рис. 10. Запит `df_rejected_rows`: 11 колонок, 5 дефектних рядків (`5.0`, `1001.0`, `1003.0`, `1004.0`, `5.0`).*

---

## 6. Аналіз помилок, налагодження та SQL-перевірка

Під час перших запусків у журналі *Последние запуски* фіксувався загальний статус «Сбой», а SQL-перевірка у `dwh_lab5` повертала помилку `Invalid object name 'dbo.fact_warehouse_operations_df'`. Виявлено дві ключові причини:

1. **Відсутність фільтрації на початковому етапі:** запит `df_rejected_rows` спочатку містив усі 41 рядок джерела. Після додавання кроку `Table.SelectRows` залишилися рівно 5 дефектних рядків (`5.0`, `1001.0`, `1003.0`, `1004.0`, `5.0`).
2. **Зайвий проміжний запит `my_var`:** у журналі запуску від 18.12.2026, 5:27:48 PM усі робочі таблиці (`stg_fact_raw`, `fact_checked`, `df_valid_facts`, `df_rejected_rows`) отримали статус «Выполнено». Єдиним джерелом збою виявився залишковий запит `my_var`. Його видалення дозволило завершити потік успішно.

### Контрольна перевірка SQL у `dwh_lab5`

```sql
SELECT COUNT(*) AS df_valid FROM dbo.fact_warehouse_operations_df;
SELECT RejectReason, COUNT(*) AS df_rejected FROM dbo.ETL_ErrorRows_df GROUP BY RejectReason;
```

![Рис. 11. Результат виконання контрольного SQL-запиту 1 у dwh_lab5: df_valid = 36.](image_f2ba43.png)  
*Рис. 11. Результат виконання контрольного SQL-запиту 1 у `dwh_lab5`: `df_valid = 36`.*

![Рис. 12. Результат виконання контрольного SQL-запиту 2 у dwh_lab5: NULL_FK (1), NEGATIVE_VALUE (1), INVALID_TYPE (1), DUPLICATE_GRAIN (2).](image_f2ba86.png)  
*Рис. 12. Результат виконання контрольного SQL-запиту 2 у `dwh_lab5`: `NULL_FK` (1), `NEGATIVE_VALUE` (1), `INVALID_TYPE` (1), `DUPLICATE_GRAIN` (2).*

---

## 7. Порівняння підходів: SQL Pipeline vs Dataflow Gen2

| Критерій | SQL Pipeline (`PL_Warehouse_Lab5_ETL`) | Dataflow Gen2 (`DF_Warehouse_Lab5_ETL`) |
| :--- | :--- | :--- |
| **Інструмент розробки** | Pipeline + T-SQL (скрипти / збережені процедури) | Power Query (візуальний інтерфейс + мова M) |
| **Цільові таблиці** | `dbo.fact_warehouse_operations` та таблиця помилок SQL | `dbo.fact_warehouse_operations_df` та `dbo.ETL_ErrorRows_df` |
| **Логіка валідації** | SQL-умови (`WHERE`, `TRY_CAST`, `CASE`) | Умовні стовпці (`RejectReason`) та фільтрація рядків |
| **Конвертація типів** | `CAST` / `TRY_CAST` на рівні рушія Warehouse | `Table.TransformColumnTypes` / `Number.From` із локаллю `"en-US"` |
| **Обробка помилок** | Перенесення помилкових записів SQL-запитом | Розділення потоку на `df_valid_facts` (36) та `df_rejected_rows` (5) |
| **Налагодження** | Повідомлення T-SQL (рядки, коди помилок) | Покроковий перегляд у Power Query та журнал *Последние запуски* |

---

## 8. Висновки

- **SQL Pipeline** доцільно використовувати для великих обсягів даних і складної реляційної логіки, де критична продуктивність безпосередньо всередині рушія сховища `dwh_lab5`.
- **Dataflow Gen2** забезпечує зручну візуальну підготовку та очищення «сирих» файлів (робота з локаллю `"en-US"`, маркування помилок `RejectReason`) без необхідності писати складний T-SQL код.
- **Практичний урок з експлуатації:** у Dataflow Gen2 необхідно видаляти або вимикати зайві проміжні запити (як-от `my_var`), оскільки навіть один неуспішний допоміжний запит переводить увесь запуск у статус «Сбой».