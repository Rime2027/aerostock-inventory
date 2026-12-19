-- ============================================================
-- 无人机工厂库存数据库：三个中文业务账户及权限（当前版）
-- 仅用于本机课程演示，真实环境请更换强密码并妥善保管。
-- 执行顺序：01建表 → 04审计触发器 → 02演示数据 → 本脚本。
-- 执行账号：需要CREATE USER、GRANT权限的root等管理账号。
-- ============================================================

-- 清理本课程旧版英文业务账号及本脚本可能已建的同名账号，保证恰好这3个业务账号。
DROP USER IF EXISTS 'drone_admin'@'localhost', 'drone_operator'@'localhost', 'drone_viewer'@'localhost';
DROP USER IF EXISTS '超级管理员'@'localhost', '管理员'@'localhost', '只读用户'@'localhost';

-- 1. 超级管理员：对drone_inventory数据库拥有全部对象权限，并可给其他账号授权。
CREATE USER '超级管理员'@'localhost' IDENTIFIED BY 'Admin@123456';
GRANT ALL PRIVILEGES ON `drone_inventory`.* TO '超级管理员'@'localhost' WITH GRANT OPTION;

-- 2. 管理员：可以查询13张业务表和audit_log（只读审计日志，供后台审计页/工作台使用）；
--    只可新增员工、办理离职及维护库存。
--    worker：表级仅INSERT；列级仅允许UPDATE(employment_status,leave_date)以办理离职。
--    因此管理员不能编辑员工姓名、年龄、工种等资料，也不能物理DELETE员工档案。
--    审计日志仅授予SELECT，管理员不能写/改/删日志，也不能查看其他人的后台管理日志。
CREATE USER '管理员'@'localhost' IDENTIFIED BY 'Manager@123456';
GRANT SELECT ON `drone_inventory`.`factory` TO '管理员'@'localhost';
GRANT SELECT ON `drone_inventory`.`workshop` TO '管理员'@'localhost';
GRANT SELECT ON `drone_inventory`.`warehouse` TO '管理员'@'localhost';
GRANT SELECT ON `drone_inventory`.`worker` TO '管理员'@'localhost';
GRANT SELECT ON `drone_inventory`.`product_category` TO '管理员'@'localhost';
GRANT SELECT ON `drone_inventory`.`part_category` TO '管理员'@'localhost';
GRANT SELECT ON `drone_inventory`.`product` TO '管理员'@'localhost';
GRANT SELECT ON `drone_inventory`.`part` TO '管理员'@'localhost';
GRANT SELECT ON `drone_inventory`.`workshop_product` TO '管理员'@'localhost';
GRANT SELECT ON `drone_inventory`.`workshop_part` TO '管理员'@'localhost';
GRANT SELECT ON `drone_inventory`.`product_part` TO '管理员'@'localhost';
GRANT SELECT ON `drone_inventory`.`product_stock` TO '管理员'@'localhost';
GRANT SELECT ON `drone_inventory`.`part_stock` TO '管理员'@'localhost';
GRANT SELECT ON `drone_inventory`.`audit_log` TO '管理员'@'localhost';
GRANT INSERT ON `drone_inventory`.`worker` TO '管理员'@'localhost';
GRANT UPDATE (`employment_status`, `leave_date`) ON `drone_inventory`.`worker` TO '管理员'@'localhost';
GRANT INSERT, UPDATE, DELETE ON `drone_inventory`.`product_stock` TO '管理员'@'localhost';
GRANT INSERT, UPDATE, DELETE ON `drone_inventory`.`part_stock` TO '管理员'@'localhost';

-- 3. 只读用户：可以查询13张业务表，不能查看audit_log；没有任何增删改、DDL或授权权限。
CREATE USER '只读用户'@'localhost' IDENTIFIED BY 'Viewer@123456';
GRANT SELECT ON `drone_inventory`.`factory` TO '只读用户'@'localhost';
GRANT SELECT ON `drone_inventory`.`workshop` TO '只读用户'@'localhost';
GRANT SELECT ON `drone_inventory`.`warehouse` TO '只读用户'@'localhost';
GRANT SELECT ON `drone_inventory`.`worker` TO '只读用户'@'localhost';
GRANT SELECT ON `drone_inventory`.`product_category` TO '只读用户'@'localhost';
GRANT SELECT ON `drone_inventory`.`part_category` TO '只读用户'@'localhost';
GRANT SELECT ON `drone_inventory`.`product` TO '只读用户'@'localhost';
GRANT SELECT ON `drone_inventory`.`part` TO '只读用户'@'localhost';
GRANT SELECT ON `drone_inventory`.`workshop_product` TO '只读用户'@'localhost';
GRANT SELECT ON `drone_inventory`.`workshop_part` TO '只读用户'@'localhost';
GRANT SELECT ON `drone_inventory`.`product_part` TO '只读用户'@'localhost';
GRANT SELECT ON `drone_inventory`.`product_stock` TO '只读用户'@'localhost';
GRANT SELECT ON `drone_inventory`.`part_stock` TO '只读用户'@'localhost';

FLUSH PRIVILEGES;
