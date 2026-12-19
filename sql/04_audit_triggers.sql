-- ============================================================
-- 当前版审计日志触发器：13张业务表 × INSERT/UPDATE/DELETE = 39个AFTER触发器
-- 执行顺序：01_create_drone_inventory.sql → 本脚本 → 02_seed_demo_data.sql → 03_users_and_permissions.sql
-- 用法：mysql -u root -p --default-character-set=utf8mb4 drone_inventory < 本文件
-- 日志表audit_log不由触发器自我记录，避免递归；日志写入使用定义者root权限。
-- 每条日志：表名、操作、业务主键、数据库角色账号、实际后台账号、来源、实际变化列、时间、旧值JSON、新值JSON。
-- UPDATE仅在至少一个字段实际变化时记录（NULL安全比较），无变化的UPDATE不产生日志。
-- audit_source由会话变量@audit_source决定：app(默认业务)/sample(演示样例)/seed(初始化)。
-- operator_account取NULLIF(@audit_account,'')：应用每次连接设置为当前BuildAdmin登录名；未设置时为NULL。
-- ============================================================

USE `drone_inventory`;
SET NAMES utf8mb4;

DROP TRIGGER IF EXISTS `trg_audit_factory_insert`;
DROP TRIGGER IF EXISTS `trg_audit_factory_update`;
DROP TRIGGER IF EXISTS `trg_audit_factory_delete`;
DROP TRIGGER IF EXISTS `trg_audit_workshop_insert`;
DROP TRIGGER IF EXISTS `trg_audit_workshop_update`;
DROP TRIGGER IF EXISTS `trg_audit_workshop_delete`;
DROP TRIGGER IF EXISTS `trg_audit_warehouse_insert`;
DROP TRIGGER IF EXISTS `trg_audit_warehouse_update`;
DROP TRIGGER IF EXISTS `trg_audit_warehouse_delete`;
DROP TRIGGER IF EXISTS `trg_audit_worker_insert`;
DROP TRIGGER IF EXISTS `trg_audit_worker_update`;
DROP TRIGGER IF EXISTS `trg_audit_worker_delete`;
DROP TRIGGER IF EXISTS `trg_audit_product_category_insert`;
DROP TRIGGER IF EXISTS `trg_audit_product_category_update`;
DROP TRIGGER IF EXISTS `trg_audit_product_category_delete`;
DROP TRIGGER IF EXISTS `trg_audit_part_category_insert`;
DROP TRIGGER IF EXISTS `trg_audit_part_category_update`;
DROP TRIGGER IF EXISTS `trg_audit_part_category_delete`;
DROP TRIGGER IF EXISTS `trg_audit_product_insert`;
DROP TRIGGER IF EXISTS `trg_audit_product_update`;
DROP TRIGGER IF EXISTS `trg_audit_product_delete`;
DROP TRIGGER IF EXISTS `trg_audit_workshop_product_insert`;
DROP TRIGGER IF EXISTS `trg_audit_workshop_product_update`;
DROP TRIGGER IF EXISTS `trg_audit_workshop_product_delete`;
DROP TRIGGER IF EXISTS `trg_audit_part_insert`;
DROP TRIGGER IF EXISTS `trg_audit_part_update`;
DROP TRIGGER IF EXISTS `trg_audit_part_delete`;
DROP TRIGGER IF EXISTS `trg_audit_workshop_part_insert`;
DROP TRIGGER IF EXISTS `trg_audit_workshop_part_update`;
DROP TRIGGER IF EXISTS `trg_audit_workshop_part_delete`;
DROP TRIGGER IF EXISTS `trg_audit_product_part_insert`;
DROP TRIGGER IF EXISTS `trg_audit_product_part_update`;
DROP TRIGGER IF EXISTS `trg_audit_product_part_delete`;
DROP TRIGGER IF EXISTS `trg_audit_product_stock_insert`;
DROP TRIGGER IF EXISTS `trg_audit_product_stock_update`;
DROP TRIGGER IF EXISTS `trg_audit_product_stock_delete`;
DROP TRIGGER IF EXISTS `trg_audit_part_stock_insert`;
DROP TRIGGER IF EXISTS `trg_audit_part_stock_update`;
DROP TRIGGER IF EXISTS `trg_audit_part_stock_delete`;

DELIMITER $$

-- factory 表：新增 / 修改 / 删除日志
CREATE TRIGGER `trg_audit_factory_insert` AFTER INSERT ON `factory` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('factory','INSERT',CONCAT(NEW.`factory_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,NULL,JSON_OBJECT('factory_id', NEW.`factory_id`, 'factory_name', NEW.`factory_name`, 'manager_name', NEW.`manager_name`))$$

CREATE TRIGGER `trg_audit_factory_update` AFTER UPDATE ON `factory` FOR EACH ROW
BEGIN
  IF NOT (OLD.`factory_id` <=> NEW.`factory_id` AND OLD.`factory_name` <=> NEW.`factory_name` AND OLD.`manager_name` <=> NEW.`manager_name`) THEN
    INSERT INTO `audit_log`
      (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
    VALUES ('factory','UPDATE',CONCAT(NEW.`factory_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),CONCAT_WS(',', IF(NOT (OLD.`factory_id` <=> NEW.`factory_id`), 'factory_id', NULL), IF(NOT (OLD.`factory_name` <=> NEW.`factory_name`), 'factory_name', NULL), IF(NOT (OLD.`manager_name` <=> NEW.`manager_name`), 'manager_name', NULL)),JSON_OBJECT('factory_id', OLD.`factory_id`, 'factory_name', OLD.`factory_name`, 'manager_name', OLD.`manager_name`),JSON_OBJECT('factory_id', NEW.`factory_id`, 'factory_name', NEW.`factory_name`, 'manager_name', NEW.`manager_name`));
  END IF;
END$$

CREATE TRIGGER `trg_audit_factory_delete` AFTER DELETE ON `factory` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('factory','DELETE',CONCAT(OLD.`factory_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,JSON_OBJECT('factory_id', OLD.`factory_id`, 'factory_name', OLD.`factory_name`, 'manager_name', OLD.`manager_name`),NULL)$$

-- workshop 表：新增 / 修改 / 删除日志
CREATE TRIGGER `trg_audit_workshop_insert` AFTER INSERT ON `workshop` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('workshop','INSERT',CONCAT(NEW.`workshop_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,NULL,JSON_OBJECT('workshop_id', NEW.`workshop_id`, 'factory_id', NEW.`factory_id`, 'director_name', NEW.`director_name`, 'address', NEW.`address`, 'phone', NEW.`phone`))$$

CREATE TRIGGER `trg_audit_workshop_update` AFTER UPDATE ON `workshop` FOR EACH ROW
BEGIN
  IF NOT (OLD.`workshop_id` <=> NEW.`workshop_id` AND OLD.`factory_id` <=> NEW.`factory_id` AND OLD.`director_name` <=> NEW.`director_name` AND OLD.`address` <=> NEW.`address` AND OLD.`phone` <=> NEW.`phone`) THEN
    INSERT INTO `audit_log`
      (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
    VALUES ('workshop','UPDATE',CONCAT(NEW.`workshop_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),CONCAT_WS(',', IF(NOT (OLD.`workshop_id` <=> NEW.`workshop_id`), 'workshop_id', NULL), IF(NOT (OLD.`factory_id` <=> NEW.`factory_id`), 'factory_id', NULL), IF(NOT (OLD.`director_name` <=> NEW.`director_name`), 'director_name', NULL), IF(NOT (OLD.`address` <=> NEW.`address`), 'address', NULL), IF(NOT (OLD.`phone` <=> NEW.`phone`), 'phone', NULL)),JSON_OBJECT('workshop_id', OLD.`workshop_id`, 'factory_id', OLD.`factory_id`, 'director_name', OLD.`director_name`, 'address', OLD.`address`, 'phone', OLD.`phone`),JSON_OBJECT('workshop_id', NEW.`workshop_id`, 'factory_id', NEW.`factory_id`, 'director_name', NEW.`director_name`, 'address', NEW.`address`, 'phone', NEW.`phone`));
  END IF;
END$$

CREATE TRIGGER `trg_audit_workshop_delete` AFTER DELETE ON `workshop` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('workshop','DELETE',CONCAT(OLD.`workshop_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,JSON_OBJECT('workshop_id', OLD.`workshop_id`, 'factory_id', OLD.`factory_id`, 'director_name', OLD.`director_name`, 'address', OLD.`address`, 'phone', OLD.`phone`),NULL)$$

-- warehouse 表：新增 / 修改 / 删除日志
CREATE TRIGGER `trg_audit_warehouse_insert` AFTER INSERT ON `warehouse` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('warehouse','INSERT',CONCAT(NEW.`warehouse_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,NULL,JSON_OBJECT('warehouse_id', NEW.`warehouse_id`, 'factory_id', NEW.`factory_id`, 'warehouse_name', NEW.`warehouse_name`, 'manager_name', NEW.`manager_name`, 'phone', NEW.`phone`))$$

CREATE TRIGGER `trg_audit_warehouse_update` AFTER UPDATE ON `warehouse` FOR EACH ROW
BEGIN
  IF NOT (OLD.`warehouse_id` <=> NEW.`warehouse_id` AND OLD.`factory_id` <=> NEW.`factory_id` AND OLD.`warehouse_name` <=> NEW.`warehouse_name` AND OLD.`manager_name` <=> NEW.`manager_name` AND OLD.`phone` <=> NEW.`phone`) THEN
    INSERT INTO `audit_log`
      (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
    VALUES ('warehouse','UPDATE',CONCAT(NEW.`warehouse_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),CONCAT_WS(',', IF(NOT (OLD.`warehouse_id` <=> NEW.`warehouse_id`), 'warehouse_id', NULL), IF(NOT (OLD.`factory_id` <=> NEW.`factory_id`), 'factory_id', NULL), IF(NOT (OLD.`warehouse_name` <=> NEW.`warehouse_name`), 'warehouse_name', NULL), IF(NOT (OLD.`manager_name` <=> NEW.`manager_name`), 'manager_name', NULL), IF(NOT (OLD.`phone` <=> NEW.`phone`), 'phone', NULL)),JSON_OBJECT('warehouse_id', OLD.`warehouse_id`, 'factory_id', OLD.`factory_id`, 'warehouse_name', OLD.`warehouse_name`, 'manager_name', OLD.`manager_name`, 'phone', OLD.`phone`),JSON_OBJECT('warehouse_id', NEW.`warehouse_id`, 'factory_id', NEW.`factory_id`, 'warehouse_name', NEW.`warehouse_name`, 'manager_name', NEW.`manager_name`, 'phone', NEW.`phone`));
  END IF;
END$$

CREATE TRIGGER `trg_audit_warehouse_delete` AFTER DELETE ON `warehouse` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('warehouse','DELETE',CONCAT(OLD.`warehouse_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,JSON_OBJECT('warehouse_id', OLD.`warehouse_id`, 'factory_id', OLD.`factory_id`, 'warehouse_name', OLD.`warehouse_name`, 'manager_name', OLD.`manager_name`, 'phone', OLD.`phone`),NULL)$$

-- worker 表：新增 / 修改 / 删除日志
CREATE TRIGGER `trg_audit_worker_insert` AFTER INSERT ON `worker` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('worker','INSERT',CONCAT(NEW.`worker_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,NULL,JSON_OBJECT('worker_id', NEW.`worker_id`, 'workshop_id', NEW.`workshop_id`, 'worker_name', NEW.`worker_name`, 'age', NEW.`age`, 'gender', NEW.`gender`, 'job_type', NEW.`job_type`, 'employment_status', NEW.`employment_status`, 'hire_date', NEW.`hire_date`, 'leave_date', NEW.`leave_date`))$$

CREATE TRIGGER `trg_audit_worker_update` AFTER UPDATE ON `worker` FOR EACH ROW
BEGIN
  IF NOT (OLD.`worker_id` <=> NEW.`worker_id` AND OLD.`workshop_id` <=> NEW.`workshop_id` AND OLD.`worker_name` <=> NEW.`worker_name` AND OLD.`age` <=> NEW.`age` AND OLD.`gender` <=> NEW.`gender` AND OLD.`job_type` <=> NEW.`job_type` AND OLD.`employment_status` <=> NEW.`employment_status` AND OLD.`hire_date` <=> NEW.`hire_date` AND OLD.`leave_date` <=> NEW.`leave_date`) THEN
    INSERT INTO `audit_log`
      (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
    VALUES ('worker','UPDATE',CONCAT(NEW.`worker_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),CONCAT_WS(',', IF(NOT (OLD.`worker_id` <=> NEW.`worker_id`), 'worker_id', NULL), IF(NOT (OLD.`workshop_id` <=> NEW.`workshop_id`), 'workshop_id', NULL), IF(NOT (OLD.`worker_name` <=> NEW.`worker_name`), 'worker_name', NULL), IF(NOT (OLD.`age` <=> NEW.`age`), 'age', NULL), IF(NOT (OLD.`gender` <=> NEW.`gender`), 'gender', NULL), IF(NOT (OLD.`job_type` <=> NEW.`job_type`), 'job_type', NULL), IF(NOT (OLD.`employment_status` <=> NEW.`employment_status`), 'employment_status', NULL), IF(NOT (OLD.`hire_date` <=> NEW.`hire_date`), 'hire_date', NULL), IF(NOT (OLD.`leave_date` <=> NEW.`leave_date`), 'leave_date', NULL)),JSON_OBJECT('worker_id', OLD.`worker_id`, 'workshop_id', OLD.`workshop_id`, 'worker_name', OLD.`worker_name`, 'age', OLD.`age`, 'gender', OLD.`gender`, 'job_type', OLD.`job_type`, 'employment_status', OLD.`employment_status`, 'hire_date', OLD.`hire_date`, 'leave_date', OLD.`leave_date`),JSON_OBJECT('worker_id', NEW.`worker_id`, 'workshop_id', NEW.`workshop_id`, 'worker_name', NEW.`worker_name`, 'age', NEW.`age`, 'gender', NEW.`gender`, 'job_type', NEW.`job_type`, 'employment_status', NEW.`employment_status`, 'hire_date', NEW.`hire_date`, 'leave_date', NEW.`leave_date`));
  END IF;
END$$

CREATE TRIGGER `trg_audit_worker_delete` AFTER DELETE ON `worker` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('worker','DELETE',CONCAT(OLD.`worker_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,JSON_OBJECT('worker_id', OLD.`worker_id`, 'workshop_id', OLD.`workshop_id`, 'worker_name', OLD.`worker_name`, 'age', OLD.`age`, 'gender', OLD.`gender`, 'job_type', OLD.`job_type`, 'employment_status', OLD.`employment_status`, 'hire_date', OLD.`hire_date`, 'leave_date', OLD.`leave_date`),NULL)$$

-- product_category 表：新增 / 修改 / 删除日志
CREATE TRIGGER `trg_audit_product_category_insert` AFTER INSERT ON `product_category` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('product_category','INSERT',CONCAT(NEW.`category_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,NULL,JSON_OBJECT('category_id', NEW.`category_id`, 'category_name', NEW.`category_name`))$$

CREATE TRIGGER `trg_audit_product_category_update` AFTER UPDATE ON `product_category` FOR EACH ROW
BEGIN
  IF NOT (OLD.`category_id` <=> NEW.`category_id` AND OLD.`category_name` <=> NEW.`category_name`) THEN
    INSERT INTO `audit_log`
      (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
    VALUES ('product_category','UPDATE',CONCAT(NEW.`category_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),CONCAT_WS(',', IF(NOT (OLD.`category_id` <=> NEW.`category_id`), 'category_id', NULL), IF(NOT (OLD.`category_name` <=> NEW.`category_name`), 'category_name', NULL)),JSON_OBJECT('category_id', OLD.`category_id`, 'category_name', OLD.`category_name`),JSON_OBJECT('category_id', NEW.`category_id`, 'category_name', NEW.`category_name`));
  END IF;
END$$

CREATE TRIGGER `trg_audit_product_category_delete` AFTER DELETE ON `product_category` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('product_category','DELETE',CONCAT(OLD.`category_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,JSON_OBJECT('category_id', OLD.`category_id`, 'category_name', OLD.`category_name`),NULL)$$

-- part_category 表：新增 / 修改 / 删除日志
CREATE TRIGGER `trg_audit_part_category_insert` AFTER INSERT ON `part_category` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('part_category','INSERT',CONCAT(NEW.`category_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,NULL,JSON_OBJECT('category_id', NEW.`category_id`, 'category_name', NEW.`category_name`))$$

CREATE TRIGGER `trg_audit_part_category_update` AFTER UPDATE ON `part_category` FOR EACH ROW
BEGIN
  IF NOT (OLD.`category_id` <=> NEW.`category_id` AND OLD.`category_name` <=> NEW.`category_name`) THEN
    INSERT INTO `audit_log`
      (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
    VALUES ('part_category','UPDATE',CONCAT(NEW.`category_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),CONCAT_WS(',', IF(NOT (OLD.`category_id` <=> NEW.`category_id`), 'category_id', NULL), IF(NOT (OLD.`category_name` <=> NEW.`category_name`), 'category_name', NULL)),JSON_OBJECT('category_id', OLD.`category_id`, 'category_name', OLD.`category_name`),JSON_OBJECT('category_id', NEW.`category_id`, 'category_name', NEW.`category_name`));
  END IF;
END$$

CREATE TRIGGER `trg_audit_part_category_delete` AFTER DELETE ON `part_category` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('part_category','DELETE',CONCAT(OLD.`category_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,JSON_OBJECT('category_id', OLD.`category_id`, 'category_name', OLD.`category_name`),NULL)$$

-- product 表：新增 / 修改 / 删除日志
CREATE TRIGGER `trg_audit_product_insert` AFTER INSERT ON `product` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('product','INSERT',CONCAT(NEW.`product_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,NULL,JSON_OBJECT('product_id', NEW.`product_id`, 'category_id', NEW.`category_id`, 'product_name', NEW.`product_name`, 'price', NEW.`price`))$$

CREATE TRIGGER `trg_audit_product_update` AFTER UPDATE ON `product` FOR EACH ROW
BEGIN
  IF NOT (OLD.`product_id` <=> NEW.`product_id` AND OLD.`category_id` <=> NEW.`category_id` AND OLD.`product_name` <=> NEW.`product_name` AND OLD.`price` <=> NEW.`price`) THEN
    INSERT INTO `audit_log`
      (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
    VALUES ('product','UPDATE',CONCAT(NEW.`product_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),CONCAT_WS(',', IF(NOT (OLD.`product_id` <=> NEW.`product_id`), 'product_id', NULL), IF(NOT (OLD.`category_id` <=> NEW.`category_id`), 'category_id', NULL), IF(NOT (OLD.`product_name` <=> NEW.`product_name`), 'product_name', NULL), IF(NOT (OLD.`price` <=> NEW.`price`), 'price', NULL)),JSON_OBJECT('product_id', OLD.`product_id`, 'category_id', OLD.`category_id`, 'product_name', OLD.`product_name`, 'price', OLD.`price`),JSON_OBJECT('product_id', NEW.`product_id`, 'category_id', NEW.`category_id`, 'product_name', NEW.`product_name`, 'price', NEW.`price`));
  END IF;
END$$

CREATE TRIGGER `trg_audit_product_delete` AFTER DELETE ON `product` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('product','DELETE',CONCAT(OLD.`product_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,JSON_OBJECT('product_id', OLD.`product_id`, 'category_id', OLD.`category_id`, 'product_name', OLD.`product_name`, 'price', OLD.`price`),NULL)$$

-- workshop_product 表：新增 / 修改 / 删除日志
CREATE TRIGGER `trg_audit_workshop_product_insert` AFTER INSERT ON `workshop_product` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('workshop_product','INSERT',CONCAT(NEW.`workshop_id`, '|', NEW.`product_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,NULL,JSON_OBJECT('workshop_id', NEW.`workshop_id`, 'product_id', NEW.`product_id`))$$

CREATE TRIGGER `trg_audit_workshop_product_update` AFTER UPDATE ON `workshop_product` FOR EACH ROW
BEGIN
  IF NOT (OLD.`workshop_id` <=> NEW.`workshop_id` AND OLD.`product_id` <=> NEW.`product_id`) THEN
    INSERT INTO `audit_log`
      (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
    VALUES ('workshop_product','UPDATE',CONCAT(NEW.`workshop_id`, '|', NEW.`product_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),CONCAT_WS(',', IF(NOT (OLD.`workshop_id` <=> NEW.`workshop_id`), 'workshop_id', NULL), IF(NOT (OLD.`product_id` <=> NEW.`product_id`), 'product_id', NULL)),JSON_OBJECT('workshop_id', OLD.`workshop_id`, 'product_id', OLD.`product_id`),JSON_OBJECT('workshop_id', NEW.`workshop_id`, 'product_id', NEW.`product_id`));
  END IF;
END$$

CREATE TRIGGER `trg_audit_workshop_product_delete` AFTER DELETE ON `workshop_product` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('workshop_product','DELETE',CONCAT(OLD.`workshop_id`, '|', OLD.`product_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,JSON_OBJECT('workshop_id', OLD.`workshop_id`, 'product_id', OLD.`product_id`),NULL)$$

-- part 表：新增 / 修改 / 删除日志
CREATE TRIGGER `trg_audit_part_insert` AFTER INSERT ON `part` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('part','INSERT',CONCAT(NEW.`part_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,NULL,JSON_OBJECT('part_id', NEW.`part_id`, 'category_id', NEW.`category_id`, 'part_name', NEW.`part_name`, 'weight', NEW.`weight`, 'price', NEW.`price`))$$

CREATE TRIGGER `trg_audit_part_update` AFTER UPDATE ON `part` FOR EACH ROW
BEGIN
  IF NOT (OLD.`part_id` <=> NEW.`part_id` AND OLD.`category_id` <=> NEW.`category_id` AND OLD.`part_name` <=> NEW.`part_name` AND OLD.`weight` <=> NEW.`weight` AND OLD.`price` <=> NEW.`price`) THEN
    INSERT INTO `audit_log`
      (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
    VALUES ('part','UPDATE',CONCAT(NEW.`part_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),CONCAT_WS(',', IF(NOT (OLD.`part_id` <=> NEW.`part_id`), 'part_id', NULL), IF(NOT (OLD.`category_id` <=> NEW.`category_id`), 'category_id', NULL), IF(NOT (OLD.`part_name` <=> NEW.`part_name`), 'part_name', NULL), IF(NOT (OLD.`weight` <=> NEW.`weight`), 'weight', NULL), IF(NOT (OLD.`price` <=> NEW.`price`), 'price', NULL)),JSON_OBJECT('part_id', OLD.`part_id`, 'category_id', OLD.`category_id`, 'part_name', OLD.`part_name`, 'weight', OLD.`weight`, 'price', OLD.`price`),JSON_OBJECT('part_id', NEW.`part_id`, 'category_id', NEW.`category_id`, 'part_name', NEW.`part_name`, 'weight', NEW.`weight`, 'price', NEW.`price`));
  END IF;
END$$

CREATE TRIGGER `trg_audit_part_delete` AFTER DELETE ON `part` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('part','DELETE',CONCAT(OLD.`part_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,JSON_OBJECT('part_id', OLD.`part_id`, 'category_id', OLD.`category_id`, 'part_name', OLD.`part_name`, 'weight', OLD.`weight`, 'price', OLD.`price`),NULL)$$

-- workshop_part 表：新增 / 修改 / 删除日志
CREATE TRIGGER `trg_audit_workshop_part_insert` AFTER INSERT ON `workshop_part` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('workshop_part','INSERT',CONCAT(NEW.`workshop_id`, '|', NEW.`part_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,NULL,JSON_OBJECT('workshop_id', NEW.`workshop_id`, 'part_id', NEW.`part_id`))$$

CREATE TRIGGER `trg_audit_workshop_part_update` AFTER UPDATE ON `workshop_part` FOR EACH ROW
BEGIN
  IF NOT (OLD.`workshop_id` <=> NEW.`workshop_id` AND OLD.`part_id` <=> NEW.`part_id`) THEN
    INSERT INTO `audit_log`
      (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
    VALUES ('workshop_part','UPDATE',CONCAT(NEW.`workshop_id`, '|', NEW.`part_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),CONCAT_WS(',', IF(NOT (OLD.`workshop_id` <=> NEW.`workshop_id`), 'workshop_id', NULL), IF(NOT (OLD.`part_id` <=> NEW.`part_id`), 'part_id', NULL)),JSON_OBJECT('workshop_id', OLD.`workshop_id`, 'part_id', OLD.`part_id`),JSON_OBJECT('workshop_id', NEW.`workshop_id`, 'part_id', NEW.`part_id`));
  END IF;
END$$

CREATE TRIGGER `trg_audit_workshop_part_delete` AFTER DELETE ON `workshop_part` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('workshop_part','DELETE',CONCAT(OLD.`workshop_id`, '|', OLD.`part_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,JSON_OBJECT('workshop_id', OLD.`workshop_id`, 'part_id', OLD.`part_id`),NULL)$$

-- product_part 表：新增 / 修改 / 删除日志
CREATE TRIGGER `trg_audit_product_part_insert` AFTER INSERT ON `product_part` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('product_part','INSERT',CONCAT(NEW.`product_id`, '|', NEW.`part_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,NULL,JSON_OBJECT('product_id', NEW.`product_id`, 'part_id', NEW.`part_id`, 'quantity', NEW.`quantity`))$$

CREATE TRIGGER `trg_audit_product_part_update` AFTER UPDATE ON `product_part` FOR EACH ROW
BEGIN
  IF NOT (OLD.`product_id` <=> NEW.`product_id` AND OLD.`part_id` <=> NEW.`part_id` AND OLD.`quantity` <=> NEW.`quantity`) THEN
    INSERT INTO `audit_log`
      (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
    VALUES ('product_part','UPDATE',CONCAT(NEW.`product_id`, '|', NEW.`part_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),CONCAT_WS(',', IF(NOT (OLD.`product_id` <=> NEW.`product_id`), 'product_id', NULL), IF(NOT (OLD.`part_id` <=> NEW.`part_id`), 'part_id', NULL), IF(NOT (OLD.`quantity` <=> NEW.`quantity`), 'quantity', NULL)),JSON_OBJECT('product_id', OLD.`product_id`, 'part_id', OLD.`part_id`, 'quantity', OLD.`quantity`),JSON_OBJECT('product_id', NEW.`product_id`, 'part_id', NEW.`part_id`, 'quantity', NEW.`quantity`));
  END IF;
END$$

CREATE TRIGGER `trg_audit_product_part_delete` AFTER DELETE ON `product_part` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('product_part','DELETE',CONCAT(OLD.`product_id`, '|', OLD.`part_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,JSON_OBJECT('product_id', OLD.`product_id`, 'part_id', OLD.`part_id`, 'quantity', OLD.`quantity`),NULL)$$

-- product_stock 表：新增 / 修改 / 删除日志
CREATE TRIGGER `trg_audit_product_stock_insert` AFTER INSERT ON `product_stock` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('product_stock','INSERT',CONCAT(NEW.`warehouse_id`, '|', NEW.`product_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,NULL,JSON_OBJECT('warehouse_id', NEW.`warehouse_id`, 'product_id', NEW.`product_id`, 'quantity', NEW.`quantity`))$$

CREATE TRIGGER `trg_audit_product_stock_update` AFTER UPDATE ON `product_stock` FOR EACH ROW
BEGIN
  IF NOT (OLD.`warehouse_id` <=> NEW.`warehouse_id` AND OLD.`product_id` <=> NEW.`product_id` AND OLD.`quantity` <=> NEW.`quantity`) THEN
    INSERT INTO `audit_log`
      (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
    VALUES ('product_stock','UPDATE',CONCAT(NEW.`warehouse_id`, '|', NEW.`product_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),CONCAT_WS(',', IF(NOT (OLD.`warehouse_id` <=> NEW.`warehouse_id`), 'warehouse_id', NULL), IF(NOT (OLD.`product_id` <=> NEW.`product_id`), 'product_id', NULL), IF(NOT (OLD.`quantity` <=> NEW.`quantity`), 'quantity', NULL)),JSON_OBJECT('warehouse_id', OLD.`warehouse_id`, 'product_id', OLD.`product_id`, 'quantity', OLD.`quantity`),JSON_OBJECT('warehouse_id', NEW.`warehouse_id`, 'product_id', NEW.`product_id`, 'quantity', NEW.`quantity`));
  END IF;
END$$

CREATE TRIGGER `trg_audit_product_stock_delete` AFTER DELETE ON `product_stock` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('product_stock','DELETE',CONCAT(OLD.`warehouse_id`, '|', OLD.`product_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,JSON_OBJECT('warehouse_id', OLD.`warehouse_id`, 'product_id', OLD.`product_id`, 'quantity', OLD.`quantity`),NULL)$$

-- part_stock 表：新增 / 修改 / 删除日志
CREATE TRIGGER `trg_audit_part_stock_insert` AFTER INSERT ON `part_stock` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('part_stock','INSERT',CONCAT(NEW.`warehouse_id`, '|', NEW.`part_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,NULL,JSON_OBJECT('warehouse_id', NEW.`warehouse_id`, 'part_id', NEW.`part_id`, 'quantity', NEW.`quantity`))$$

CREATE TRIGGER `trg_audit_part_stock_update` AFTER UPDATE ON `part_stock` FOR EACH ROW
BEGIN
  IF NOT (OLD.`warehouse_id` <=> NEW.`warehouse_id` AND OLD.`part_id` <=> NEW.`part_id` AND OLD.`quantity` <=> NEW.`quantity`) THEN
    INSERT INTO `audit_log`
      (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
    VALUES ('part_stock','UPDATE',CONCAT(NEW.`warehouse_id`, '|', NEW.`part_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),CONCAT_WS(',', IF(NOT (OLD.`warehouse_id` <=> NEW.`warehouse_id`), 'warehouse_id', NULL), IF(NOT (OLD.`part_id` <=> NEW.`part_id`), 'part_id', NULL), IF(NOT (OLD.`quantity` <=> NEW.`quantity`), 'quantity', NULL)),JSON_OBJECT('warehouse_id', OLD.`warehouse_id`, 'part_id', OLD.`part_id`, 'quantity', OLD.`quantity`),JSON_OBJECT('warehouse_id', NEW.`warehouse_id`, 'part_id', NEW.`part_id`, 'quantity', NEW.`quantity`));
  END IF;
END$$

CREATE TRIGGER `trg_audit_part_stock_delete` AFTER DELETE ON `part_stock` FOR EACH ROW
INSERT INTO `audit_log`
  (`table_name`,`operation_type`,`record_key`,`operator_name`,`operator_account`,`audit_source`,`changed_fields`,`old_data`,`new_data`)
VALUES ('part_stock','DELETE',CONCAT(OLD.`warehouse_id`, '|', OLD.`part_id`),SUBSTRING_INDEX(USER(),'@',1),NULLIF(@audit_account,''),COALESCE(@audit_source,'app'),NULL,JSON_OBJECT('warehouse_id', OLD.`warehouse_id`, 'part_id', OLD.`part_id`, 'quantity', OLD.`quantity`),NULL)$$

DELIMITER ;
