-- ============================================================
-- 翼仓 AeroStock · BuildAdmin 二次开发演示安装脚本
-- 仅用于本地课程演示。执行前请确认已经运行 BuildAdmin 安装迁移。
-- 内容：站点名称、三个演示管理员/分组、库存业务菜单。
-- 默认超级管理员组 id=1 保持 rules='*'，拥有全部权限。
-- ============================================================

USE `buildadmin_drone`;

UPDATE `ba_config` SET `value` = '翼仓 AeroStock' WHERE `name` = 'site_name';

-- 调整默认控制台和系统菜单的显示名称；隐藏与本项目无关的演示菜单。
UPDATE `ba_admin_rule` SET `title` = '工作台', `icon` = 'fa fa-dashboard' WHERE `id` = 1;
UPDATE `ba_admin_rule` SET `title` = '权限与账号', `icon` = 'fa fa-shield' WHERE `id` = 2;
UPDATE `ba_admin_rule` SET `title` = '系统设置', `icon` = 'fa fa-sliders' WHERE `id` = 44;
-- 会员前台、模块市场、CRUD生成、数据安全不展示；系统设置下不提供“系统配置”“附件管理”入口。
UPDATE `ba_admin_rule` SET `status` = 0 WHERE `id` IN (21, 45, 48, 55, 78, 84);

-- 自定义库存业务菜单（200～299为项目保留ID）。
DELETE FROM `ba_admin_rule` WHERE `id` BETWEEN 200 AND 299;
INSERT INTO `ba_admin_rule`
(`id`,`pid`,`type`,`title`,`name`,`path`,`icon`,`menu_type`,`url`,`component`,`keepalive`,`extend`,`remark`,`weigh`,`status`,`update_time`,`create_time`) VALUES
(200, 0, 'menu_dir', '库存中心', 'droneStock', 'droneStock', 'fa fa-cubes', NULL, '', '', 0, 'none', '成品库存与零件库存', 900, 1, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
(201, 200, 'menu', '成品库存', 'drone/stockProduct', 'drone/stockProduct', 'fa fa-cube', 'tab', '', '/src/views/backend/drone/stockProduct/index.vue', 1, 'none', '产品库存余额，可手工/批量调整', 899, 1, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
(202, 200, 'menu', '零件库存', 'drone/stockPart', 'drone/stockPart', 'fa fa-cogs', 'tab', '', '/src/views/backend/drone/stockPart/index.vue', 1, 'none', '零件库存余额，可手工/批量调整', 898, 1, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
(210, 0, 'menu_dir', '产品中心', 'productCenter', 'productCenter', 'fa fa-cube', NULL, '', '', 0, 'none', '整机、零件、生产布局与工厂车间', 880, 1, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
(211, 210, 'menu', '整机档案', 'drone/products', 'drone/products', 'fa fa-paper-plane', 'tab', '', '/src/views/backend/drone/products/index.vue', 1, 'none', '12款整机及BOM', 889, 1, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
(212, 210, 'menu', '零件档案', 'drone/parts', 'drone/parts', 'fa fa-cubes', 'tab', '', '/src/views/backend/drone/parts/index.vue', 1, 'none', '12种零件及使用范围', 888, 1, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
(221, 210, 'menu', '生产布局', 'drone/production', 'drone/production', 'fa fa-sitemap', 'tab', '', '/src/views/backend/drone/production/index.vue', 1, 'none', '三地整机定点与零件制造配套', 887, 1, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
(242, 210, 'menu', '工厂车间', 'drone/organization', 'drone/organization', 'fa fa-building-o', 'tab', '', '/src/views/backend/drone/organization/index.vue', 1, 'none', '三地工厂与所属车间信息；所有角色可读，仅超级管理员可修改', 886, 1, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
(240, 0, 'menu_dir', '员工管理', 'employeeManagement', 'employeeManagement', 'fa fa-users', NULL, '', '', 0, 'none', '员工档案与离职管理', 890, 1, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
(222, 240, 'menu', '工人信息', 'drone/workers', 'drone/workers', 'fa fa-id-card-o', 'tab', '', '/src/views/backend/drone/workers/index.vue', 1, 'none', '员工档案，含在职状态、入职和离职日期', 879, 1, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
(241, 240, 'menu', '离职员工', 'drone/resignedWorkers', 'drone/resignedWorkers', 'fa fa-user-times', 'tab', '', '/src/views/backend/drone/workers/index.vue', 1, 'none', '离职员工视图，默认筛选在职状态=离职', 878, 1, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
(230, 0, 'menu', '审计日志', 'drone/logs', 'drone/logs', 'fa fa-history', 'tab', '', '/src/views/backend/drone/logs/index.vue', 1, 'none', '所有业务表的增删改留痕', 860, 1, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());

-- 初始三个演示管理员；BuildAdmin用户名必须为字母开头（登录表单校验），
-- v1.0账号：superadmin / admin / liuyaowei；liuyaowei 页面显示名称为“普通用户”。
-- 密码为本地演示口令；账号密码统一见 docs/账号密码.md。
-- 业务权限按“有效分组”解析（Base.php），不按用户名硬编码：
--   规则含 * 的超级管理员组(id=1) → super → inventory_super → MySQL 超级管理员
--   业务管理员组(id=5)          → manager → inventory_manager → MySQL 管理员
--   未分组、普通用户组(6)或其他组 → viewer → inventory_viewer → MySQL 只读用户
-- 因此管理员管理页新建的账号只要加入业务管理员组，就与 admin 拥有相同业务权限；
-- 加入超级管理员组则拥有全部业务权限。多分组取最高角色，权限缓存仅在当前请求内有效。
UPDATE `ba_admin_group` SET `name` = '超级管理员组' WHERE `id` = 1;
DELETE FROM `ba_admin_group` WHERE `id` IN (5, 6);
-- 业务管理员组、普通用户组均开放系统设置→个人资料（44/52），并授予该页面自带的按钮规则：
-- 20=读取自己的后台操作日志（AdminLog原生查询仅限本人），53=查看资料，54=保存本人资料。
-- 管理员(组5)额外拥有自定义审计日志(230)的查看权限；普通用户(组6)不授予。
-- 均不授予附件管理(48)、系统配置(45)、管理员日志菜单(19)、角色/管理员/菜单管理。
INSERT INTO `ba_admin_group` (`id`,`pid`,`name`,`rules`,`status`,`update_time`,`create_time`) VALUES
(5, 0, '业务管理员组', '1,200,201,202,210,211,212,221,242,240,222,241,230,44,52,20,53,54', 1, UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
(6, 0, '普通用户组', '1,200,201,202,210,211,212,221,242,240,222,241,44,52,20,53,54', 1, UNIX_TIMESTAMP(), UNIX_TIMESTAMP());

DELETE FROM `ba_admin_group_access` WHERE `uid` IN (1, 2, 3);
INSERT INTO `ba_admin_group_access` (`uid`,`group_id`) VALUES (1,1),(2,5),(3,6);

DELETE FROM `ba_admin` WHERE `id` IN (2, 3);
UPDATE `ba_admin` SET
  `username` = 'superadmin', `nickname` = '超级管理员', `email` = '',
  `mobile` = '', `password` = '$2y$12$eW93DNf33l/ceWA20KurDOFLB01kFZSmEd.eJJg4tb8.YGRPr57ly',
  `salt` = '', `motto` = '', `status` = 'enable', `update_time` = UNIX_TIMESTAMP()
WHERE `id` = 1;
INSERT INTO `ba_admin`
(`id`,`username`,`nickname`,`avatar`,`email`,`mobile`,`login_failure`,`last_login_time`,`last_login_ip`,`password`,`salt`,`motto`,`status`,`update_time`,`create_time`) VALUES
(2, 'admin', '管理员', '', '', '', 0, NULL, '', '$2y$12$RxzAM4hfR3Ky722SHVA3te9//xcTkkFfRcAM5.Pv2DaCy6sO1WpWS', '', '', 'enable', UNIX_TIMESTAMP(), UNIX_TIMESTAMP()),
(3, 'liuyaowei', '普通用户', '', '', '', 0, NULL, '', '$2y$12$cPziVvDZSTqbeNsCf3FBxexthrH9DWvX6eUn0.EVVvfRoNAqVeRVW', '', '', 'enable', UNIX_TIMESTAMP(), UNIX_TIMESTAMP());

-- 业务账号权限已在 drone_inventory 的 sql/03_users_and_permissions.sql 中配置。
