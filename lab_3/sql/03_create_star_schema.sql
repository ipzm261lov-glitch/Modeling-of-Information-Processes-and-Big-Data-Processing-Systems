-- Лабораторна робота №3
-- Створення багатовимірної моделі Star Schema

-- Вимір часу
CREATE TABLE dim_date (
    date_key INTEGER PRIMARY KEY,
    full_date DATE NOT NULL,
    day INTEGER NOT NULL,
    month INTEGER NOT NULL,
    quarter INTEGER NOT NULL,
    year INTEGER NOT NULL
);

-- Вимір оператора
CREATE TABLE dim_operator (
    operator_key SERIAL PRIMARY KEY,
    operator_id INTEGER NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    shift VARCHAR(20) NOT NULL
);

-- Вимір складської техніки
CREATE TABLE dim_equipment (
    equipment_key SERIAL PRIMARY KEY,
    equipment_id INTEGER NOT NULL,
    equipment_type VARCHAR(20) NOT NULL
);

-- Вимір палети
CREATE TABLE dim_pallet (
    pallet_key SERIAL PRIMARY KEY,
    pallet_id INTEGER NOT NULL,
    barcode VARCHAR(50) NOT NULL
);

-- Вимір адреси зберігання
CREATE TABLE dim_location (
    location_key SERIAL PRIMARY KEY,
    location_id INTEGER NOT NULL,
    aisle_number INTEGER NOT NULL,
    level_number INTEGER NOT NULL,
    position_number INTEGER NOT NULL
);

-- Вимір типу операції
CREATE TABLE dim_operation_type (
    operation_type_key SERIAL PRIMARY KEY,
    operation_type VARCHAR(20) NOT NULL,
    execution_method VARCHAR(20) NOT NULL
);

-- Центральна таблиця фактів
-- Один запис відповідає одній виконаній операції з однією палетою.

CREATE TABLE fact_warehouse_operations (
    fact_id SERIAL PRIMARY KEY,
    date_key INTEGER NOT NULL REFERENCES dim_date(date_key),
    operator_key INTEGER NOT NULL REFERENCES dim_operator(operator_key),
    equipment_key INTEGER NOT NULL REFERENCES dim_equipment(equipment_key),
    pallet_key INTEGER NOT NULL REFERENCES dim_pallet(pallet_key),
    location_key INTEGER NOT NULL REFERENCES dim_location(location_key),
    operation_type_key INTEGER NOT NULL
        REFERENCES dim_operation_type(operation_type_key),

    operation_count INTEGER NOT NULL DEFAULT 1,
    pallet_count INTEGER NOT NULL DEFAULT 1,
    duration_minutes NUMERIC(10, 2) NOT NULL
);