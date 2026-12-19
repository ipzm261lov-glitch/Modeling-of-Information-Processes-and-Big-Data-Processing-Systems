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

Репозиторій містить виконані лабораторні роботи з моделювання інформаційних процесів, BPMN 2.0, OLTP/DWH проєктування та аналітики даних (HOPI s.r.o.).

## 📑 Зміст (Лабораторні роботи)

| № | Тема / Процес | Папка | Звіт (MD) | PDF |
|---|---|---|---|---|
| 1 | Рішення для процесу найму (BPMN) | [`lab_1`](./lab_1) | — | — |
| 2 | HOPI Warehouse Operations & Fabric DWH ETL (Camunda 8) | [`lab_2`](./lab_2) | [Відкрити](./lab_2) | [PDF](./lab_2) |
| 3 | Проєктування та реалізація | [`lab_3`](./lab_3) | [Відкрити](./lab_3) | — |
| 4 | Сховище даних / DWH (Star Schema) | [`Лаб_04`](./Лаб_04) | [Звіт ЛР №4](./Лаб_04/README.md) | [PDF](./Лаб_04/) |
| 5 | Аналітика / ETL та візуалізація | [`Лаб_05`](./Лаб_05) | [Звіт ЛР №5](./Лаб_05/README.md) | [PDF](./Лаб_05/) |

---

## 📊 Результати Лабораторної роботи №4 (`Лаб_04`)
<details>
<summary><b>Розгорнути схему та ключові результати ЛР №4</b></summary>

- **Модель:** OLTP → Star Schema (`6` вимірів + `fact_warehouse_operations`)
- **Статус:** Завантажено, дублікати очищено (`T-SQL ROW_NUMBER`)

<!-- Встав сюди посилання на картинку результату з папки Лаб_04 -->
<!-- ![Результат ЛР 4](./Лаб_04/result.png) -->

</details>

## 📈 Результати Лабораторної роботи №5 (`Лаб_05`)
<details>
<summary><b>Розгорнути аналітику та результати ЛР №5</b></summary>

- **Аналітичні запити (БВ-1..БВ-5):**
  - `PUTAWAY`: 18 оп. (10.81 хв) | `RETRIEVAL`: 18 оп. (12.44 хв)
  - `SYSTEMAK (AUTOMATED)`: 8.71 хв | `RETRAK (MANUAL)`: 14.36 хв

<!-- Встав сюди посилання на картинку/графік з папки Лаб_05 -->
<!-- ![Результат ЛР 5](./Лаб_05/dashboard.png) -->

</details>
