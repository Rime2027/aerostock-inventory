-- ============================================================
-- 项目：无人机工厂库存信息数据库（当前精简库存版，数据库课程设计）
-- 环境：MySQL 8.0，InnoDB，utf8mb4
-- 说明：创建数据库、13张业务表和1张audit_log审计日志表；不建生产工单或库存流水。
--       库存仅由product_stock、part_stock两个余额表表示，管理员可直接/批量维护。
--       日志触发器单独在04_audit_triggers.sql创建。
-- ============================================================

CREATE DATABASE IF NOT EXISTS `drone_inventory`
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;
USE `drone_inventory`;
SET NAMES utf8mb4;

-- 1. 工厂：地区前缀-F序号。
CREATE TABLE `factory` (
  `factory_id` VARCHAR(10) NOT NULL COMMENT '工厂编号（SZ-F01、EZ-F01、XA-F01）',
  `factory_name` VARCHAR(50) NOT NULL COMMENT '工厂名称',
  `manager_name` VARCHAR(30) NOT NULL COMMENT '厂长姓名',
  PRIMARY KEY (`factory_id`),
  UNIQUE KEY `uk_factory_name` (`factory_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='工厂信息表';

-- 2. 车间：每厂一个总装车间（101/201/301）、一个综合零部件车间（102/202/302）。
CREATE TABLE `workshop` (
  `workshop_id` VARCHAR(10) NOT NULL COMMENT '车间号（SZ-101、SZ-102 等）',
  `factory_id` VARCHAR(10) NOT NULL COMMENT '所属工厂编号',
  `director_name` VARCHAR(30) NOT NULL COMMENT '车间主任姓名',
  `address` VARCHAR(100) NOT NULL COMMENT '车间地址',
  `phone` VARCHAR(20) NOT NULL COMMENT '车间电话',
  PRIMARY KEY (`workshop_id`),
  KEY `idx_workshop_factory` (`factory_id`),
  CONSTRAINT `fk_workshop_factory`
    FOREIGN KEY (`factory_id`) REFERENCES `factory` (`factory_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='车间信息表';

-- 3. 仓库：WH=Warehouse；每厂WH01成品仓、WH02零部件仓。
CREATE TABLE `warehouse` (
  `warehouse_id` VARCHAR(10) NOT NULL COMMENT '仓库号（SZ-WH01、SZ-WH02 等）',
  `factory_id` VARCHAR(10) NOT NULL COMMENT '所属工厂编号',
  `warehouse_name` VARCHAR(50) NOT NULL COMMENT '仓库名称',
  `manager_name` VARCHAR(30) NOT NULL COMMENT '仓库主任姓名',
  `phone` VARCHAR(20) NOT NULL COMMENT '仓库电话',
  PRIMARY KEY (`warehouse_id`),
  UNIQUE KEY `uk_warehouse_factory_name` (`factory_id`, `warehouse_name`),
  CONSTRAINT `fk_warehouse_factory`
    FOREIGN KEY (`factory_id`) REFERENCES `factory` (`factory_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='仓库信息表';

-- 4. 工人：六位业务工号；含在职状态、入职日期、离职日期；离职保留档案不物理删除。
CREATE TABLE `worker` (
  `worker_id` VARCHAR(10) NOT NULL COMMENT '职工号（261001起）',
  `workshop_id` VARCHAR(10) NOT NULL COMMENT '所属车间号',
  `worker_name` VARCHAR(30) NOT NULL COMMENT '工人姓名',
  `age` TINYINT UNSIGNED NOT NULL COMMENT '年龄',
  `gender` CHAR(1) NOT NULL COMMENT '性别：男/女',
  `job_type` VARCHAR(30) NOT NULL COMMENT '工种',
  `employment_status` VARCHAR(10) NOT NULL DEFAULT '在职' COMMENT '在职状态：在职/离职',
  `hire_date` DATE NOT NULL COMMENT '入职日期',
  `leave_date` DATE NULL DEFAULT NULL COMMENT '离职日期；在职为NULL，离职必须有值且不早于入职日期',
  PRIMARY KEY (`worker_id`),
  KEY `idx_worker_workshop` (`workshop_id`),
  CONSTRAINT `chk_worker_age` CHECK (`age` BETWEEN 18 AND 65),
  CONSTRAINT `chk_worker_gender` CHECK (`gender` IN ('男', '女')),
  CONSTRAINT `chk_worker_employment_status` CHECK (`employment_status` IN ('在职', '离职')),
  CONSTRAINT `chk_worker_employment_dates` CHECK (
    (`employment_status` = '在职' AND `leave_date` IS NULL)
    OR (`employment_status` = '离职' AND `leave_date` IS NOT NULL AND `leave_date` >= `hire_date`)
  ),
  CONSTRAINT `fk_worker_workshop`
    FOREIGN KEY (`workshop_id`) REFERENCES `workshop` (`workshop_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='工人信息表';

-- 5. 产品类别：消费级无人机、行业级无人机。
CREATE TABLE `product_category` (
  `category_id` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '产品类别编号',
  `category_name` VARCHAR(30) NOT NULL COMMENT '产品类别名称',
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `uk_product_category_name` (`category_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='产品类别表';

-- 6. 零件类别：动力、飞控、云台、电池、结构、图传、其他。
CREATE TABLE `part_category` (
  `category_id` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '零件类别编号',
  `category_name` VARCHAR(30) NOT NULL COMMENT '零件类别名称',
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `uk_part_category_name` (`category_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='零件类别表';

-- 7. 产品：全集团共享主数据；一个产品可被多个车间生产。
CREATE TABLE `product` (
  `product_id` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '产品号',
  `category_id` INT UNSIGNED NOT NULL COMMENT '产品类别编号',
  `product_name` VARCHAR(50) NOT NULL COMMENT '产品名称',
  `price` DECIMAL(10,2) NOT NULL COMMENT '官网参考价（元）',
  PRIMARY KEY (`product_id`),
  KEY `idx_product_category` (`category_id`),
  CONSTRAINT `chk_product_price` CHECK (`price` >= 0),
  CONSTRAINT `fk_product_category`
    FOREIGN KEY (`category_id`) REFERENCES `product_category` (`category_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='产品信息表';

-- 8. 车间生产产品：M:N，表达哪些车间具备哪些机型的生产能力。
CREATE TABLE `workshop_product` (
  `workshop_id` VARCHAR(10) NOT NULL COMMENT '整机总装车间号',
  `product_id` INT UNSIGNED NOT NULL COMMENT '产品号',
  PRIMARY KEY (`workshop_id`, `product_id`),
  KEY `idx_workshop_product_product` (`product_id`),
  CONSTRAINT `fk_workshop_product_workshop`
    FOREIGN KEY (`workshop_id`) REFERENCES `workshop` (`workshop_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_workshop_product_product`
    FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='车间生产产品范围表';

-- 9. 零件：12种，包含原有主要零件、其他零部件及Matrice 5T的2种特有零件。
CREATE TABLE `part` (
  `part_id` INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '零件号',
  `category_id` INT UNSIGNED NOT NULL COMMENT '零件类别编号',
  `part_name` VARCHAR(50) NOT NULL COMMENT '零件名称',
  `weight` DECIMAL(8,2) NOT NULL COMMENT '单件重量（克）',
  `price` DECIMAL(10,2) NOT NULL COMMENT '模拟内部成本（元）',
  PRIMARY KEY (`part_id`),
  KEY `idx_part_category` (`category_id`),
  CONSTRAINT `chk_part_weight` CHECK (`weight` > 0),
  CONSTRAINT `chk_part_price` CHECK (`price` >= 0),
  CONSTRAINT `fk_part_category`
    FOREIGN KEY (`category_id`) REFERENCES `part_category` (`category_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='零件信息表';

-- 10. 车间制造零件：M:N，表达哪些车间具备哪些零件的制造能力。
CREATE TABLE `workshop_part` (
  `workshop_id` VARCHAR(10) NOT NULL COMMENT '零部件车间号',
  `part_id` INT UNSIGNED NOT NULL COMMENT '零件号',
  PRIMARY KEY (`workshop_id`, `part_id`),
  KEY `idx_workshop_part_part` (`part_id`),
  CONSTRAINT `fk_workshop_part_workshop`
    FOREIGN KEY (`workshop_id`) REFERENCES `workshop` (`workshop_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_workshop_part_part`
    FOREIGN KEY (`part_id`) REFERENCES `part` (`part_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='车间制造零件范围表';

-- 11. 产品零件组成：M:N，带单件装配用量。
CREATE TABLE `product_part` (
  `product_id` INT UNSIGNED NOT NULL COMMENT '产品号',
  `part_id` INT UNSIGNED NOT NULL COMMENT '零件号',
  `quantity` INT UNSIGNED NOT NULL COMMENT '装配一件产品所需该零件数量',
  PRIMARY KEY (`product_id`, `part_id`),
  KEY `idx_product_part_part` (`part_id`),
  CONSTRAINT `chk_product_part_quantity` CHECK (`quantity` > 0),
  CONSTRAINT `fk_product_part_product`
    FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_product_part_part`
    FOREIGN KEY (`part_id`) REFERENCES `part` (`part_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='产品零件组成关联表（BOM）';

-- 12. 产品库存余额：只表示当前库存，由管理员手工或批量SQL更新。
CREATE TABLE `product_stock` (
  `warehouse_id` VARCHAR(10) NOT NULL COMMENT '成品仓库号',
  `product_id` INT UNSIGNED NOT NULL COMMENT '产品号',
  `quantity` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '当前库存数量',
  PRIMARY KEY (`warehouse_id`, `product_id`),
  KEY `idx_product_stock_product` (`product_id`),
  CONSTRAINT `chk_product_stock_quantity` CHECK (`quantity` >= 0),
  CONSTRAINT `fk_product_stock_warehouse`
    FOREIGN KEY (`warehouse_id`) REFERENCES `warehouse` (`warehouse_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_product_stock_product`
    FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='产品库存余额表';

-- 13. 零件库存余额：只表示当前库存，由管理员手工或批量SQL更新。
CREATE TABLE `part_stock` (
  `warehouse_id` VARCHAR(10) NOT NULL COMMENT '零部件仓库号',
  `part_id` INT UNSIGNED NOT NULL COMMENT '零件号',
  `quantity` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '当前库存数量',
  PRIMARY KEY (`warehouse_id`, `part_id`),
  KEY `idx_part_stock_part` (`part_id`),
  CONSTRAINT `chk_part_stock_quantity` CHECK (`quantity` >= 0),
  CONSTRAINT `fk_part_stock_warehouse`
    FOREIGN KEY (`warehouse_id`) REFERENCES `warehouse` (`warehouse_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_part_stock_part`
    FOREIGN KEY (`part_id`) REFERENCES `part` (`part_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='零件库存余额表';

-- 14. 审计日志：记录13张业务表的增删改。由04_audit_triggers.sql的触发器写入。
CREATE TABLE `audit_log` (
  `log_id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '日志流水号',
  `table_name` VARCHAR(50) NOT NULL COMMENT '被修改的表名',
  `operation_type` VARCHAR(10) NOT NULL COMMENT '操作类型：INSERT/UPDATE/DELETE',
  `record_key` VARCHAR(100) NOT NULL COMMENT '被修改记录的业务主码（组合主码用|连接）',
  `operator_name` VARCHAR(100) NOT NULL COMMENT 'MySQL登录用户名（触发器取当前会话USER()）',
  `operator_account` VARCHAR(100) NULL COMMENT '实际后台登录账号（应用会话变量@audit_account）；数据库直连/种子为NULL',
  `operation_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  `audit_source` VARCHAR(20) NOT NULL DEFAULT 'app' COMMENT '日志来源：app业务操作/sample演示样例/seed初始化数据',
  `changed_fields` VARCHAR(500) NULL COMMENT 'UPDATE实际发生变化的列名（逗号分隔）；INSERT/DELETE为NULL',
  `old_data` JSON NULL COMMENT '修改前/删除前的整行数据JSON；新增时为NULL',
  `new_data` JSON NULL COMMENT '新增/修改后的整行数据JSON；删除时为NULL',
  PRIMARY KEY (`log_id`),
  KEY `idx_audit_table_time` (`table_name`, `operation_time`),
  KEY `idx_audit_operator` (`operator_name`),
  KEY `idx_audit_account_time` (`operator_account`, `operation_time`),
  KEY `idx_audit_source_time` (`audit_source`, `operation_time`),
  CONSTRAINT `chk_audit_operation` CHECK (`operation_type` IN ('INSERT', 'UPDATE', 'DELETE')),
  CONSTRAINT `chk_audit_source` CHECK (`audit_source` IN ('app', 'sample', 'seed'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='数据变更审计日志表';
