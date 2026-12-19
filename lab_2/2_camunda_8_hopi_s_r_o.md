# Звіт про виконання лабораторної роботи № 2

**Тема:** Автоматизація бізнес-процесу складських операцій та ETL/ELT-конвеєра аналітичного сховища даних у **Camunda 8**  
**Підприємство / кейс:** HOPI s.r.o. — Warehouse Operations & Microsoft Fabric DWH ETL  
**Середовище:** Camunda 8.10 (`c8run`), Camunda Modeler, Camunda Operate, Camunda Tasklist, VS Code, Python (`pyzeebe` / `hopi_worker.py`)  
**Дата оновлення:** 18 грудня 2026 р.

---

## 1. Мета роботи
Розробити, налаштувати та повністю автоматизувати виконувану BPMN-модель процесу складських операцій (**PUTAWAY / RETRIEVAL**) та ETL/ELT-конвеєра (**Microsoft Fabric Lakehouse / DWH**) у середовищі **Camunda 8** із використанням:
- ексклюзивних шлюзів із FEEL-виразами;
- сервісних задач (`Service Task`) та зовнішнього Python-воркера (`hopi_worker.py`);
- призначених для користувача задач (`User Task`) та графічної форми **Camunda Form**;
- моніторингу виконання у **Camunda Operate** та роботи з задачами у **Camunda Tasklist**.

---

## 2. Опис процесу та архітектури
Процес **`hopi_warehouse_etl_process.bpmn`** (`HOPI Warehouse Operations & Fabric DWH ETL`) розділено на три логічні доріжки (lanes):

1. **Складські операції (OLTP):**
   - *Зареєструвати завдання (`warehouse_task`)* — **User Task** із прив’язаною формою **`Form_RegisterTask`**.
   - Шлюз *«Тип операції?»* — розгалуження за змінною `operation_type` (`PUTAWAY` / `RETRIEVAL`).
   - *PUTAWAY: Розміщення палети (SYSTEMAK / RETRAK)* — **User Task**.
   - *RETRIEVAL: Вилучення палети (SYSTEMAK / RETRAK)* — **User Task**.
   - *Зафіксувати операцію (`warehouse_operation`)* — **Service Task**.

2. **ETL/ELT (Microsoft Fabric):**
   - *Завантажити 7 CSV у HOPI_Lakehouse (OneLake)* — **Service Task**.
   - *Dataflow Gen2: Load_HOPI_Data (вирівнювання типів)* — **Service Task**.
   - *Контрольна перевірка `COUNT(*)`* — **Service Task**.
   - Шлюз *«Є дублікати (Append)?»* — перевірка наявності дублікатів.
   - *Очистити дублікати (T-SQL `ROW_NUMBER`)* — **User Task** (виконується у гілці «Так»).

3. **Аналітика (`HOPI_DWH_Lab4`):**
   - *Оновити Star Schema (6 вимірів + fact)* — **Service Task**.
   - *Виконати аналітичні SQL-запити (БВ-1..БВ-5)* — **Service Task**.
   - *Сформувати звіт ефективності складу* — **User Task**.
   - Завершальна подія: *Цикл аналітики завершено*.

---

## 3. Створення та прив’язка Camunda Form (`register_task.form`)
Для виконання технічної вимоги щодо використання графічних форм користувача у **Camunda Modeler** створено файл **`register_task.form`** та прив’язано його до початкової задачі **`Зареєструвати завдання (warehouse_task)`**.

### 3.1. Параметри форми
- **Файл форми:** `register_task.form`
- **Form ID:** `Form_RegisterTask`
- **Тип прив’язки у BPMN:** `Camunda Form` (`Binding: latest`)

### 3.2. Поля форми та мапінг змінних процесу
| № | Тип компонента | Назва поля (Field label) | Ключ змінної (Key) | Додаткові параметри / значення |
|---|---|---|---|---|
| 1 | Select | Тип операції | `operation_type` | Static options: `PUTAWAY` (`PUTAWAY`), `RETRIEVAL` (`RETRIEVAL`) |
| 2 | Text field | Тип техніки | `equipment_type` | Наприклад, `SYSTEMAK` / `RETRAK` |
| 3 | Text field | Штрих-код палети | `pallet_barcode` | Наприклад, `PLT-2026-0001` |
| 4 | Number | Номер проходу | `aisle_number` | Ціле число (наприклад, `12`) |
| 5 | Number | ID оператора | `operator_id` | Ціле число (наприклад, `1`) |
| 6 | Number | Тривалість (хв) | `duration_minutes` | Десяткове число (наприклад, `8.71`) |

### 3.3. Усунення попереджень лінтера Camunda Modeler
- До прив’язки форми у панелі **Problems** відображалося **5** жовтих попереджень `A <User Task> should have a defined <Form>` (по одному на кожну задачу користувача).
- Після створення `register_task.form` та вказання `Form ID = Form_RegisterTask` у властивостях задачі **«Зареєструвати завдання (warehouse_task)»** помилок залишилося **`0`**, а кількість попереджень лінтера зменшилася з **`5` до `4`** (решта попереджень не блокують деплой і виконання процесу).

---

## 4. Деплой та верифікація виконання

### 4.1. Повний прохід процесу (Camunda Operate)
- **Версія моделі:** `Version 3`
- **Process Instance Key:** `2251799813759650`
- **Час виконання:** `2026-12-18 09:09:34` — `2026-12-18 09:19:21`
- **Статус:** Успішно завершено (`Цикл аналітики завершено`), усі сервісні задачі опрацьовано воркером `hopi_worker.py`.
- **Ключові перевірені змінні:** `aisle_number = 12`, `dataflowStatus = "SUCCEEDED"`, `duration_minutes = 8.71`.

### 4.2. Верифікація Camunda Form у Tasklist (Version 4)
- Після збереження та деплою **`hopi_warehouse_etl_process.bpmn`** і **`register_task.form`** у локальне середовище `c8run` (повідомлення `Process definition deployed`) запущено новий екземпляр процесу **`Version 4`**.
- **Tasklist Instance Key:** `2251799813768184`
- **Час створення задачі:** `18 Dec 2026, 10:59 AM`
- **Результат перевірки:** замість стандартної таблиці ключ–значення задача **«Зареєструвати завдання (warehouse_task)»** успішно відкрилася у вигляді графічної форми **`Form_RegisterTask`** з коректним відображенням усіх 6 полів:
  - `Тип операції`: **`PUTAWAY`** (випадаючий список);
  - `Тип техніки`: **`SYSTEMAK`**;
  - `Штрих-код палети`: **`PLT-2026-0001`**;
  - `Номер проходу`: **`12`**;
  - `ID оператора`: **`1`**;
  - `Тривалість (хв)`: **`8.71`**.

---

## 5. Висновки
У ході лабораторної роботи № 2 успішно спроєктовано, задеплоєно та протестовано наскрізний процес **`HOPI Warehouse Operations & Fabric DWH ETL`** у **Camunda 8**:
1. Модель **`hopi_warehouse_etl_process.bpmn`** успішно валідується без критичних помилок (`0 errors`) та розгортається у кластер `c8run`.
2. Створено й інтегровано графічну форму **`register_task.form`** (`Form_RegisterTask`), що повністю відповідає вимозі використання **Camunda Forms** і підтверджено роботою в **Tasklist** на екземплярі `2251799813768184` (**Version 4**).
3. Підтверджено повне автоматизоване виконання сервісних задач і ETL/ELT-конвеєра через Python-воркер (`hopi_worker.py`) з коректним логуванням змінних у **Camunda Operate** (`2251799813759650`).

---

### Рекомендовані скріншоти для фінального PDF-звіту
1. BPMN-схема у **Camunda Modeler** після прив’язки `Form_RegisterTask` (`0` помилок, `4` попередження, `Process definition deployed`).
2. Відкрита форма **`register_task.form`** у **Camunda Tasklist** (екземпляр `2251799813768184`, вкладка `Task`).
3. Діаграма виконання екземпляра **`2251799813768184`** (Version 4, вкладка `Process`).
4. Завершений екземпляр **`2251799813759650`** у **Camunda Operate** зі списком змінних.