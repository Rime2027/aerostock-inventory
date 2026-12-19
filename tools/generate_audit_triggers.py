"""根据业务表元数据生成13张业务表的INSERT/UPDATE/DELETE审计触发器SQL。

用法：python tools/generate_audit_triggers.py sql/04_audit_triggers.sql
输出目标：sql/04_audit_triggers.sql

v1.0 审计规则：
  - 每次新增、实际发生字段变化的修改、删除各写一条日志；
  - UPDATE 前后各字段均相同（<=>）时不写日志，避免空变更噪声；
  - audit_source: app=业务操作, sample=演示种子样例, seed=初始化数据；
    seed 脚本通过会话变量 @audit_source 标记来源，正常应用写入默认为 app；
  - operator_name 保留 MySQL 当前会话用户（角色账号）；operator_account 记录应用设置的
    实际后台登录账号 @audit_account，无后台会话的种子/直连SQL为 NULL；
  - changed_fields 仅对实际 UPDATE 记录被改动的列名（逗号分隔）。
"""

from __future__ import annotations

from pathlib import Path
import sys


TABLES = {
    "factory": (["factory_id"], ["factory_id", "factory_name", "manager_name"]),
    "workshop": (["workshop_id"], ["workshop_id", "factory_id", "director_name", "address", "phone"]),
    "warehouse": (["warehouse_id"], ["warehouse_id", "factory_id", "warehouse_name", "manager_name", "phone"]),
    "worker": (["worker_id"], ["worker_id", "workshop_id", "worker_name", "age", "gender", "job_type", "employment_status", "hire_date", "leave_date"]),
    "product_category": (["category_id"], ["category_id", "category_name"]),
    "part_category": (["category_id"], ["category_id", "category_name"]),
    "product": (["product_id"], ["product_id", "category_id", "product_name", "price"]),
    "workshop_product": (["workshop_id", "product_id"], ["workshop_id", "product_id"]),
    "part": (["part_id"], ["part_id", "category_id", "part_name", "weight", "price"]),
    "workshop_part": (["workshop_id", "part_id"], ["workshop_id", "part_id"]),
    "product_part": (["product_id", "part_id"], ["product_id", "part_id", "quantity"]),
    "product_stock": (["warehouse_id", "product_id"], ["warehouse_id", "product_id", "quantity"]),
    "part_stock": (["warehouse_id", "part_id"], ["warehouse_id", "part_id", "quantity"]),
}


def cols_sql(row: str, columns: list[str]) -> str:
    return ", ".join(f"'{col}', {row}.`{col}`" for col in columns)


def key_sql(row: str, pk: list[str]) -> str:
    if len(pk) == 1:
        return f"CONCAT({row}.`{pk[0]}`)"
    return "CONCAT(" + ", '|', ".join(f"{row}.`{col}`" for col in pk) + ")"


def changed_condition(columns: list[str]) -> str:
    """MySQL NULL-safe equality for every tracked column."""
    return " AND ".join(f"OLD.`{col}` <=> NEW.`{col}`" for col in columns)


def changed_fields_sql(columns: list[str]) -> str:
    """Comma separated names of columns whose values changed (NULL -> skipped by CONCAT_WS)."""
    items = ", ".join(f"IF(NOT (OLD.`{col}` <=> NEW.`{col}`), '{col}', NULL)" for col in columns)
    return f"CONCAT_WS(',', {items})"


def trigger_name(table: str, op: str) -> str:
    return f"trg_audit_{table}_{op.lower()}"


def build_sql() -> str:
    lines = [
        "-- ============================================================",
        "-- 当前版审计日志触发器：13张业务表 × INSERT/UPDATE/DELETE = 39个AFTER触发器",
        "-- 执行顺序：01_create_drone_inventory.sql → 本脚本 → 02_seed_demo_data.sql → 03_users_and_permissions.sql",
        "-- 用法：mysql -u root -p --default-character-set=utf8mb4 drone_inventory < 本文件",
        "-- 日志表audit_log不由触发器自我记录，避免递归；日志写入使用定义者root权限。",
        "-- 每条日志：表名、操作、业务主键、数据库角色账号、实际后台账号、来源、实际变化列、时间、旧值JSON、新值JSON。",
        "-- UPDATE仅在至少一个字段实际变化时记录（NULL安全比较），无变化的UPDATE不产生日志。",
        "-- audit_source由会话变量@audit_source决定：app(默认业务)/sample(演示样例)/seed(初始化)。",
        "-- operator_account取NULLIF(@audit_account,'')：应用每次连接设置为当前BuildAdmin登录名；未设置时为NULL。",
        "-- ============================================================",
        "",
        "USE `drone_inventory`;",
        "SET NAMES utf8mb4;",
        "",
    ]
    for table in TABLES:
        for event in ("insert", "update", "delete"):
            lines.append(f"DROP TRIGGER IF EXISTS `{trigger_name(table, event)}`;")
    lines += ["", "DELIMITER $$", ""]
    for table, (pk, columns) in TABLES.items():
        old_json = "JSON_OBJECT(" + cols_sql("OLD", columns) + ")"
        new_json = "JSON_OBJECT(" + cols_sql("NEW", columns) + ")"
        lines += [
            f"-- {table} 表：新增 / 修改 / 删除日志",
            f"CREATE TRIGGER `{trigger_name(table, 'insert')}` AFTER INSERT ON `{table}` FOR EACH ROW",
            "INSERT INTO `audit_log`",
            "  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)",
            f"VALUES ('{table}','INSERT',{key_sql('NEW', pk)},SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,NULL,{new_json})$$",
            "",
            f"CREATE TRIGGER `{trigger_name(table, 'update')}` AFTER UPDATE ON `{table}` FOR EACH ROW",
            "BEGIN",
            f"  IF NOT ({changed_condition(columns)}) THEN",
            "    INSERT INTO `audit_log`",
            "      (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)",
            f"    VALUES ('{table}','UPDATE',{key_sql('NEW', pk)},SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),{changed_fields_sql(columns)},{old_json},{new_json});",
            "  END IF;",
            "END$$",
            "",
            f"CREATE TRIGGER `{trigger_name(table, 'delete')}` AFTER DELETE ON `{table}` FOR EACH ROW",
            "INSERT INTO `audit_log`",
            "  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)",
            f"VALUES ('{table}','DELETE',{key_sql('OLD', pk)},SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,{old_json},NULL)$$",
            "",
        ]
    lines += ["DELIMITER ;", ""]
    return "\n".join(lines)


if __name__ == "__main__":
    assert len(TABLES) == 13
    assert sum(len(cols) for _, cols in TABLES.values()) == 48
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else None
    if target is None:
        print("未指定输出文件，仅校验元数据。")
    else:
        target.parent.mkdir(parents=True, exist_ok=True)
        with target.open("w", encoding="utf-8", newline="\n") as f:
            f.write(build_sql())
        print(f"已生成：{target}")
