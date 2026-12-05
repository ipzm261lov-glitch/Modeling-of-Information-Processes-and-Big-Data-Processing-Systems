-- Лабораторна робота №3
-- Завантаження даних у виміри та таблицю фактів

-- 1. Завантаження виміру часу
INSERT INTO dim_date (
    date_key, full_date, day, month, quarter, year
)
SELECT DISTINCT
    TO_CHAR(start_time::date, 'YYYYMMDD')::INTEGER,
    start_time::date,
    EXTRACT(DAY FROM start_time)::INTEGER,
    EXTRACT(MONTH FROM start_time)::INTEGER,
    EXTRACT(QUARTER FROM start_time)::INTEGER,
    EXTRACT(YEAR FROM start_time)::INTEGER
FROM warehouse_operation;

-- 2. Завантаження виміру операторів
INSERT INTO dim_operator (operator_id, full_name, shift)
SELECT operator_id, full_name, shift
FROM operator;

-- 3. Завантаження виміру техніки
INSERT INTO dim_equipment (equipment_id, equipment_type)
SELECT equipment_id, equipment_type
FROM equipment;

-- 4. Завантаження виміру палет
INSERT INTO dim_pallet (pallet_id, barcode)
SELECT pallet_id, barcode
FROM pallet;

-- 5. Завантаження виміру адрес зберігання
INSERT INTO dim_location (
    location_id, aisle_number, level_number, position_number
)
SELECT
    location_id, aisle_number, level_number, position_number
FROM storage_location;

-- 6. Завантаження виміру типів операцій
INSERT INTO dim_operation_type (operation_type, execution_method)
SELECT DISTINCT
    wt.operation_type,
    wo.execution_method
FROM warehouse_task wt
JOIN warehouse_operation wo ON wo.task_id = wt.task_id;

-- 7. Завантаження центральної таблиці фактів
INSERT INTO fact_warehouse_operations (
    date_key,
    operator_key,
    equipment_key,
    pallet_key,
    location_key,
    operation_type_key,
    operation_count,
    pallet_count,
    duration_minutes
)
SELECT
    TO_CHAR(wo.start_time::date, 'YYYYMMDD')::INTEGER,
    dop.operator_key,
    de.equipment_key,
    dp.pallet_key,
    dl.location_key,
    dot.operation_type_key,
    1,
    1,
    EXTRACT(EPOCH FROM (wo.end_time - wo.start_time)) / 60.0
FROM warehouse_operation wo
JOIN warehouse_task wt
    ON wt.task_id = wo.task_id
JOIN dim_operator dop
    ON dop.operator_id = wt.operator_id
JOIN dim_equipment de
    ON de.equipment_id = wt.equipment_id
JOIN dim_pallet dp
    ON dp.pallet_id = wt.pallet_id
JOIN dim_location dl
    ON dl.location_id = wo.location_id
JOIN dim_operation_type dot
    ON dot.operation_type = wt.operation_type
   AND dot.execution_method = wo.execution_method;