<div align="center">

# AeroStock Inventory

### 翼仓 · 无人机工厂库存管理系统 · v1.0

**English name:** AeroStock Inventory（short: AeroStock） · **Repository:** `aerostock-inventory`

面向深圳、鄂州、西安三地工厂的课程设计级库存与员工管理平台：把库存余额、生产配套、员工档案与每一次数据变更，放进同一个清晰、克制、可追溯的后台。

[![Version](https://img.shields.io/badge/version-v1.0-2563eb?style=flat-square)](#)
[![Vue](https://img.shields.io/badge/Vue-3.5-42b883?style=flat-square&logo=vue.js&logoColor=white)](#)
[![TypeScript](https://img.shields.io/badge/TypeScript-5-3178c6?style=flat-square&logo=typescript&logoColor=white)](#)
[![MySQL](https://img.shields.io/badge/MySQL-8.0-4479a1?style=flat-square&logo=mysql&logoColor=white)](#)
[![BuildAdmin](https://img.shields.io/badge/BuildAdmin-2.3.9-4f46e5?style=flat-square)](https://www.buildadmin.com/)
[![Audit](https://img.shields.io/badge/database%20audit-31%20PASS-10b981?style=flat-square)](#质量验证)

[系统总览](#系统总览) · [核心能力](#核心能力) · [设计框架](#设计框架结构) · [权限模型](#权限模型) · [质量验证](#质量验证) · [使用说明](使用说明.md)

</div>

---

## 系统总览

![翼仓 AeroStock 工作台](docs/frontend/screenshots/30-sidebar-multi-open-v1.0.png)

<details>
<summary><b>展开查看界面实拍</b></summary>

| 成品库存与筛选 | 员工管理 · 单行筛选 · 复制姓名 |
|:---:|:---:|
| ![成品库存](docs/frontend/screenshots/03-stock-product.png) | ![员工管理](docs/frontend/screenshots/09-workers.png) |
| **离职员工 · 红色离职日期** | **新增工人弹窗 · 字段级校验** |
| ![离职员工](docs/frontend/screenshots/22-resigned-employees.png) | ![新增工人](docs/frontend/screenshots/14-worker-add-dialog.png) |
| **工厂与车间 · 仅超管可编辑** | **保存前警告 · 旧值→新值预览** |
| ![工厂与车间](docs/frontend/screenshots/37-organization-factories-workshops.png) | ![修改警告](docs/frontend/screenshots/38-organization-edit-warning.png) |
| **暗黑模式 · 工作台** | **暗黑模式 · 工厂与车间** |
| ![暗黑工作台](docs/frontend/screenshots/41-dark-dashboard.png) | ![暗黑工厂车间](docs/frontend/screenshots/44-dark-organization.png) |

</details>

## 核心能力

| 模块 | 能力 |
|---|---|
| **三地库存** | 深圳 / 鄂州 / 西安 3 个成品仓与 3 个零部件仓；成品 34 条 588 件、零件 28 条 4,690 件；搜索 + 仓库/类别/机型下拉 + **带计数的库存状态快筛**；单条调整、勾选批量调整、实时预览、事务回滚 |
| **产品中心** | 12 款整机（11 消费级 + 1 行业机）、12 种零件（8 通用 + 4 深圳专用）；BOM 抽屉、参考价 / 模拟成本 / 毛利、生产定点与零件制造矩阵；**工厂车间页**用三色站点卡与六个车间单元展示三地制造网络，仅超级管理员可编辑，保存前二次警告 |
| **员工管理** | 21 份员工档案（在职 18、离职 3）；列表按职工号升序；所属车间只显示一行“SZ-101 · 整机总装”；工种把厂长、车间主任列为管理职位；增／改／离职全流程；8 项筛选单行紧凑排列；姓名一键复制；离职仅变更状态、不删除档案 |
| **审计留痕** | 39 个数据库触发器；`UPDATE` **仅在字段实际变化时写日志**并记录`changed_fields`，`audit_source`区分业务/演示样例/初始化数据；`operator_account`记录实际登录账号、`operator_name`保留数据库角色；默认只看业务操作，可切换初始化或全部；自然语言摘要 + 旧新快照 |
| **角色与安全** | 三层一致：界面按钮 / 后端接口 / MySQL 账号与列级授权；管理员可新增员工与办理离职但不可编辑，可只读查看审计；工厂车间信息仅超级管理员可改；普通用户纯只读且无审计入口 |
| **界面体验** | Vue 3 + Element Plus 定制浅色工作台、深海军蓝导航；多分组可同时展开；10px 卡片 / 6px 控件圆角；柔和输入焦点、字段级错误提示；分页 10（默认）/ 20 / 50 / 100 条 |
| **字体与可读性** | 中文界面 Microsoft YaHei UI、拉丁与数字 Segoe UI；数字统一等宽 `tabular-nums`；员工姓名 14px、正文 12–13.5px、标题 17–24px，告警/离职状态用语义色强化 |

## 设计框架结构

### 1. 信息架构

```text
翼仓 AeroStock v1.0
├─ 工作台
│   库存 KPI · 三地库存分布 · 工厂能力 · 库存排行与关注
├─ 库存中心
│  ├─ 成品库存（筛选 / 调整库存 / 批量调整）
│  └─ 零件库存（筛选 / 调整库存 / 批量调整）
├─ 员工管理
│  ├─ 工人信息（21 份档案 / 8 项筛选 / 复制姓名）
│  └─ 离职员工（同一页面预筛选在职状态 = 离职）
├─ 产品中心
│  ├─ 整机档案（产品卡片 / BOM 抽屉）
│  ├─ 零件档案（制造与库存范围 / 用途详情）
│  ├─ 生产布局（整机定点 × 零件制造/库存矩阵）
│  └─ 工厂车间（三地工厂与六个车间，仅超级管理员可编辑）
├─ 审计日志（超级管理员 / 管理员只读）
├─ 权限与账号（仅超级管理员 · BuildAdmin 原生）
└─ 系统设置 → 个人资料（所有角色可访问，仅维护本人资料）
```

### 2. 分层架构

```text
┌─────────────────────────────────────────────────────────────┐
│  浏览器 · Vue 3.5 + TypeScript + Element Plus + Pinia        │
│  views/backend/drone/* · components/drone/* · styles/drone   │
└──────────────────────────┬──────────────────────────────────┘
                           │ Axios + BuildAdmin token（batoken）
┌──────────────────────────▼──────────────────────────────────┐
│  业务 API · ThinkPHP / BuildAdmin 控制器                      │
│  Base（有效分组 → 角色 → 能力） → Dashboard / Stock / Catalog   │
│  Organization / Workers / Logs（写入前角色预检）                │
└──────────────────────────┬──────────────────────────────────┘
                           │ 按登录身份切换真实 MySQL 连接
          ┌────────────────┼─────────────────┐
          ▼                ▼                 ▼
   超级管理员连接     管理员连接          普通用户连接
   drone_inventory 业务库 · 13 张业务表 + audit_log
          │
          └─ 39 个 AFTER 触发器 → audit_log（旧/新 JSON + 实际账号）
```

### 3. 工程目录

```text
MySQL项目/
├─ buildadmin/                         # 官方 BuildAdmin v2.3.9 二次开发
│  ├─ app/admin/controller/drone/      # 业务控制器
│  │  ├─ Base.php                      # 登录、角色能力、业务库连接
│  │  ├─ Dashboard.php / Stock.php
│  │  ├─ Catalog.php / Workers.php
│  │  └─ Logs.php                      # 超级管理员/管理员可读，普通用户403
│  ├─ frontend_drone/install.sql       # 菜单、角色组、演示管理员账号
│  ├─ public/                          # 生产构建产物
│  └─ web/src/
│     ├─ api/drone.ts                  # 业务 API 封装
│     ├─ components/drone/             # PageHero / StockWorkspace / 清除筛选
│     ├─ layouts/backend/              # 侧栏、页签栏、管理员菜单
│     ├─ stores/config.ts              # 可同时展开、主题与布局默认值
│     ├─ styles/drone.scss             # 设计系统与全局覆盖
│     └─ views/backend/drone/          # 业务页面
│        ├─ stockProduct|stockPart/
│        ├─ products|parts/ · production/
│        ├─ workers/index.vue          # 工人信息与离职员工共用
│        └─ logs/ · dashboard.vue · login.vue
├─ sql/
│  ├─ 01_create_drone_inventory.sql    # 14 表、15 FK、12 CHECK
│  ├─ 02_seed_demo_data.sql            # 287 条业务演示数据
│  ├─ 03_users_and_permissions.sql     # 3 个中文 MySQL 业务账号
│  └─ 04_audit_triggers.sql            # 39 个审计触发器
├─ tests/02_data_audit.sql             # 31 项数据 / 约束 / 权限审计
├─ tools/                              # 种子与触发器生成器
├─ docs/
│  ├─ README.md                         # 技术与数据总览
│  ├─ 翼仓 AeroStock v1.0 · 文档索引.md  # 全部文档导航
│  ├─ frontend/                        # 前端设计、实现、截图
│  ├─ 数据库设计说明.md
│  ├─ 数据库用户与权限.md
│  ├─ 账号密码.md                      # 唯一账号凭据文档
│  └─ references/                     # 原始参考资料备份
├─ README.md                           # GitHub 展示版（本文）
├─ 使用说明.md                         # 简明使用说明
├─ 启动网站.cmd                        # 一键启动8000正式网站
├─ 启动局域网网站.cmd                  # 可选：让同一局域网的其他设备访问8000
└─ 启动开发地址.cmd                    # 可选启动1818开发地址
```

### 4. 界面设计系统

| 设计维度 | 规范 |
|---|---|
| 视觉气质 | 克制的航空企业后台：深海军蓝导航 + 浅灰工作区 + 白色内容卡片；仅登录页保留深色品牌视觉 |
| 暗黑模式 | 右上角齿轮→布局配置→“暗黑模式”开关即时切换并记忆偏好。深海军蓝底 `#080f1b`、表面 `#111c2e`、描边 `#25374e`，品牌蓝/青绿/琥珀/紫软标签在暗底保留语义；工作台、库存、产品、生产、组织、员工、审计以及弹窗/抽屉/警告/滚动条全部成套适配，非反色滤镜 |
| 色彩 | 主蓝 `#2563EB`；青绿表示健康 / 在职；琥珀表示关注或离职操作；离职日期红色 `#DC2626`；背景 `#F3F6FA` |
| 字体 | 界面：`Segoe UI` → `Microsoft YaHei UI` → `PingFang SC` 回退；数字：`Segoe UI` + `tabular-nums`；正文最小常用 11.5–12px，表格正文 13.5px、员工姓名/主内容 14px，页面标题 24px |
| 圆角 | 卡片 / 弹窗 10px；按钮 / 输入 6px；标签 4–6px；侧栏与顶栏平直无大圆角 |
| 导航 | 齐平深色侧栏，当前叶子亮蓝实底；父级不重复填色；**多个分组可同时展开** |
| 信息密度 | 筛选条单行紧凑；员工筛选 8 项同排；成品库存有搜索、仓库、类别、机型与充足/适中/关注分段计数快筛；结果徽标贴近标题；主要操作始终在页头右上 |
| 反馈 | 字段下方原位错误；复制 / 保存 / 离职 / 调整 Toast；按钮 loading；无结果一键清除；事务失败回滚 |
| 员工细节 | 姓名纯文本 + 小复制按钮；职工号 / 性别独立列；在职绿色标签；离职日期红色；办理离职独立确认弹窗 |
| 响应式 | 三列 / 两列 / 单列内容自适应；窄屏筛选行内横向滚动保持紧凑；抽屉随视口收缩 |

### 5. 数据模型

```text
factory 1──N workshop 1──N worker
   │            ├──N workshop_product N──1 product ──1 product_category
   │            ├──N workshop_part    N──1 part    ──1 part_category
   │            └──N worker.employment_status / hire_date / leave_date
   ├──N warehouse 1──N product_stock N──1 product
   │                     └── quantity（CHECK ≥ 0）
   └──N warehouse 1──N part_stock    N──1 part
product N──N part（product_part，BOM 单件用量 quantity）
业务表实际 INSERT / UPDATE（字段变化时） / DELETE → audit_log
  ├─ old_data / new_data：前后整行 JSON
  ├─ changed_fields：实际变化的列名
  ├─ operator_account：实际后台登录账号（旧日志为 NULL）
  ├─ operator_name：数据库角色账号（超级管理员/管理员/root）
  └─ audit_source：app 业务 / sample 演示样例 / seed 初始化
```

> 共 `13 张业务表 + audit_log`、`15 个外键`、`12 个 CHECK`、`39 个审计触发器`、`290` 条基线日志（287 初始化 + 3 演示样例）。无生产工单、无库存流水，保持课程设计范围克制。

## 权限模型

| 角色 / 初始演示账号 | 库存 | 员工管理 | 工厂车间 | 审计日志 | BuildAdmin 原生 |
|---|---|---|---|---|---|
| **超级管理员** `superadmin` | 查询、调整、批量 | 查询、**新增、编辑、离职** | 查看、**编辑工厂与车间** | 查看、筛选、快照 | 权限与账号、系统设置→个人资料 |
| **管理员** `admin` | 查询、调整、批量 | 查询、**新增、办理离职**；不可编辑 | 只读 | **查看、筛选、快照（只读）** | 系统设置→个人资料（仅本人） |
| **普通用户** `liuyaowei` | 只读查询 | 只读查询、可复制姓名 | 只读 | 无菜单、无 API、无数据 | 系统设置→个人资料（仅本人） |

- **权限由角色分组决定，不按用户名硬编码**：`superadmin`、`admin`、`liuyaowei` 只是初始账号。在“管理员管理”新建任意账号并加入 **业务管理员组**，就拥有与 `admin` 相同的库存维护、员工新增/离职、审计只读权限；加入超级管理员组才是全部权限；普通用户组、未分组或其他未知组默认只读。多个组取最高角色，异常时失败关闭为只读。
- 管理员（含业务管理员组的新账号）仅新增员工、办理离职；`Workers::save(is_new=false)` 返回 403，MySQL `worker` 仅允许列级 UPDATE `employment_status`、`leave_date`。
- 工厂与车间信息只允许超级管理员修改：`canEditOrganization` 仅 super；管理员、普通用户只读且保存 API 返回403。编辑需在警告弹窗确认，后端还会再次检查并拒绝“没有修改”的提交。
- 审计日志对超级管理员、管理员开放：管理员有菜单、工作台审计 KPI / 最近变更与只读快照；普通用户无菜单、API 403、工作台不返回审计数据。
- 管理员可 SELECT `audit_log`，但无 INSERT/UPDATE/DELETE 权限；普通用户只能查询 13 张业务表，也无 `audit_log` 的 SELECT 权限。
- 审计数据库逻辑：`audit_source='seed'`为初始化建账的287条INSERT，`sample`为3条演示样例，`app`为真实业务操作。所有有实际变化的 UPDATE 记录 `changed_fields`，无字段变化的 UPDATE 不产生日志。`operator_account`来自当前业务连接会话变量 `@audit_account`，可显示 `admin`、`superadmin`、`wuhaobo` 等实际登录账号；迁移前旧日志为 NULL 时界面回退显示角色账号。
- 系统设置仅保留“个人资料”：所有角色均可打开并保存自己的昵称、邮箱、手机号、签名或密码，并只查看自己的后台操作日志；附件管理入口已移除。
- **演示账号与初始口令统一见 [账号密码](docs/账号密码.md)**。

## 技术栈

| 层次 | 技术 |
|---|---|
| 前端 | Vue 3.5、TypeScript、Vite、Element Plus、Pinia、Axios |
| 后台基座 | BuildAdmin v2.3.9（ThinkPHP 8 / PHP 8.4） |
| 数据库 | MySQL 8.0；InnoDB、utf8mb4、触发器审计、CHECK、外键、列级权限 |
| 工程化 | pnpm、`vue-tsc`、Playwright Core 实拍与交互回归、Python 种子 / 触发器生成器 |

## 质量验证

| 验证项 | 结果 |
|---|---|
| TypeScript / Vue 类型检查 | `vue-tsc --noEmit` 通过，0 错误 |
| 生产构建 | `pnpm build` 通过并部署至 `buildadmin/public` |
| 浏览器回归 | 超级管理员全部业务页面正常；成品库存全部34/充足8/适中21/关注5，机型筛选 DJI Mini 4 Pro→3条；审计范围 业务3/初始化287/全部290，管理员可读并新增业务日志后变4/291、快照显示 changed_fields=quantity；普通用户审计API 403；三角色个人资料可用、脚本错误0 |
| 新页面与交互 | 工厂车间页：3 站点卡、6 车间单元、9 个超管编辑入口；修改触发警告弹窗并列出字段旧→新；管理员/普通用户无编辑按钮且写 API 403。员工所属车间仅一行；工种下拉9项以厂长、车间主任开头；无头浏览器错误0 |
| 实际账号审计 | superadmin 修改工厂厂长→还原：`operator_account=superadmin`、`operator_name=超级管理员`；admin 库存30→31→30：`operator_account=admin`、`operator_name=管理员`；审计页显示实际账号并按账号筛选，旧日志仍按角色回退 |
| 数据库审计 | `tests/02_data_audit.sql` 基线 **31 / 31 PASS**；14 表、15 外键、12 CHECK、39 触发器；测试已加入 `operator_account` 列/索引及39个触发器表达式断言 |
| 数据基线 | 成品库存 588 件 / 零件库存 4,690 件 / 员工 21（在职 18、离职 3）/ 日志 290 条 |
| 权限终检 | 旧账号无法登录；admin 编辑接口与日志接口 403；liuyaowei 全站只读；MySQL 列级越权 ERROR 1143、audit_log 读取 ERROR 1142 |

## 快速开始

详细环境、安装和重置步骤见 **[使用说明](使用说明.md)** 与 **[实现与运行说明](docs/frontend/实现与运行说明.md)**。

```text
生产预览：http://127.0.0.1:8000/index.html#/admin/login
开发预览：http://127.0.0.1:1818/#/admin/login
```

1. 按 `sql/01 → 04 → 02 → 03` 顺序初始化业务库（建表 → 触发器 → 演示数据 → 账号授权）。
2. 双击根目录 **`启动网站.cmd`** 启动 8000 正式服务；需要 1818 开发地址时再双击 **`启动开发地址.cmd`**。
3. 按 [账号密码](docs/账号密码.md) 登录；若需恢复演示数据，重新执行 `sql/02_seed_demo_data.sql`。
4. 需要让手机/其他电脑通过局域网 IP 访问：关闭旧8000窗口，双击 **`启动局域网网站.cmd`**，用 `ipconfig` 查本机 WLAN IPv4 并访问 `http://<本机IP>:8000/index.html#/admin/login`；首次可能需在 Windows 防火墙放行专用网络 TCP8000。详见[使用说明](使用说明.md)第10.5节。

## 文档导航

- [使用说明](使用说明.md)：首次上手、各角色怎么用、常见问题
- [技术 README](docs/README.md)：数据库、脚本顺序与前端总览
- [文档索引](<docs/翼仓 AeroStock v1.0 · 文档索引.md>)：全部文档导航
- [账号密码](docs/账号密码.md)：后台登录账号与 MySQL 业务账号
- [前端设计说明](docs/frontend/设计说明.md)：UI 规范、页面设计、交互与可访问性
- [实现与运行说明](docs/frontend/实现与运行说明.md)：目录、API、运行命令、回归记录
- [数据库设计说明](docs/数据库设计说明.md)：E-R、表结构、约束、触发器与审计
- [数据库用户与权限](docs/数据库用户与权限.md)：权限矩阵与实际验证

---

<div align="center">

**翼仓 AeroStock v1.0** · 课程设计作品 · 2026-12-19

让每一颗零件，都有迹可循。

</div>
