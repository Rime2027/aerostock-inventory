"""生成无人机库存数据库第五版（当前版）演示数据SQL。

用法：python tools/generate_demo_data.py sql/02_seed_demo_data.sql

当前版保留原题所需的库存数据库：13张业务表 + audit_log日志表。库存只由
product_stock、part_stock两个余额表表示，由管理员手工/批量更新；不创建
生产工单或库存流水。04_audit_triggers.sql中的39个触发器只记录增删改日志，
不会自动修改库存。执行种子脚本前必须先建好日志触发器和audit_log表。
"""

from __future__ import annotations

from collections import Counter
from datetime import date
from decimal import Decimal
from pathlib import Path
import sys


FACTORIES = [
    ("SZ-F01", "深圳工厂", "陈志远"),
    ("EZ-F01", "鄂州工厂", "周海峰"),
    ("XA-F01", "西安工厂", "赵明远"),
]

# 新增一款行业机DJI Matrice 5T，因此产品类别除了消费级外增加行业级。
PRODUCT_CATEGORIES = [(1, "消费级无人机"), (2, "行业级无人机")]

PART_CATEGORIES = [
    (1, "动力系统"),
    (2, "飞控与导航"),
    (3, "云台相机"),
    (4, "电池系统"),
    (5, "机身结构件"),
    (6, "通信与图传"),
    (7, "其他"),
]

# 每座工厂两个车间：整机总装（101/201/301）、综合零部件（102/202/302）。
WORKSHOPS = [
    ("SZ-101", "SZ-F01", "林建国", "广东省深圳市南山区无人机产业园1号厂房", "0755-88001001"),
    ("SZ-102", "SZ-F01", "黄伟", "广东省深圳市南山区无人机产业园2号厂房", "0755-88001002"),
    ("EZ-201", "EZ-F01", "刘强", "湖北省鄂州市临空经济区智能制造园1号厂房", "0711-88002001"),
    ("EZ-202", "EZ-F01", "胡斌", "湖北省鄂州市临空经济区智能制造园2号厂房", "0711-88002002"),
    ("XA-301", "XA-F01", "王磊", "陕西省西安市高新区航空产业园1号厂房", "029-88003001"),
    ("XA-302", "XA-F01", "高翔", "陕西省西安市高新区航空产业园2号厂房", "029-88003002"),
]

# 每厂一个成品仓WH01、一个零部件仓WH02。
WAREHOUSES = [
    ("SZ-WH01", "SZ-F01", "深圳成品仓", "张敏", "0755-88001101"),
    ("SZ-WH02", "SZ-F01", "深圳零部件仓", "李娜", "0755-88001102"),
    ("EZ-WH01", "EZ-F01", "鄂州成品仓", "孙涛", "0711-88002101"),
    ("EZ-WH02", "EZ-F01", "鄂州零部件仓", "周婷", "0711-88002102"),
    ("XA-WH01", "XA-F01", "西安成品仓", "马超", "029-88003101"),
    ("XA-WH02", "XA-F01", "西安零部件仓", "田甜", "029-88003102"),
]

WORKERS = [
    ("261001", "SZ-101", "张伟", 28, "男", "装配工"),
    ("261002", "SZ-101", "李芳", 32, "女", "质检员"),
    ("261003", "SZ-101", "王强", 35, "男", "装配工"),
    ("261004", "SZ-102", "刘勇", 30, "男", "电机装配工"),
    ("261005", "SZ-102", "陈静", 27, "女", "质检员"),
    ("261006", "SZ-102", "杨帆", 33, "男", "测试员"),
    ("261007", "EZ-201", "蒋涛", 34, "男", "装配工"),
    ("261008", "EZ-201", "彭丽", 31, "女", "质检员"),
    ("261009", "EZ-201", "何军", 38, "男", "装配工"),
    ("261010", "EZ-202", "周鹏", 30, "男", "电子装配工"),
    ("261011", "EZ-202", "王梅", 28, "女", "质检员"),
    ("261012", "EZ-202", "李俊", 36, "男", "设备调试员"),
    ("261013", "XA-301", "马俊", 35, "男", "装配工"),
    ("261014", "XA-301", "田静", 30, "女", "质检员"),
    ("261015", "XA-301", "冯涛", 39, "男", "装配工"),
    ("261016", "XA-302", "程浩", 33, "男", "电子装配工"),
    ("261017", "XA-302", "白露", 29, "女", "测试员"),
    ("261018", "XA-302", "邓超", 31, "男", "焊工"),
]

# 在职员工的入职日期。六位工号继续保持每车间3名在职员工。
WORKER_HIRE_DATES = {
    "261001": "2019-03-12", "261002": "2020-07-01", "261003": "2021-05-20",
    "261004": "2022-02-14", "261005": "2023-04-06", "261006": "2021-09-01",
    "261007": "2020-11-16", "261008": "2022-06-20", "261009": "2019-08-05",
    "261010": "2021-03-01", "261011": "2023-02-13", "261012": "2020-09-14",
    "261013": "2019-06-10", "261014": "2021-08-23", "261015": "2022-10-08",
    "261016": "2020-05-18", "261017": "2023-03-27", "261018": "2022-07-11",
}

# 三名历史离职员工：档案保留，离职日期有值，不再计入在职人数。
# 他们在职时每厂各一名，使三地工厂的离职统计也有可演示的数据。
FORMER_WORKERS = [
    ("261019", "SZ-101", "赵宇", 34, "男", "装配工", "离职", "2022-03-15", "2026-08-31"),
    ("261020", "EZ-202", "周敏", 29, "女", "质检员", "离职", "2023-05-08", "2026-10-16"),
    ("261021", "XA-301", "孙浩", 38, "男", "焊工", "离职", "2021-04-01", "2026-11-28"),
]

# 完整员工数据：(工号, 车间, 姓名, 年龄, 性别, 工种, 在职状态, 入职日期, 离职日期)
ALL_WORKERS = [
    (worker_id, workshop_id, name, age, gender, job_type, "在职", WORKER_HIRE_DATES[worker_id], None)
    for worker_id, workshop_id, name, age, gender, job_type in WORKERS
] + FORMER_WORKERS

# 11款消费级 + 1款行业级DJI Matrice 5T。行业机官方价57488元（DJI官方发布/商城）。
PRODUCTS = [
    (1001, 1, "DJI Avata 360", Decimal("2788.00")),
    (1002, 1, "DJI Avata 2", Decimal("2539.00")),
    (1003, 1, "DJI Mini 4 Pro", Decimal("4788.00")),
    (1004, 1, "DJI Mini 5 Pro", Decimal("4788.00")),
    (1005, 1, "DJI Neo", Decimal("1099.00")),
    (1006, 1, "DJI Neo 2", Decimal("1499.00")),
    (1007, 1, "DJI Mavic 3 Pro", Decimal("12499.00")),
    (1008, 1, "DJI Mavic 4 Pro", Decimal("13888.00")),
    (1009, 1, "DJI Air 3S", Decimal("6988.00")),
    (1010, 1, "DJI Lito 1", Decimal("1999.00")),
    (1011, 1, "DJI Flip", Decimal("2228.00")),
    (1012, 2, "DJI Matrice 5T", Decimal("57488.00")),
]

# 12种零件 = 原有10种调整后的清单 + 2个Matrice 5T特有零件。
# 2008仅Avata系列使用；2005仅Mavic系列使用；2011、2012仅Matrice 5T使用。
PARTS = [
    (2001, 1, "无刷电机", Decimal("78.00"), Decimal("32.00")),
    (2002, 1, "低噪螺旋桨", Decimal("18.00"), Decimal("5.00")),
    (2003, 2, "飞控主板", Decimal("45.00"), Decimal("80.00")),
    (2004, 3, "广角云台相机", Decimal("160.00"), Decimal("140.00")),
    (2005, 3, "Mavic系列-专用零件", Decimal("95.00"), Decimal("110.00")),
    (2006, 4, "智能电池", Decimal("220.00"), Decimal("160.00")),
    (2007, 5, "机臂组件", Decimal("28.00"), Decimal("10.00")),
    (2008, 5, "Avata系列-专用零件", Decimal("24.00"), Decimal("6.00")),
    (2009, 6, "高清图传模块", Decimal("32.00"), Decimal("55.00")),
    (2010, 7, "其他零部件", Decimal("20.00"), Decimal("3.00")),
    (2011, 3, "Matrice系列-专用零件1", Decimal("180.00"), Decimal("260.00")),
    (2012, 2, "Matrice系列-专用零件2", Decimal("35.00"), Decimal("120.00")),
]

# 深圳总装SZ-101生产全部12款；鄂州EZ-201、西安XA-301只生产其余7款消费机。
# 因此只在深圳生产的是两个系列共4款 + 新增行业机Matrice 5T，共5款。
SHENZHEN_ONLY_IDS = {1001, 1002, 1007, 1008, 1012}
ALL_PRODUCT_IDS = [row[0] for row in PRODUCTS]
NON_SHENZHEN_ONLY_IDS = [pid for pid in ALL_PRODUCT_IDS if pid not in SHENZHEN_ONLY_IDS]
WORKSHOP_PRODUCTS = {
    "SZ-101": ALL_PRODUCT_IDS,
    "EZ-201": NON_SHENZHEN_ONLY_IDS,
    "XA-301": NON_SHENZHEN_ONLY_IDS,
}

# 通用8种：三个地区制造，且被其余7款通用消费机全部使用。
# 深圳特有4种：Mavic系列-专用零件2005、Avata系列-专用零件2008、
# Matrice系列-专用零件1/2（2011/2012）。
COMMON_PART_IDS = [2001, 2002, 2003, 2004, 2006, 2007, 2009, 2010]
SHENZHEN_ONLY_PART_IDS = [2005, 2008, 2011, 2012]
WORKSHOP_PARTS = {
    "SZ-102": [2001, 2002, 2003, 2004, 2005, 2006, 2007, 2008, 2009, 2010, 2011, 2012],
    "EZ-202": COMMON_PART_IDS,
    "XA-302": COMMON_PART_IDS,
}


def _core_bom() -> list[tuple[int, int]]:
    """通用8种零件：全部12款机型的基础BOM。"""
    return [(2001, 4), (2002, 4), (2003, 1), (2004, 1), (2006, 1), (2007, 4), (2009, 1), (2010, 1)]


BOMS = {
    1001: _core_bom()[:5] + [(2007, 4), (2008, 4), (2009, 1), (2010, 1)],  # Avata系列专用零件
    1002: _core_bom()[:5] + [(2007, 4), (2008, 4), (2009, 1), (2010, 1)],
    1003: _core_bom(),
    1004: _core_bom(),
    1005: _core_bom(),
    1006: _core_bom(),
    1007: [(2001, 4), (2002, 4), (2003, 1), (2004, 1), (2005, 1), (2006, 1), (2007, 4), (2009, 1), (2010, 1)],  # Mavic系列专用零件
    1008: [(2001, 4), (2002, 4), (2003, 1), (2004, 1), (2005, 2), (2006, 1), (2007, 4), (2009, 1), (2010, 1)],
    1009: _core_bom(),
    1010: _core_bom(),
    1011: _core_bom(),
    1012: _core_bom() + [(2011, 1), (2012, 1)],  # Matrice系列专用零件1/2各1
}

# 最终库存余额：直接INSERT这两张表，不再有流水/触发器。
# 成品：原有11款各在三个成品仓，Matrice5T仅在深圳成品仓，共34条588件。
PRODUCT_STOCKS = {
    "SZ-WH01": [(1001, 30), (1002, 24), (1003, 10), (1004, 14), (1005, 80),
                (1006, 56), (1007, 5), (1008, 6), (1009, 4), (1010, 12), (1011, 20), (1012, 12)],
    "EZ-WH01": [(1001, 8), (1002, 10), (1003, 42), (1004, 36), (1005, 18),
                (1006, 16), (1007, 3), (1008, 4), (1009, 9), (1010, 28), (1011, 45)],
    "XA-WH01": [(1001, 6), (1002, 6), (1003, 8), (1004, 4), (1005, 12),
                (1006, 10), (1007, 12), (1008, 8), (1009, 18), (1010, 6), (1011, 6)],
}
# 零件：SZ-WH02有全部12种（含4种特有）；EZ-WH02、XA-WH02只有8种通用零件，共28条4690件。
PART_STOCKS = {
    "SZ-WH02": [(2001, 240), (2002, 260), (2003, 120), (2004, 90), (2005, 45),
                (2006, 150), (2007, 420), (2008, 260), (2009, 130), (2010, 500),
                (2011, 60), (2012, 80)],
    "EZ-WH02": [(2001, 180), (2002, 200), (2003, 90), (2004, 60), (2006, 70),
                (2007, 300), (2009, 100), (2010, 300)],
    "XA-WH02": [(2001, 100), (2002, 120), (2003, 90), (2004, 45), (2006, 60),
                (2007, 280), (2009, 100), (2010, 240)],
}


def sql_literal(value: object) -> str:
    if value is None:
        return "NULL"
    if isinstance(value, Decimal):
        return str(value)
    if isinstance(value, int):
        return str(value)
    return "'" + str(value).replace("\\", "\\\\").replace("'", "''") + "'"


def insert_block(table: str, columns: list[str], rows: list[tuple]) -> str:
    cols = ", ".join(f"`{c}`" for c in columns)
    vals = ["  (" + ", ".join(sql_literal(v) for v in row) + ")" for row in rows]
    return f"INSERT INTO `{table}` ({cols}) VALUES\n" + ",\n".join(vals) + ";"


def build_sql() -> str:
    wp_rows = [(w, p) for w, ids in WORKSHOP_PRODUCTS.items() for p in ids]
    wpt_rows = [(w, p) for w, ids in WORKSHOP_PARTS.items() for p in ids]
    pp_rows = [(p, part, qty) for p, items in BOMS.items() for part, qty in items]
    ps_rows = [(wh, p, qty) for wh, items in PRODUCT_STOCKS.items() for p, qty in items]
    pts_rows = [(wh, p, qty) for wh, items in PART_STOCKS.items() for p, qty in items]
    return "\n".join([
        "-- ============================================================",
        "-- 无人机工厂库存数据库：当前版演示数据（精简库存版）",
        "-- 运行环境：MySQL 8.0；请先执行 01_create_drone_inventory.sql，再执行 04_audit_triggers.sql。",
        "-- 表：13张业务表 + 1张audit_log。不包含生产工单、库存流水；库存余额在product_stock、part_stock直接维护。",
        "-- 日志：04_audit_triggers.sql的39个触发器记录13张业务表的增删改；本脚本的写入会产生初始INSERT日志。",
        "-- 产品：11款消费级 + 1款行业级DJI Matrice 5T（仅深圳生产）。",
        "-- 零件：12种；4种深圳特有零件命名为系列名-专用零件，8种通用零件三地均可制造。",
        "-- 生产：SZ-101全部12款；EZ-201/XA-301各仅其余7款消费机。",
        "-- 产品名称/价格参考DJI官网2026-12；其余为课程设计模拟数据。",
        "-- 重要：会先清空13张业务表及audit_log；仅用于本课程演示库。",
        "-- ============================================================",
        "",
        "USE `drone_inventory`;",
        "SET NAMES utf8mb4;",
        "TRUNCATE TABLE `audit_log`;",
        "SET FOREIGN_KEY_CHECKS = 0;",
        "TRUNCATE TABLE `part_stock`;",
        "TRUNCATE TABLE `product_stock`;",
        "TRUNCATE TABLE `product_part`;",
        "TRUNCATE TABLE `workshop_product`;",
        "TRUNCATE TABLE `workshop_part`;",
        "TRUNCATE TABLE `worker`;",
        "TRUNCATE TABLE `part`;",
        "TRUNCATE TABLE `product`;",
        "TRUNCATE TABLE `warehouse`;",
        "TRUNCATE TABLE `workshop`;",
        "TRUNCATE TABLE `part_category`;",
        "TRUNCATE TABLE `product_category`;",
        "TRUNCATE TABLE `factory`;",
        "SET FOREIGN_KEY_CHECKS = 1;",
        "",
        "-- 初始化数据产生的287条INSERT触发器日志标记为seed，UI默认只看业务操作。",
        "SET @audit_source = 'seed';",
        "SET @audit_account = NULL;",
        "START TRANSACTION;",
        "",
        "-- 三座工厂",
        insert_block("factory", ["factory_id", "factory_name", "manager_name"], FACTORIES),
        "",
        "-- 产品类别：消费级无人机、行业级无人机",
        insert_block("product_category", ["category_id", "category_name"], PRODUCT_CATEGORIES),
        "",
        "-- 七类零件类别",
        insert_block("part_category", ["category_id", "category_name"], PART_CATEGORIES),
        "",
        "-- 每厂两个车间",
        insert_block("workshop", ["workshop_id", "factory_id", "director_name", "address", "phone"], WORKSHOPS),
        "",
        "-- 每厂两个仓库，WH=Warehouse",
        insert_block("warehouse", ["warehouse_id", "factory_id", "warehouse_name", "manager_name", "phone"], WAREHOUSES),
        "",
        "-- 员工：6个车间各3名在职，共18名在职；另有3名历史离职员工（261019～261021），共21条档案",
        insert_block("worker", ["worker_id", "workshop_id", "worker_name", "age", "gender", "job_type", "employment_status", "hire_date", "leave_date"], ALL_WORKERS),
        "",
        "-- 12款产品：前11款消费级(category=1)，1012 DJI Matrice 5T行业级(category=2)",
        insert_block("product", ["product_id", "category_id", "product_name", "price"], PRODUCTS),
        "",
        "-- 整机生产范围：SZ-101全部12款，EZ-201与XA-301各7款，共26条",
        insert_block("workshop_product", ["workshop_id", "product_id"], wp_rows),
        "",
        "-- 12种零件，含Mavic系列-专用零件、Avata系列-专用零件、Matrice系列-专用零件1/2",
        insert_block("part", ["part_id", "category_id", "part_name", "weight", "price"], PARTS),
        "",
        "-- 零件制造范围：SZ-102全部12种；EZ-202、XA-302各8种通用零件，共28条",
        insert_block("workshop_part", ["workshop_id", "part_id"], wpt_rows),
        "",
        "-- 简化BOM：12款产品，共102条",
        insert_block("product_part", ["product_id", "part_id", "quantity"], pp_rows),
        "",
        "-- 产品库存余额：34条、588件；只有原有11款均布三个成品仓，Matrice5T仅深圳有货",
        insert_block("product_stock", ["warehouse_id", "product_id", "quantity"], ps_rows),
        "",
        "-- 零件库存余额：28条、4690件；特有4种仅深圳库存，通用8种三地都有",
        insert_block("part_stock", ["warehouse_id", "part_id", "quantity"], pts_rows),
        "",
        "COMMIT;",
        "",
        "-- 生成 INSERT、UPDATE、DELETE 三类日志的演示记录：临时工人261999仅用于留日志，随后删除，不保留业务数据。",
        "SET @audit_source = 'sample';",
        "INSERT INTO `worker` (`worker_id`,`workshop_id`,`worker_name`,`age`,`gender`,`job_type`,`employment_status`,`hire_date`,`leave_date`)",
        "VALUES ('261999','SZ-102','日志演示员',26,'男','测试员','在职','2024-06-03',NULL);",
        "UPDATE `worker` SET `job_type`='装配工' WHERE `worker_id`='261999';",
        "DELETE FROM `worker` WHERE `worker_id`='261999';",
        "SET @audit_source = NULL;",
        "SET @audit_account = NULL;",
        "",
    ])


def validate_source() -> None:
    factory_ids = {r[0] for r in FACTORIES}
    assert factory_ids == {"SZ-F01", "EZ-F01", "XA-F01"}
    assert all(r[1] in factory_ids for r in WORKSHOPS + WAREHOUSES)
    workshop_ids = {r[0] for r in WORKSHOPS}
    warehouse_ids = {r[0] for r in WAREHOUSES}
    assert len(WORKSHOPS) == 6 and len(WAREHOUSES) == 6
    assert len(WORKERS) == 18 and len(ALL_WORKERS) == 21
    assert all(r[1] in workshop_ids for r in ALL_WORKERS)
    assert [r[0] for r in ALL_WORKERS] == [str(i) for i in range(261001, 261022)]
    assert len({r[0] for r in ALL_WORKERS}) == 21
    active_workers = [r for r in ALL_WORKERS if r[6] == "在职"]
    former_workers = [r for r in ALL_WORKERS if r[6] == "离职"]
    assert active_workers == [r + ("在职", WORKER_HIRE_DATES[r[0]], None) for r in WORKERS]
    assert Counter(r[1] for r in active_workers) == {w: 3 for w in workshop_ids}
    assert len(active_workers) == 18 and len(former_workers) == 3
    workshop_factory = {r[0]: r[1] for r in WORKSHOPS}
    assert Counter(workshop_factory[r[1]] for r in former_workers) == {fid: 1 for fid in factory_ids}
    assert all(18 <= r[3] <= 65 and r[4] in {"男", "女"} and r[5] for r in ALL_WORKERS)
    as_of = date(2026, 12, 19)
    for r in ALL_WORKERS:
        assert r[6] in {"在职", "离职"}
        hire = date.fromisoformat(r[7])
        assert hire <= as_of
        if r[6] == "在职":
            assert r[8] is None
        else:
            assert r[8] is not None
            leave = date.fromisoformat(r[8])
            assert hire <= leave <= as_of

    product_ids = {r[0] for r in PRODUCTS}
    part_ids = {r[0] for r in PARTS}
    assert len(PRODUCTS) == 12 and len(PARTS) == 12
    assert [r[2] for r in PRODUCTS][-1] == "DJI Matrice 5T"
    assert PRODUCTS[-1][1] == 2 and all(r[1] == 1 for r in PRODUCTS[:-1])
    assert {r[1] for r in PARTS} == {1, 2, 3, 4, 5, 6, 7}
    assert [r[2] for r in PARTS] == [
        "无刷电机", "低噪螺旋桨", "飞控主板", "广角云台相机", "Mavic系列-专用零件", "智能电池",
        "机臂组件", "Avata系列-专用零件", "高清图传模块", "其他零部件", "Matrice系列-专用零件1", "Matrice系列-专用零件2",
    ]

    # 整机生产范围
    assert SHENZHEN_ONLY_IDS == {1001, 1002, 1007, 1008, 1012}
    assert WORKSHOP_PRODUCTS["SZ-101"] == ALL_PRODUCT_IDS
    assert WORKSHOP_PRODUCTS["EZ-201"] == NON_SHENZHEN_ONLY_IDS == WORKSHOP_PRODUCTS["XA-301"]
    assert NON_SHENZHEN_ONLY_IDS == [1003, 1004, 1005, 1006, 1009, 1010, 1011]
    assert Counter(p for ids in WORKSHOP_PRODUCTS.values() for p in ids) == {
        p: (1 if p in SHENZHEN_ONLY_IDS else 3) for p in product_ids
    }

    # 零件制造范围与专属件
    assert WORKSHOP_PARTS["SZ-102"] == sorted(part_ids)
    assert WORKSHOP_PARTS["EZ-202"] == COMMON_PART_IDS == WORKSHOP_PARTS["XA-302"]
    assert set(COMMON_PART_IDS) | set(SHENZHEN_ONLY_PART_IDS) == part_ids
    assert set(COMMON_PART_IDS).isdisjoint(SHENZHEN_ONLY_PART_IDS)
    assert len(COMMON_PART_IDS) == 8 and len(SHENZHEN_ONLY_PART_IDS) == 4
    usage = Counter(pid for items in BOMS.values() for pid, _ in items)
    assert set(usage) == part_ids
    expected_usage = {2005: 2, 2008: 2, 2011: 1, 2012: 1}
    assert usage == {**{p: 12 for p in COMMON_PART_IDS}, **expected_usage}
    assert set(BOMS) == product_ids
    assert sum(len(v) for v in BOMS.values()) == 102
    assert {len(v) for v in BOMS.values()} == {8, 9, 10}
    assert Counter(len(v) for v in BOMS.values()) == {10: 1, 9: 4, 8: 7}
    # 专属零件只被深圳专属机型使用；通用零件被所有机型使用。
    only_used_by = {
        2005: {1007, 1008},
        2008: {1001, 1002},
        2011: {1012},
        2012: {1012},
    }
    for part, models in only_used_by.items():
        actual = {pid for pid, items in BOMS.items() if part in {p for p, _ in items}}
        assert actual == models, (part, actual)
    for part in COMMON_PART_IDS:
        assert all(part in {p for p, _ in items} for items in BOMS.values())
    # 配套规则A：每个总装车间所产机型的BOM零件均可在本厂制造。
    wf = {w: f for w, f, *_ in WORKSHOPS}
    pairs = {(w, p) for w, ids in WORKSHOP_PRODUCTS.items() for p in ids}
    made = {(w, p) for w, ids in WORKSHOP_PARTS.items() for p in ids}
    for ws, prod in pairs:
        local_parts = {p for w, p in made if wf[w] == wf[ws]}
        assert {p for p, _ in BOMS[prod]} <= local_parts, (ws, prod)
    # 配套规则B：每个零部件车间制造的零件都被本厂生产的至少一款机型使用。
    for ws, part in made:
        local_products = {p for w, p in pairs if wf[w] == wf[ws]}
        assert any(part in {q for q, _ in BOMS[p]} for p in local_products), (ws, part)

    # 成本
    costs = {r[0]: r[4] for r in PARTS}
    for pid, _, name, price in PRODUCTS:
        cost = sum(costs[part] * qty for part, qty in BOMS[pid])
        assert cost < price, (name, cost, price)

    # 成品库存
    assert set(PRODUCT_STOCKS) == {"SZ-WH01", "EZ-WH01", "XA-WH01"}
    prod_stock_count = Counter(pid for items in PRODUCT_STOCKS.values() for pid, _ in items)
    assert prod_stock_count == {**{p: 3 for p in product_ids if p != 1012}, 1012: 1}
    assert PRODUCT_STOCKS["SZ-WH01"][-1] == (1012, 12)
    assert sum(q for items in PRODUCT_STOCKS.values() for _, q in items) == 588
    # 零件库存
    assert set(PART_STOCKS) == {"SZ-WH02", "EZ-WH02", "XA-WH02"}
    part_stock_count = Counter(pid for items in PART_STOCKS.values() for pid, _ in items)
    assert part_stock_count == {**{p: 3 for p in COMMON_PART_IDS}, **{p: 1 for p in SHENZHEN_ONLY_PART_IDS}}
    assert {pid for pid, _ in PART_STOCKS["SZ-WH02"]} == part_ids
    assert {pid for pid, _ in PART_STOCKS["EZ-WH02"]} == set(COMMON_PART_IDS)
    assert {pid for pid, _ in PART_STOCKS["XA-WH02"]} == set(COMMON_PART_IDS)
    assert sum(q for items in PART_STOCKS.values() for _, q in items) == 4690
    # 库存档次校验（人工指定）
    assert sum(q for _, q in PRODUCT_STOCKS["SZ-WH01"]) == 273
    assert sum(q for _, q in PRODUCT_STOCKS["EZ-WH01"]) == 219
    assert sum(q for _, q in PRODUCT_STOCKS["XA-WH01"]) == 96
    assert sum(q for _, q in PART_STOCKS["SZ-WH02"]) == 2355
    assert sum(q for _, q in PART_STOCKS["EZ-WH02"]) == 1300
    assert sum(q for _, q in PART_STOCKS["XA-WH02"]) == 1035


def print_summary() -> None:
    print("当前版（精简库存版）演示数据：")
    print(f"  工厂{len(FACTORIES)}，车间{len(WORKSHOPS)}，仓库{len(WAREHOUSES)}，员工档案{len(ALL_WORKERS)}（在职{len(WORKERS)}，离职{len(FORMER_WORKERS)}）")
    print(f"  产品类别{len(PRODUCT_CATEGORIES)}，零件类别{len(PART_CATEGORIES)}，产品{len(PRODUCTS)}，零件{len(PARTS)}")
    print(f"  整机生产{sum(len(v) for v in WORKSHOP_PRODUCTS.values())}，零件制造{sum(len(v) for v in WORKSHOP_PARTS.values())}，BOM{sum(len(v) for v in BOMS.values())}")
    print(f"  产品库存{sum(len(v) for v in PRODUCT_STOCKS.values())}条/{sum(q for v in PRODUCT_STOCKS.values() for _, q in v)}件")
    print(f"  零件库存{sum(len(v) for v in PART_STOCKS.values())}条/{sum(q for v in PART_STOCKS.values() for _, q in v)}件")
    print("\n产品BOM（模拟成本）：")
    costs = {r[0]: r[4] for r in PARTS}
    for pid, _, name, price in PRODUCTS:
        items = BOMS[pid]
        cost = sum(costs[part] * qty for part, qty in items)
        print(f"  {pid} {name:<18} 种类{len(items):2d} 件数{sum(q for _, q in items):2d} 成本{cost:8.2f} 售价{price:8.2f} 毛利率{(price-cost)/price*100:5.1f}%")
    print("总记录数：", sum([len(FACTORIES), len(WORKSHOPS), len(WAREHOUSES), len(ALL_WORKERS), len(PRODUCT_CATEGORIES), len(PART_CATEGORIES), len(PRODUCTS), len(PARTS), sum(len(v) for v in WORKSHOP_PRODUCTS.values()), sum(len(v) for v in WORKSHOP_PARTS.values()), sum(len(v) for v in BOMS.values()), sum(len(v) for v in PRODUCT_STOCKS.values()), sum(len(v) for v in PART_STOCKS.values())]))


if __name__ == "__main__":
    validate_source()
    print_summary()
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else None
    if target is None:
        print("\n未指定输出文件，仅校验源数据。")
    else:
        target.parent.mkdir(parents=True, exist_ok=True)
        with target.open("w", encoding="utf-8", newline="\n") as handle:
            handle.write(build_sql())
        print(f"\n已生成：{target}")
