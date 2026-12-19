-- ============================================================
-- 当前版自动审计（只读，不修改数据）
-- 预期：A01～A14记录数检查 + S01～S17业务、日志、权限一致性检查，共31项全部PASS。
-- 用法：mysql -u root -p --default-character-set=utf8mb4 --table drone_inventory < tests/02_data_audit.sql
-- ============================================================
USE `drone_inventory`;
SET NAMES utf8mb4;

SELECT check_id, check_item, CASE WHEN ok=1 THEN 'PASS' ELSE 'FAIL' END AS result
FROM (
  SELECT 'A01' AS check_id, 'factory 有 3 条记录' AS check_item, (SELECT COUNT(*) FROM factory)=3 AS ok
  UNION ALL SELECT 'A02', 'workshop 有 6 条记录', (SELECT COUNT(*) FROM workshop)=6
  UNION ALL SELECT 'A03', 'warehouse 有 6 条记录', (SELECT COUNT(*) FROM warehouse)=6
  UNION ALL SELECT 'A04', 'worker 有 21 条记录：在职18、离职3', (SELECT COUNT(*) FROM worker)=21
  UNION ALL SELECT 'A05', 'product_category 有 2 条记录：消费级、行业级', (SELECT COUNT(*) FROM product_category)=2
  UNION ALL SELECT 'A06', 'part_category 有 7 条记录', (SELECT COUNT(*) FROM part_category)=7
  UNION ALL SELECT 'A07', 'product 有 12 条记录', (SELECT COUNT(*) FROM product)=12
  UNION ALL SELECT 'A08', 'part 有 12 条记录', (SELECT COUNT(*) FROM part)=12
  UNION ALL SELECT 'A09', 'workshop_product 有 26 条记录', (SELECT COUNT(*) FROM workshop_product)=26
  UNION ALL SELECT 'A10', 'workshop_part 有 28 条记录', (SELECT COUNT(*) FROM workshop_part)=28
  UNION ALL SELECT 'A11', 'product_part 有 102 条记录', (SELECT COUNT(*) FROM product_part)=102
  UNION ALL SELECT 'A12', 'product_stock 有 34 条记录', (SELECT COUNT(*) FROM product_stock)=34
  UNION ALL SELECT 'A13', 'part_stock 有 28 条记录', (SELECT COUNT(*) FROM part_stock)=28
  UNION ALL SELECT 'A14', 'audit_log 有 290 条基线日志', (SELECT COUNT(*) FROM audit_log)=290

  UNION ALL SELECT 'S01', '每厂车间/仓库/工人/整机型号/制造零件种数：深圳2/2/6/12/12，鄂州、西安2/2/6/7/8',
    (SELECT GROUP_CONCAT(CONCAT(ws,'/',wh,'/',wk,'/',pd,'/',pp) ORDER BY seq SEPARATOR ',')
     FROM (
       SELECT FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01') AS seq,
              (SELECT COUNT(*) FROM workshop w WHERE w.factory_id=f.factory_id) AS ws,
              (SELECT COUNT(*) FROM warehouse h WHERE h.factory_id=f.factory_id) AS wh,
              (SELECT COUNT(*) FROM worker k JOIN workshop w ON w.workshop_id=k.workshop_id WHERE w.factory_id=f.factory_id AND k.employment_status='在职') AS wk,
              (SELECT COUNT(DISTINCT wp.product_id) FROM workshop_product wp JOIN workshop w ON w.workshop_id=wp.workshop_id WHERE w.factory_id=f.factory_id) AS pd,
              (SELECT COUNT(DISTINCT wpt.part_id) FROM workshop_part wpt JOIN workshop w ON w.workshop_id=wpt.workshop_id WHERE w.factory_id=f.factory_id) AS pp
       FROM factory f
     ) x)='2/2/6/12/12,2/2/6/7/8,2/2/6/7/8'

  UNION ALL SELECT 'S02', '6个车间各有恰好3名在职员工，在职18名；另有3名离职员工档案，共21条',
    (SELECT COUNT(*) FROM (SELECT workshop_id FROM worker WHERE employment_status='在职' GROUP BY workshop_id HAVING COUNT(*)=3) x)=6
    AND (SELECT COUNT(*) FROM worker WHERE employment_status='在职')=18
    AND (SELECT COUNT(*) FROM worker WHERE employment_status='离职')=3
    AND (SELECT COUNT(*) FROM worker)=21
    AND (SELECT COUNT(*) FROM (SELECT worker_id FROM worker GROUP BY worker_id HAVING COUNT(*)>1)x)=0

  UNION ALL SELECT 'S03', '12款产品BOM共102条，每款8～10种、17～21件，成本均低于价格',
    (SELECT COUNT(*)=12 AND MIN(k)=8 AND MAX(k)=10 AND MIN(q)=17 AND MAX(q)=21
     FROM (SELECT product_id,COUNT(*) k,SUM(quantity) q FROM product_part GROUP BY product_id) x)
    AND (SELECT COUNT(*) FROM product_part)=102
    AND (SELECT MIN((p.price-pp.cost)/p.price)>0
         FROM product p JOIN (SELECT product_id,SUM(quantity*price) cost FROM product_part JOIN part ON part.part_id=product_part.part_id GROUP BY product_id) pp ON pp.product_id=p.product_id)=1

  UNION ALL SELECT 'S04', '产品分类与机型范围：11款消费级；1款行业级为DJI Matrice 5T',
    (SELECT COUNT(*) FROM product p JOIN product_category c ON c.category_id=p.category_id WHERE c.category_name='消费级无人机')=11
    AND (SELECT GROUP_CONCAT(p.product_name ORDER BY p.product_id SEPARATOR '、')
         FROM product p JOIN product_category c ON c.category_id=p.category_id WHERE c.category_name='行业级无人机')='DJI Matrice 5T'

  UNION ALL SELECT 'S05', '整机定点：SZ-101生产全部12款；EZ-201、XA-301各生产其余7款。仅深圳的5款=Avata 360、Avata 2、Mavic 3 Pro、Mavic 4 Pro、Matrice 5T',
    (SELECT COUNT(*) FROM workshop_product WHERE workshop_id='SZ-101')=12
    AND (SELECT COUNT(*) FROM workshop_product WHERE workshop_id='EZ-201')=7
    AND (SELECT COUNT(*) FROM workshop_product WHERE workshop_id='XA-301')=7
    AND (SELECT GROUP_CONCAT(product_id ORDER BY product_id) FROM workshop_product WHERE workshop_id='SZ-101')='1001,1002,1003,1004,1005,1006,1007,1008,1009,1010,1011,1012'
    AND (SELECT GROUP_CONCAT(product_id ORDER BY product_id) FROM workshop_product WHERE workshop_id='EZ-201')='1003,1004,1005,1006,1009,1010,1011'
    AND (SELECT GROUP_CONCAT(product_id ORDER BY product_id) FROM workshop_product WHERE workshop_id='XA-301')='1003,1004,1005,1006,1009,1010,1011'
    AND (SELECT GROUP_CONCAT(product_id ORDER BY product_id) FROM (SELECT product_id FROM workshop_product GROUP BY product_id HAVING COUNT(*)=1) x)='1001,1002,1007,1008,1012'

  UNION ALL SELECT 'S06', '4种深圳特有零件：2005 Mavic系列-专用零件仅Mavic3/4 Pro、2008 Avata系列-专用零件仅Avata360/2、2011/2012 Matrice系列-专用零件仅Matrice5T；只由SZ-102制造且只在SZ-WH02库存',
    (SELECT GROUP_CONCAT(part_name ORDER BY part_id SEPARATOR '、') FROM part WHERE part_id IN (2005,2008,2011,2012))='Mavic系列-专用零件、Avata系列-专用零件、Matrice系列-专用零件1、Matrice系列-专用零件2'
    AND
    (SELECT GROUP_CONCAT(product_id ORDER BY product_id) FROM product_part WHERE part_id=2005)='1007,1008'
    AND (SELECT GROUP_CONCAT(product_id ORDER BY product_id) FROM product_part WHERE part_id=2008)='1001,1002'
    AND (SELECT GROUP_CONCAT(product_id ORDER BY product_id) FROM product_part WHERE part_id=2011)='1012'
    AND (SELECT GROUP_CONCAT(product_id ORDER BY product_id) FROM product_part WHERE part_id=2012)='1012'
    AND (SELECT COUNT(*) FROM workshop_part WHERE part_id IN (2005,2008,2011,2012))=4
    AND (SELECT COUNT(*) FROM workshop_part WHERE part_id IN (2005,2008,2011,2012) AND workshop_id='SZ-102')=4
    AND (SELECT COUNT(*) FROM part_stock WHERE part_id IN (2005,2008,2011,2012) AND warehouse_id='SZ-WH02')=4
    AND (SELECT COUNT(*) FROM part_stock WHERE part_id IN (2005,2008,2011,2012))=4

  UNION ALL SELECT 'S07', '其余8种通用零件2001/2002/2003/2004/2006/2007/2009/2010：三地零部件车间都制造，三地都有库存，并用于全部12款机型',
    (SELECT GROUP_CONCAT(part_id ORDER BY part_id) FROM (SELECT part_id FROM workshop_part GROUP BY part_id HAVING COUNT(*)=3) x)='2001,2002,2003,2004,2006,2007,2009,2010'
    AND (SELECT GROUP_CONCAT(part_id ORDER BY part_id) FROM (SELECT part_id FROM part_stock GROUP BY part_id HAVING COUNT(*)=3) x)='2001,2002,2003,2004,2006,2007,2009,2010'
    AND (SELECT GROUP_CONCAT(part_id ORDER BY part_id) FROM (SELECT part_id FROM product_part GROUP BY part_id HAVING COUNT(*)=12) x)='2001,2002,2003,2004,2006,2007,2009,2010'
    AND (SELECT COUNT(*) FROM workshop_part WHERE workshop_id IN ('EZ-202','XA-302'))=16

  UNION ALL SELECT 'S08', '12种零件全都有制造车间、有库存、用于BOM；所有制造零件均至少被一款产品使用',
    (SELECT COUNT(DISTINCT part_id) FROM workshop_part)=12
    AND (SELECT COUNT(DISTINCT part_id) FROM part_stock)=12
    AND (SELECT COUNT(DISTINCT part_id) FROM product_part)=12
    AND (SELECT COUNT(*) FROM (SELECT part_id FROM product_part GROUP BY part_id HAVING COUNT(*)<1) x)=0

  UNION ALL SELECT 'S09', '生产—零件配套1：每个总装车间生产机型的每种BOM零件都能在本厂制造（违规0）',
    (SELECT COUNT(*) FROM workshop_product wp
     JOIN workshop w ON w.workshop_id=wp.workshop_id
     JOIN product_part pp ON pp.product_id=wp.product_id
     WHERE NOT EXISTS (
       SELECT 1 FROM workshop_part wpt JOIN workshop w2 ON w2.workshop_id=wpt.workshop_id
       WHERE w2.factory_id=w.factory_id AND wpt.part_id=pp.part_id))=0

  UNION ALL SELECT 'S10', '生产—零件配套2：每个零部件车间制造的零件均被本厂至少一款机型使用；没有无用户工厂造该零件（违规0）',
    (SELECT COUNT(*) FROM workshop_part wpt
     JOIN workshop w ON w.workshop_id=wpt.workshop_id
     WHERE NOT EXISTS (
       SELECT 1 FROM workshop_product wp JOIN workshop w2 ON w2.workshop_id=wp.workshop_id
       JOIN product_part pp ON pp.product_id=wp.product_id
       WHERE w2.factory_id=w.factory_id AND pp.part_id=wpt.part_id))=0

  UNION ALL SELECT 'S11', '零件库存：28条、4690件；SZ-WH02 12种2355件，EZ-WH02 8种1300件，XA-WH02 8种1035件；每厂库存品种=制造品种',
    (SELECT SUM(quantity) FROM part_stock)=4690
    AND (SELECT GROUP_CONCAT(CONCAT(wh,'/',k,'/',q) ORDER BY FIELD(wh,'SZ-WH02','EZ-WH02','XA-WH02') SEPARATOR ',')
         FROM (SELECT warehouse_id wh,COUNT(*) k,SUM(quantity) q FROM part_stock GROUP BY warehouse_id) x)='SZ-WH02/12/2355,EZ-WH02/8/1300,XA-WH02/8/1035'
    AND (SELECT COUNT(*) FROM workshop_part wpt JOIN workshop w ON w.workshop_id=wpt.workshop_id JOIN warehouse wh ON wh.factory_id=w.factory_id AND wh.warehouse_id LIKE '%-WH02' LEFT JOIN part_stock ps ON ps.warehouse_id=wh.warehouse_id AND ps.part_id=wpt.part_id WHERE ps.part_id IS NULL)=0
    AND (SELECT COUNT(*) FROM part_stock ps JOIN warehouse wh ON wh.warehouse_id=ps.warehouse_id WHERE NOT EXISTS (SELECT 1 FROM workshop_part wpt JOIN workshop w ON w.workshop_id=wpt.workshop_id WHERE w.factory_id=wh.factory_id AND wpt.part_id=ps.part_id))=0

  UNION ALL SELECT 'S12', '产品库存：34条、588件；SZ-WH01共12种273件，EZ-WH01、XA-WH01各11种219件、96件；原11款各在3个成品仓，Matrice5T仅深圳有12件',
    (SELECT SUM(quantity) FROM product_stock)=588
    AND (SELECT GROUP_CONCAT(CONCAT(wh,'/',k,'/',q) ORDER BY FIELD(wh,'SZ-WH01','EZ-WH01','XA-WH01') SEPARATOR ',')
         FROM (SELECT warehouse_id wh,COUNT(*) k,SUM(quantity) q FROM product_stock GROUP BY warehouse_id) x)='SZ-WH01/12/273,EZ-WH01/11/219,XA-WH01/11/96'
    AND (SELECT COUNT(*) FROM product_stock WHERE product_id=1012)=1
    AND (SELECT warehouse_id FROM product_stock WHERE product_id=1012)='SZ-WH01'
    AND (SELECT COUNT(*) FROM (SELECT product_id FROM product_stock WHERE product_id<>1012 GROUP BY product_id HAVING COUNT(*)=3) x)=11
    AND (SELECT COUNT(*) FROM product_stock ps JOIN warehouse wh ON wh.warehouse_id=ps.warehouse_id WHERE wh.warehouse_id NOT LIKE '%-WH01')=0

  UNION ALL SELECT 'S13', '编号规范：工厂SZ/EZ/XA-F01；车间每厂101总装+102零部件；仓库每厂WH01成品+WH02零部件；职工号261001～261021连续（18在职+3离职）',
    (SELECT GROUP_CONCAT(factory_id ORDER BY factory_id SEPARATOR ',') FROM factory)='EZ-F01,SZ-F01,XA-F01'
    AND (SELECT COUNT(*) FROM workshop WHERE LEFT(workshop_id,2)=LEFT(factory_id,2) AND workshop_id REGEXP '^(SZ|EZ|XA)-[0-9]{3}$')=6
    AND (SELECT COUNT(*) FROM warehouse WHERE LEFT(warehouse_id,2)=LEFT(factory_id,2) AND warehouse_id REGEXP '^(SZ|EZ|XA)-WH0[12]$')=6
    AND (SELECT MIN(worker_id)='261001' AND MAX(worker_id)='261021' AND COUNT(*)=21 AND COUNT(DISTINCT worker_id)=21 FROM worker WHERE worker_id REGEXP '^261[0-9]{3}$')

  UNION ALL SELECT 'S14', '12款产品官方名称与价格逐条一致；新增Matrice5T为57488元',
    (SELECT COUNT(*) FROM (
      SELECT 1001 AS id,'DJI Avata 360' AS name,2788.00 AS price
      UNION ALL SELECT 1002,'DJI Avata 2',2539.00 UNION ALL SELECT 1003,'DJI Mini 4 Pro',4788.00
      UNION ALL SELECT 1004,'DJI Mini 5 Pro',4788.00 UNION ALL SELECT 1005,'DJI Neo',1099.00
      UNION ALL SELECT 1006,'DJI Neo 2',1499.00 UNION ALL SELECT 1007,'DJI Mavic 3 Pro',12499.00
      UNION ALL SELECT 1008,'DJI Mavic 4 Pro',13888.00 UNION ALL SELECT 1009,'DJI Air 3S',6988.00
      UNION ALL SELECT 1010,'DJI Lito 1',1999.00 UNION ALL SELECT 1011,'DJI Flip',2228.00
      UNION ALL SELECT 1012,'DJI Matrice 5T',57488.00
    ) expected JOIN product p ON p.product_id=expected.id AND p.product_name=expected.name AND p.price=expected.price)=12

  UNION ALL SELECT 'S15', '当前版14张表（13业务表+audit_log）、无生产工单/库存流水；39个AFTER审计触发器覆盖13张业务表的增删改；12个CHECK，员工在职状态与日期约束、审计来源约束正常',
    (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE())=14
    AND (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME IN ('production_order','stock_transaction'))=0
    AND (SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE())=39
    AND (SELECT COUNT(DISTINCT EVENT_OBJECT_TABLE) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE())=13
    AND (SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() AND ACTION_TIMING='AFTER' AND EVENT_MANIPULATION='INSERT')=13
    AND (SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() AND ACTION_TIMING='AFTER' AND EVENT_MANIPULATION='UPDATE')=13
    AND (SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() AND ACTION_TIMING='AFTER' AND EVENT_MANIPULATION='DELETE')=13
    AND (SELECT COUNT(*) FROM product WHERE price<0)=0
    AND (SELECT COUNT(*) FROM part WHERE price<0 OR weight<=0)=0
    AND (SELECT COUNT(*) FROM product_part WHERE quantity<=0)=0
    AND (SELECT COUNT(*) FROM worker WHERE age NOT BETWEEN 18 AND 65 OR gender NOT IN ('男','女'))=0
    AND (SELECT COUNT(*) FROM worker WHERE employment_status NOT IN ('在职','离职'))=0
    AND (SELECT COUNT(*) FROM worker WHERE (employment_status='在职' AND leave_date IS NOT NULL) OR (employment_status='离职' AND (leave_date IS NULL OR leave_date<hire_date)) OR hire_date>DATE('2026-12-19'))=0
    AND (SELECT COUNT(*) FROM worker WHERE employment_status='离职')=3
    AND (SELECT COUNT(*) FROM product_stock WHERE quantity<0)=0
    AND (SELECT COUNT(*) FROM part_stock WHERE quantity<0)=0
    AND (SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA=DATABASE() AND CONSTRAINT_TYPE='CHECK')=12
    AND (SELECT COUNT(*) FROM audit_log WHERE audit_source NOT IN ('app','sample','seed'))=0
    AND (SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() AND ACTION_STATEMENT LIKE '%operator_account%')=39

  UNION ALL SELECT 'S16', '基线日志290条=287条seed初始化INSERT+临时工人261999的3条sample INSERT/UPDATE/DELETE；含全部13张业务表；审计来源、changed_fields与实际变化列正确；UPDATE仅记录字段变化；operator_account列、索引存在且基线/种子为NULL',
    (SELECT COUNT(*) FROM audit_log WHERE operation_type='INSERT')=288
    AND (SELECT COUNT(*) FROM audit_log WHERE operation_type='UPDATE')=1
    AND (SELECT COUNT(*) FROM audit_log WHERE operation_type='DELETE')=1
    AND (SELECT COUNT(DISTINCT table_name) FROM audit_log)=13
    AND (SELECT COUNT(*) FROM audit_log WHERE operator_name='root')=290
    AND (SELECT COUNT(*) FROM audit_log WHERE (operation_type='INSERT' AND old_data IS NULL AND new_data IS NOT NULL) OR (operation_type='UPDATE' AND old_data IS NOT NULL AND new_data IS NOT NULL) OR (operation_type='DELETE' AND old_data IS NOT NULL AND new_data IS NULL))=290
    AND (SELECT COUNT(*) FROM audit_log WHERE record_key='261999')=3
    AND (SELECT GROUP_CONCAT(operation_type ORDER BY log_id) FROM audit_log WHERE record_key='261999')='INSERT,UPDATE,DELETE'
    AND (SELECT JSON_UNQUOTE(JSON_EXTRACT(old_data,'$.job_type')) FROM audit_log WHERE record_key='261999' AND operation_type='UPDATE')='测试员'
    AND (SELECT JSON_UNQUOTE(JSON_EXTRACT(new_data,'$.job_type')) FROM audit_log WHERE record_key='261999' AND operation_type='UPDATE')='装配工'
    AND (SELECT JSON_UNQUOTE(JSON_EXTRACT(old_data,'$.employment_status')) FROM audit_log WHERE record_key='261999' AND operation_type='UPDATE')='在职'
    AND (SELECT JSON_UNQUOTE(JSON_EXTRACT(new_data,'$.hire_date')) FROM audit_log WHERE record_key='261999' AND operation_type='UPDATE')='2024-06-03'
    AND (SELECT JSON_TYPE(JSON_EXTRACT(old_data,'$.leave_date')) FROM audit_log WHERE record_key='261999' AND operation_type='UPDATE')='NULL'
    AND (SELECT COUNT(*) FROM audit_log WHERE audit_source='seed')=287
    AND (SELECT COUNT(*) FROM audit_log WHERE audit_source='sample')=3
    AND (SELECT COUNT(*) FROM audit_log WHERE audit_source='app')=0
    AND (SELECT COUNT(*) FROM audit_log WHERE audit_source='seed' AND operation_type='INSERT' AND changed_fields IS NULL)=287
    AND (SELECT changed_fields FROM audit_log WHERE record_key='261999' AND operation_type='UPDATE')='job_type'
    AND (SELECT COUNT(*) FROM audit_log WHERE operation_type='UPDATE' AND (changed_fields IS NULL OR changed_fields=''))=0
    AND (SELECT COUNT(*) FROM audit_log WHERE operation_type<>'UPDATE' AND changed_fields IS NOT NULL)=0
    AND (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='audit_log' AND COLUMN_NAME='operator_account')=1
    AND (SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='audit_log' AND INDEX_NAME='idx_audit_account_time')=2
    AND (SELECT COUNT(*) FROM audit_log WHERE operator_account IS NULL)=290
    AND (SELECT COUNT(*) FROM worker WHERE worker_id='261999')=0

  UNION ALL SELECT 'S17', '三个中文业务账号及权限正确：超级管理员全库全权；管理员可读13张业务表与audit_log（仅SELECT），只能新增员工或更新在职状态/离职日期，不能改员工资料或DELETE；只读用户仅可读13张业务表、不可读audit_log',
    (SELECT COUNT(*) FROM mysql.user WHERE user IN ('超级管理员','管理员','只读用户') AND host='localhost')=3
    AND (SELECT COUNT(*) FROM mysql.user WHERE user LIKE 'drone_%')=0
    AND (SELECT COUNT(*) FROM information_schema.SCHEMA_PRIVILEGES WHERE TABLE_SCHEMA='drone_inventory' AND GRANTEE="'超级管理员'@'localhost'" AND IS_GRANTABLE='YES')=18
    AND (SELECT COUNT(*) FROM information_schema.SCHEMA_PRIVILEGES WHERE TABLE_SCHEMA='drone_inventory' AND GRANTEE="'管理员'@'localhost'")=0
    AND (SELECT COUNT(*) FROM information_schema.TABLE_PRIVILEGES WHERE TABLE_SCHEMA='drone_inventory' AND GRANTEE="'管理员'@'localhost'")=21
    AND (SELECT GROUP_CONCAT(DISTINCT TABLE_NAME ORDER BY TABLE_NAME) FROM information_schema.TABLE_PRIVILEGES WHERE TABLE_SCHEMA='drone_inventory' AND GRANTEE="'管理员'@'localhost'")='audit_log,factory,part,part_category,part_stock,product,product_category,product_part,product_stock,warehouse,worker,workshop,workshop_part,workshop_product'
    AND (SELECT GROUP_CONCAT(PRIVILEGE_TYPE ORDER BY PRIVILEGE_TYPE) FROM information_schema.TABLE_PRIVILEGES WHERE TABLE_SCHEMA='drone_inventory' AND GRANTEE="'管理员'@'localhost'" AND TABLE_NAME='audit_log')='SELECT'
    AND (SELECT GROUP_CONCAT(PRIVILEGE_TYPE ORDER BY PRIVILEGE_TYPE) FROM information_schema.TABLE_PRIVILEGES WHERE TABLE_SCHEMA='drone_inventory' AND GRANTEE="'管理员'@'localhost'" AND TABLE_NAME='worker')='INSERT,SELECT'
    AND (SELECT COUNT(*) FROM information_schema.COLUMN_PRIVILEGES WHERE TABLE_SCHEMA='drone_inventory' AND GRANTEE="'管理员'@'localhost'")=2
    AND (SELECT GROUP_CONCAT(CONCAT(TABLE_NAME,'.',COLUMN_NAME) ORDER BY COLUMN_NAME) FROM information_schema.COLUMN_PRIVILEGES WHERE TABLE_SCHEMA='drone_inventory' AND GRANTEE="'管理员'@'localhost'")='worker.employment_status,worker.leave_date'
    AND (SELECT GROUP_CONCAT(PRIVILEGE_TYPE ORDER BY PRIVILEGE_TYPE) FROM information_schema.TABLE_PRIVILEGES WHERE TABLE_SCHEMA='drone_inventory' AND GRANTEE="'管理员'@'localhost'" AND TABLE_NAME='product_stock')='DELETE,INSERT,SELECT,UPDATE'
    AND (SELECT GROUP_CONCAT(PRIVILEGE_TYPE ORDER BY PRIVILEGE_TYPE) FROM information_schema.TABLE_PRIVILEGES WHERE TABLE_SCHEMA='drone_inventory' AND GRANTEE="'管理员'@'localhost'" AND TABLE_NAME='part_stock')='DELETE,INSERT,SELECT,UPDATE'
    AND (SELECT COUNT(*) FROM information_schema.SCHEMA_PRIVILEGES WHERE TABLE_SCHEMA='drone_inventory' AND GRANTEE="'只读用户'@'localhost'")=0
    AND (SELECT COUNT(*) FROM information_schema.TABLE_PRIVILEGES WHERE TABLE_SCHEMA='drone_inventory' AND GRANTEE="'只读用户'@'localhost'")=13
    AND (SELECT COUNT(*) FROM information_schema.TABLE_PRIVILEGES WHERE TABLE_SCHEMA='drone_inventory' AND GRANTEE="'只读用户'@'localhost'" AND PRIVILEGE_TYPE='SELECT')=13
    AND (SELECT COUNT(*) FROM information_schema.TABLE_PRIVILEGES WHERE TABLE_SCHEMA='drone_inventory' AND GRANTEE="'只读用户'@'localhost'" AND TABLE_NAME='audit_log')=0
) checks;
