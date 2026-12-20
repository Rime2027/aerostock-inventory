# AeroStock Inventory · 技术与数据总览

**翼仓 · 无人机工厂库存管理系统** · 当前版本 **v1.3**

AeroStock Inventory 面向深圳、鄂州、西安三地工厂，围绕库存余额、生产配套、员工档案和可追溯审计构建。本文是项目的技术总览与文档入口；更详细的设计、实现、数据库和验收说明见下方文档导航。

## 1. 项目一览

| 项目 | 当前设计 |
|---|---|
| 技术栈 | PHP 8.4 / ThinkPHP 8（BuildAdmin v2.3.9）、Vue 3 + TypeScript + Vite + Element Plus、MySQL 8.0 |
| 业务数据库 | `drone_inventory`：13 张业务表 + `audit_log`，15 个外键、12 个 CHECK、39 个审计触发器 |
| 演示基线 | 12 款整机、12 种零件、6 个车间、6 个仓库；成品库存 34 条 588 件，零件库存 28 条 4,690 件 |
| 员工基线 | 21 份档案（在职 18、离职 3）；支持新增、编辑（仅超级管理员）、办理离职；**列表按职工号升序**；所属车间只显示一行“车间号 · 类型”；工种把厂长、车间主任列为管理职位 |
| 组织主数据 | 产品中心→工厂车间：三地工厂与六个车间的可视化页面；全部登录角色可读，**仅超级管理员可修改**，保存前二次警告并展示变更旧→新 |
| 库存维护 | 仅保留 `product_stock`、`part_stock` 两张余额表，手工单条 / 勾选批量调整，不设库存流水、不自动记账 |
| 审计 | `INSERT`、`DELETE` 及**字段实际变化的 `UPDATE`** 由触发器自动写入；`audit_source` 区分 app / sample / seed，`changed_fields` 记录变化列；`operator_account` 记录实际操作账号，`operator_name` 保留数据库角色 |
| 权限 | 按 BuildAdmin 有效分组解析角色（非用户名硬编码）；超级管理员 / 管理员 / 普通用户三层一致：菜单按钮 → 业务 API → 真实 MySQL 账号授权 |
| 界面主题 | 浅色 / **暗黑模式** 双主题；右上角齿轮→布局配置切换即时生效并记住偏好。暗黑以深海军蓝 `#080f1b/#111c2e` 为底，统一外壳、表格、输入、弹窗、抽屉、标签、滚动条和所有业务页 |
| 自动审计 | `tests/02_data_audit.sql` 共 31 项，当前全部 PASS |

## 2. 技术架构

```text
Vue 3 + Element Plus（BuildAdmin 后台）
  └─ /admin/drone.<Controller>/<action>（业务 API）
       └─ drone 控制器：Base / Dashboard / Stock / Catalog / Organization / Workers / Logs
            └─ 每个业务角色对应独立 MySQL 连接；@audit_account 记录实际登录账号
                 └─ drone_inventory（GRANT 权限 + 39 个审计触发器 → audit_log）
```

- 前端源码：`buildadmin/web/`；业务 API：`buildadmin/app/admin/controller/drone/`。
- 管理元数据库：`buildadmin_drone`；业务数据库：`drone_inventory`，两库分离。
- **角色按分组决定**：`superadmin` / `admin` / `liuyaowei` 只是初始演示账号，不是权限白名单。任何新建后台账号加入“业务管理员组”(id=5)，即与 `admin` 一样拥有库存维护、员工新增/离职、审计只读权限；加入规则含 `*` 的超级管理员组等价于超级管理员；未分组、普通用户组(6)及其他默认按只读。多分组取最高角色，权限异常时失败关闭为只读。
- `.env`、本地数据库口令、`_tools/` 运行时和构建产物不进入 Git。生产前端由 `buildadmin/web/dist` 复制到 `buildadmin/public/`，与 PHP API 同源运行。

## 3. 文档导航

| 文档 | 内容 |
|---|---|
| [账号密码](账号密码.md) | 后台登录账号与 MySQL 业务账号（唯一凭据文档） |
| [数据库设计说明](数据库设计说明.md) | 业务规则、表结构、约束、审计、范例数据、脚本顺序 |
| [数据库用户与权限](数据库用户与权限.md) | 权限矩阵、列级授权、审计规则与实测结论 |
| [前端设计说明](frontend/设计说明.md) | 设计目标、视觉规范、逐页设计、权限交互、截图索引 |
| [实现与运行说明](frontend/实现与运行说明.md) | 启动方式、账号映射、源码结构、API、构建发布、验收结果 |
| [参考资料](references/README.md) | 课程模板与原始参考图的归档副本 |
| [文档索引](<翼仓 AeroStock v1.3 · 文档索引.md>) | 全部文档的简表 |
| [项目 README](../README.md) | GitHub 展示首页：功能、架构、权限模型、截图与验证摘要 |
| [使用说明](../使用说明.md) | 面向首次使用者的操作说明、启动与常见问题 |

## 4. 启动项目

第一次运行请直接按[快速开始指南](../快速开始.md)逐步操作；下面仅作速查。需要 MySQL 80 服务运行。当前 `8000`、`1818` 服务不会开机自动存在，按需启动：

1. **生产网站（8000）**：双击项目根目录 `启动网站.cmd`；或执行 `Set-Location 'C:\Users\xy\Desktop\MySQL项目'; .\启动网站.cmd`。
2. **开发地址（1818，可选）**：先运行 8000，再双击 `启动开发地址.cmd`。依赖已安装在 `buildadmin/web/node_modules`。
3. 浏览器打开 `http://127.0.0.1:8000/index.html#/admin/login`；登录后从侧栏进入工作台、库存中心、员工管理、产品中心、审计日志。

需要让同一局域网内的手机/其他电脑访问：关闭本机旧8000服务窗口，改为双击 `启动局域网网站.cmd`（绑定 `0.0.0.0:8000`），用 `ipconfig` 查到本机 WLAN/以太网 IPv4 后访问 `http://<本机IPv4>:8000/index.html#/admin/login`；首次可能需在 Windows 防火墙允许专用网络入站 TCP8000。演示口令只适合可信局域网，完整步骤见[使用说明](../使用说明.md)第10.5节。

> `启动网站.cmd` 已封装便携 PHP 8.4 与扩展参数；命令窗口需保持打开。完整步骤与排障见[使用说明](../使用说明.md)与[实现与运行说明](frontend/实现与运行说明.md)。

## 5. 数据库脚本顺序

全新建库或重建必须**先建审计触发器，再写演示数据**：

1. `sql/01_create_drone_inventory.sql`：创建 13 张业务表与 `audit_log`、约束、索引。
2. `sql/04_audit_triggers.sql`：创建 39 个审计触发器。
3. `sql/02_seed_demo_data.sql`：清空业务表和日志，写入 287 条业务数据与演示日志。
4. `sql/03_users_and_permissions.sql`：创建三个中文 MySQL 业务账号并授权。
5. 运行 `tests/02_data_audit.sql`：预期 **31 项 PASS**。

仅恢复演示数据可直接重跑 `sql/02_seed_demo_data.sql`（会清空业务表与日志后重建）。审计基线为 290 条：`seed` 初始化 287 条、`sample` 演示 3 条、`app` 0 条；真实业务操作后 `app` 实时追加。

## 6. 当前范围

- 库存直接维护余额，不引入生产工单、库存流水、采购、销售、批次库位。
- 产品名称与官网价参考公开信息；工厂、员工、成本、BOM、库存为课程演示数据。
- 仅本机演示使用；公网部署需更换所有口令、启用验证码与 HTTPS，并限制 MySQL/PHP 服务暴露范围。
- 项目统一英文名为 **AeroStock Inventory**；仓库名 `aerostock-inventory`，主分支 `main`。
