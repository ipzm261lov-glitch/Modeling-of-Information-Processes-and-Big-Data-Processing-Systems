-- Лабораторна робота №3
-- Аналітичні запити до сховища даних HOPI s.r.o.

-- 1. Аналіз операцій за типом:
-- кількість операцій, палет та середня тривалість.

SELECT
    dot.operation_type,
    SUM(f.operation_count) AS operations,
    SUM(f.pallet_count) AS pallets,
    ROUND(AVG(f.duration_minutes), 2) AS avg_duration
FROM fact_warehouse_operations f
JOIN dim_operation_type dot
    ON f.operation_type_key = dot.operation_type_key
GROUP BY dot.operation_type;


-- 2. Порівняння складської техніки:
-- кількість операцій, середня та загальна тривалість.

SELECT
    de.equipment_type,
    COUNT(*) AS operations,
    ROUND(AVG(f.duration_minutes), 2) AS avg_duration,
    SUM(f.duration_minutes) AS total_duration
FROM fact_warehouse_operations f
JOIN dim_equipment de
    ON f.equipment_key = de.equipment_key
GROUP BY de.equipment_type;


-- 3. Аналіз виконаних операцій за операторами:
-- кількість операцій, палет та середня тривалість.

SELECT
    dop.full_name,
    COUNT(*) AS operations,
    SUM(f.pallet_count) AS pallets,
    ROUND(AVG(f.duration_minutes), 2) AS avg_duration
FROM fact_warehouse_operations f
JOIN dim_operator dop
    ON f.operator_key = dop.operator_key
GROUP BY dop.full_name
ORDER BY operations DESC;