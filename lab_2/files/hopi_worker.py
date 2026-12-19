import asyncio
from datetime import datetime
from pyzeebe import ZeebeWorker, create_insecure_channel

def banner(title, *lines):
    print("\n" + "=" * 50)
    print(f" {title}")
    print("=" * 50)
    for line in lines:
        print(line)
    print("=" * 50)

# 1. Service Task: record-oltp-operation
async def record_oltp_operation(
    operation_type: str = "PUTAWAY",
    operator_id: int = 1,
    equipment_type: str = "SYSTEMAK",
    pallet_barcode: str = "PLT-2026-0001",
    aisle_number: int = 12,
    duration_minutes: float = 8.5,
):
    op_id = f"OP-{datetime.now().strftime('%H%M%S')}"
    banner(
        "OLTP: ФІКСАЦІЯ ОПЕРАЦІЇ (warehouse_operation)",
        f"ID: {op_id} | Тип: {operation_type}",
        f"Техніка: {equipment_type} | Прохід: {aisle_number} | Час: {duration_minutes} хв",
    )
    return {
        "operationId": op_id,
        "oltpStatus": "COMPLETED",
        "duration_minutes": duration_minutes,
    }

# 2. Service Task: upload-csv-onelake
async def upload_csv_onelake(operationId: str = "OP-001"):
    files = [
        "dim_date.csv", "dim_equipment.csv", "dim_location.csv",
        "dim_operation_type.csv", "dim_operator.csv", "dim_pallet.csv",
        "fact_warehouse_operations.csv",
    ]
    banner(
        "ONELAKE: ЗАВАНТАЖЕННЯ CSV У HOPI_Lakehouse",
        f"Файлів завантажено: {len(files)}",
        f"Тригер операції: {operationId}",
    )
    return {"uploadedFilesCount": len(files), "lakehouseStatus": "UPLOADED"}

# 3. Service Task: run-dataflow-gen2
async def run_dataflow_gen2():
    banner(
        "FABRIC: DATAFLOW GEN2 (Load_HOPI_Data)",
        "Вирівнювання типів: duration_minutes -> Decimal",
        "Режим запису: Append",
    )
    return {"dataflowStatus": "SUCCEEDED", "rawFactRows": 38}

# 4. Service Task: check-row-counts
async def check_row_counts(rawFactRows: int = 36, expectedFactRows: int = 36):
    has_duplicates = rawFactRows > expectedFactRows
    banner(
        "КОНТРОЛЬНА ПЕРЕВІРКА COUNT(*)",
        f"Фактично рядків: {rawFactRows} | Очікувалось: {expectedFactRows}",
        f"Виявлено дублікати: {has_duplicates}",
    )
    return {"hasDuplicates": has_duplicates}

# 5. Service Task: load-star-schema
async def load_star_schema(hasDuplicates: bool = False):
    banner(
        "DWH: ОНОВЛЕННЯ STAR SCHEMA (HOPI_DWH_Lab4)",
        "Завантажено 6 вимірів + fact_warehouse_operations (36 рядків)",
        f"Очищення дублікатів виконувалось: {hasDuplicates}",
    )
    return {"dwhStatus": "READY", "factRowCount": 36}

# 6. Service Task: run-olap-queries
async def run_olap_queries():
    banner(
        "АНАЛІТИЧНІ SQL-ЗАПИТИ (БВ-1..БВ-5)",
        "PUTAWAY: 18 оп. (10.81 хв) | RETRIEVAL: 18 оп. (12.44 хв)",
        "SYSTEMAK (AUTOMATED): 8.71 хв | RETRAK (MANUAL): 14.36 хв",
        "Проходи 12-17: рівномірне навантаження (по 6 оп. на прохід)",
    )
    return {
        "putawayAvgMin": 10.81,
        "retrievalAvgMin": 12.44,
        "systemakAvgMin": 8.71,
        "retrakAvgMin": 14.36,
        "reportReady": True,
    }

async def main():
    channel = create_insecure_channel("localhost:26500")
    worker = ZeebeWorker(channel, name="hopi-dwh-worker")

    worker.task(task_type="record-oltp-operation")(record_oltp_operation)
    worker.task(task_type="upload-csv-onelake")(upload_csv_onelake)
    worker.task(task_type="run-dataflow-gen2")(run_dataflow_gen2)
    worker.task(task_type="check-row-counts")(check_row_counts)
    worker.task(task_type="load-star-schema")(load_star_schema)
    worker.task(task_type="run-olap-queries")(run_olap_queries)

    print("HOPI DWH Worker запущено (localhost:26500)...")
    await worker.work()

if __name__ == "__main__":
    asyncio.run(main())