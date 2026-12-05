-- Лабораторна робота №3
-- Демонстраційні дані для моделі складських операцій HOPI s.r.o.

-- Оператори
INSERT INTO operator (full_name, shift) VALUES
('Оператор 1', 'DAY'),
('Оператор 2', 'NIGHT'),
('Оператор 3', 'DAY');

-- Складська техніка
INSERT INTO equipment (equipment_type) VALUES
('SYSTEMAK'),
('RETRAK');

-- Палети
INSERT INTO pallet (barcode) VALUES
('PAL-0001'),
('PAL-0002'),
('PAL-0003'),
('PAL-0004'),
('PAL-0005'),
('PAL-0006');

-- Адреси зберігання: прохід / рівень / позиція
INSERT INTO storage_location
    (aisle_number, level_number, position_number)
VALUES
(12, 8, 4),
(12, 9, 2),
(13, 5, 7),
(13, 8, 1),
(14, 6, 3),
(14, 10, 5);

-- Завдання
INSERT INTO warehouse_task
    (pallet_id, operator_id, equipment_id, operation_type, status)
VALUES
(1, 1, 1, 'PUTAWAY', 'COMPLETED'),
(2, 1, 1, 'RETRIEVAL', 'COMPLETED'),
(3, 2, 2, 'PUTAWAY', 'COMPLETED'),
(4, 2, 2, 'RETRIEVAL', 'COMPLETED'),
(5, 3, 1, 'PUTAWAY', 'COMPLETED'),
(6, 3, 2, 'RETRIEVAL', 'COMPLETED');

-- Виконані складські операції
-- Для PUTAWAY location_id означає адресу призначення.
-- Для RETRIEVAL location_id означає адресу, звідки забирають палету.

INSERT INTO warehouse_operation
    (task_id, location_id, start_time, end_time, execution_method)
VALUES
(1, 1, '2026-11-10 08:00:00', '2026-11-10 08:08:00', 'AUTOMATED'),
(2, 2, '2026-11-10 08:15:00', '2026-11-10 08:23:00', 'AUTOMATED'),
(3, 3, '2026-11-10 09:00:00', '2026-11-10 09:14:00', 'AUTOMATED'),
(4, 4, '2026-11-10 09:20:00', '2026-11-10 09:34:00', 'AUTOMATED'),
(5, 5, '2026-11-11 10:00:00', '2026-11-11 10:09:00', 'MANUAL'),
(6, 6, '2026-11-11 10:20:00', '2026-11-11 10:32:00', 'AUTOMATED');