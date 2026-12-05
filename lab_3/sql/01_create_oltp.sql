-- Лабораторна робота №3
-- Створення початкової OLTP-моделі складських операцій HOPI s.r.o.

CREATE TABLE operator (
    operator_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    shift VARCHAR(20) NOT NULL
);

CREATE TABLE equipment (
    equipment_id SERIAL PRIMARY KEY,
    equipment_type VARCHAR(20) NOT NULL
        CHECK (equipment_type IN ('SYSTEMAK', 'RETRAK'))
);

CREATE TABLE pallet (
    pallet_id SERIAL PRIMARY KEY,
    barcode VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE storage_location (
    location_id SERIAL PRIMARY KEY,
    aisle_number INTEGER NOT NULL,
    level_number INTEGER NOT NULL,
    position_number INTEGER NOT NULL,
    UNIQUE (aisle_number, level_number, position_number)
);

CREATE TABLE warehouse_task (
    task_id SERIAL PRIMARY KEY,
    pallet_id INTEGER NOT NULL REFERENCES pallet(pallet_id),
    operator_id INTEGER NOT NULL REFERENCES operator(operator_id),
    equipment_id INTEGER NOT NULL REFERENCES equipment(equipment_id),
    operation_type VARCHAR(20) NOT NULL
        CHECK (operation_type IN ('PUTAWAY', 'RETRIEVAL')),
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('COMPLETED', 'CANCELLED', 'IN_PROGRESS'))
);

CREATE TABLE warehouse_operation (
    operation_id SERIAL PRIMARY KEY,
    task_id INTEGER NOT NULL UNIQUE
        REFERENCES warehouse_task(task_id),
    location_id INTEGER NOT NULL
        REFERENCES storage_location(location_id),
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP NOT NULL,
    execution_method VARCHAR(20) NOT NULL
        CHECK (execution_method IN ('AUTOMATED', 'MANUAL')),
    CHECK (end_time >= start_time)
);
