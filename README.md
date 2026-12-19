# Modeling-of-Information-Processes-and-Big-Data-Processing-Systems
## BPMN

## Рішення для процесу найму
<img width="5298" height="1716" alt="Quick Start Human Tasks" src="https://github.com/user-attachments/assets/c5c1e5b7-5023-45c6-b945-33592662c0af" />

## Hopi_warehouse_etl_process
<img width="7830" height="3600" alt="Quick Start Microservices" src="https://github.com/ipzm261lov-glitch/Modeling-of-Information-Processes-and-Big-Data-Processing-Systems/blob/main/lab_2/hopi_warehouse_etl_process.png" />

## OLTP ERD
<img width="1355" height="738" alt="OLTP ERD" src="https://github.com/user-attachments/assets/c78d635e-e3a7-4bfc-8cc0-38daa1978920" />

## Star Schema
<img width="962" height="1310" alt="Star Schema" src="https://github.com/user-attachments/assets/77f5f8fd-21f5-47ae-8735-b70dc9cd8519" />

# Modeling of Information Processes and Big Data Processing Systems

Репозиторій містить виконані лабораторні роботи з моделювання інформаційних процесів, BPMN 2.0, OLTP/DWH проєктування та аналітики даних (**HOPI s.r.o.**).

## 📑 Зміст (Лабораторні роботи)

| № | Тема / Процес | Папка | Матеріали / Схеми | Звіт (PDF) |
|---|---|---|---|---|
| 1 | Моделювання BPMN 2.0 у Camunda Modeler | [`lab_1`](./lab_1) | [Сертифікат Camunda](./lab_1/certificate-iw28298yuhdj-1791497559.pdf) • [BPMN (PNG)](./lab_1/hopi_warehouse_etl_process.png) | [PDF](./lab_1/Звіт%20Лабораторна%201%20—%20Моделювання%20BPMN%202.0%20у%20Camunda%20Modeler.pdf) |
| 2 | HOPI Warehouse Operations & Fabric DWH ETL (Camunda 8) | [`lab_2`](./lab_2) | [`files/`](./lab_2/files) • [BPMN](./lab_2/hopi_warehouse_etl_process.bpmn) | [Відкрити папку](./lab_2) |
| 3 | Багатовимірне моделювання (OLTP ERD & Star Schema) | [`lab_3`](./lab_3) | [`sql/`](./lab_3/sql) • [OLTP ERD](./lab_3/OLTP%20ERD.png) • [Star Schema](./lab_3/Star%20Schema.png) | [Відкрити папку](./lab_3) |
| 4 | Сховище даних / DWH (Star Schema) | [`Лаб_04`](./Лаб_04) | [`lab4_csv/`](./Лаб_04/lab4_csv) • [BPMN](./Лаб_04/hopi_warehouse_etl_process.bpmn) | [Відкрити папку](./Лаб_04) |
| 5 | Аналітика / ETL та візуалізація | [`Лаб_05`](./Лаб_05) | — | [Відкрити папку](./Лаб_05) |

---

## 🔄 BPMN-схема процесу (`HOPI_warehouse_etl_process`)

![HOPI Warehouse ETL Process](./lab_1/hopi_warehouse_etl_process.png)

---

## 🗄 Архітектура даних (`lab_3`)

<details>
<summary><b>Розгорнути OLTP ERD та Star Schema</b></summary>

### OLTP ERD
![OLTP ERD](./lab_3/OLTP%20ERD.png)

### Star Schema
![Star Schema](./lab_3/Star%20Schema.png)

</details>

---

## 📊 Результати Лабораторної роботи №4 (`Лаб_04`)
<details>
<summary><b>Розгорнути схему та ключові результати ЛР №4</b></summary>

- **Модель:** OLTP → Star Schema (`6` вимірів + `fact_warehouse_operations`)
- **Дані:** CSV-набори у папці [`lab4_csv/`](./Лаб_04/lab4_csv)
- **Статус:** Завантажено, дублікати очищено (`T-SQL ROW_NUMBER`)

</details>

## 📈 Результати Лабораторної роботи №5 (`Лаб_05`)
<details>
<summary><b>Розгорнути аналітику та результати ЛР №5</b></summary>

- **Аналітичні запити (БВ-1..БВ-5):**
  - `PUTAWAY`: 18 оп. (10.81 хв) | `RETRIEVAL`: 18 оп. (12.44 хв)
  - `SYSTEMAK (AUTOMATED)`: 8.71 хв | `RETRAK (MANUAL)`: 14.36 хв

</details>
