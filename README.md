<div align="center">

# AeroStock Inventory

### 翼仓 · 无人机工厂库存管理系统

**v1.3** · 面向多工厂协同的轻量级库存、生产配套、员工档案与审计平台

把分散在多个工厂、车间和仓库里的库存余额、生产范围、员工档案与数据变更，放进一个清晰、可查、可追溯的后台。

[![Version](https://img.shields.io/badge/version-v1.3-2563eb?style=flat-square)](快速开始.md)
[![PHP](https://img.shields.io/badge/PHP-8.4-777bb4?style=flat-square&logo=php&logoColor=white)](#技术栈)
[![Vue](https://img.shields.io/badge/Vue-3-42b883?style=flat-square&logo=vue.js&logoColor=white)](#技术栈)
[![TypeScript](https://img.shields.io/badge/TypeScript-5-3178c6?style=flat-square&logo=typescript&logoColor=white)](#技术栈)
[![MySQL](https://img.shields.io/badge/MySQL-8.0-4479a1?style=flat-square&logo=mysql&logoColor=white)](#技术栈)
[![License](https://img.shields.io/badge/license-MIT-10b981?style=flat-square)](LICENSE)

**[快速开始](快速开始.md)** · [功能概览](#功能概览) · [系统架构](#系统架构) · [数据库设计](#数据库设计) · [项目结构](#项目结构) · [文档导航](#文档导航)

</div>

---

![翼仓 AeroStock 工作台](docs/frontend/screenshots/30-sidebar-multi-open-v1.0.png)

## 项目简介

**AeroStock Inventory（翼仓）** 是一个基于 **Vue 3 + ThinkPHP 8 + MySQL 8.0** 的无人机工厂库存管理系统。项目以深圳、鄂州、西安三地工厂为背景，覆盖整机与零部件主数据、生产能力配置、库存余额维护、员工在职管理以及数据库级变更审计。

> 当前版本 **v1.3**：面向课程设计与本地演示的精简库存版本。库存以余额为核心，不引入采购、销售、生产工单或库存流水。

## 功能概览

- **多工厂库存**：三地工厂、六个仓库，分别维护成品库存与零件库存；支持搜索、组合筛选、单条调整和批量调整。
- **产品与生产配套**：整机档案、零件档案、整机 BOM、整机总装范围与零件制造范围；通过生产布局查看车间能力矩阵。
- **员工档案管理**：维护职工号、姓名、工种、所属车间、在职状态和入离职日期；离职保留档案，不物理删除。
- **数据库审计**：39 个 AFTER 触发器自动记录业务表增删改，保留旧值/新值 JSON、实际变化字段、操作账号和日志来源。
- **三级权限控制**：超级管理员、管理员、普通用户（只读）在菜单、接口和 MySQL 授权层保持一致，支持列级授权。
- **界面体验**：浅色 / 暗色主题、响应式后台布局、字段校验、操作反馈和分页筛选。

### 界面截图

| 工厂与车间 | 成品库存 |
|:---:|:---:|
| ![工厂与车间](docs/frontend/screenshots/37-organization-factories-workshops.png) | ![成品库存](docs/frontend/screenshots/03-stock-product.png) |
| **员工管理** | **审计日志** |
| ![员工管理](docs/frontend/screenshots/09-workers.png) | ![审计日志](docs/frontend/screenshots/10-audit-logs.png) |

## 系统架构

```text
浏览器
  │  Vue 3 · TypeScript · Element Plus（BuildAdmin v2.3.9 后台）
  ▼
业务 API
  │  ThinkPHP 8 · 控制器按角色选择数据库连接
  ▼
MySQL 8.0 · InnoDB · utf8mb4
  ├─ drone_inventory：13 张业务表 + audit_log
  ├─ CHECK / UNIQUE / 外键：把完整性约束放在数据库层
  └─ 39 个 AFTER 触发器：业务写入与审计留痕同事务提交
```

- **管理后台基座**：BuildAdmin v2.3.9 / ThinkPHP 8 / PHP 8.4
- **业务数据库**：`drone_inventory`；BuildAdmin 管理库独立为 `buildadmin_drone`
- **权限模型**：按账号所属分组解析角色，界面入口、后端能力校验和 MySQL 表级/列级授权共同生效

## 数据库设计

数据库共有 **14 张表**：13 张业务表 + 1 张独立审计表 `audit_log`，包含 **15 个外键、12 个 CHECK、4 个 UNIQUE、39 个触发器**。

| 设计主题 | 实现方式 |
|---|---|
| 基础主数据 | 工厂、车间、仓库、员工、产品类别、整机、零件类别、零件分别建表，主键稳定标识业务对象 |
| 一对多联系 | 工厂→车间/仓库、车间→工人、类别→整机/零件，在“多”端设置外键 |
| 多对多联系 | 总装范围、零件制造范围、BOM 组成与两类库存余额分别转换为带联合主码的联系表 |
| 库存余额 | `product_stock`、`part_stock` 以“仓库 + 物料”为联合主码，数量默认 0 且由 CHECK 保证非负 |
| 业务约束 | 年龄 18～65、性别与状态取值、离职日期关系、价格非负、BOM 用量大于 0 等均由数据库约束兜底 |
| 变更审计 | `INSERT`、`DELETE` 与字段实际发生变化的 `UPDATE` 自动写入审计日志；初始化、演示样例和真实业务来源可区分 |

更完整的设计、字段和约束说明见 [数据库设计说明](docs/数据库设计说明.md)。

## 技术栈

| 层次 | 技术 |
|---|---|
| 前端 | Vue 3、TypeScript、Vite、Element Plus、Pinia、Axios |
| 后端 | PHP 8.4、ThinkPHP 8、BuildAdmin v2.3.9 |
| 数据库 | MySQL 8.0、InnoDB、utf8mb4、触发器、CHECK、外键、列级权限 |
| 工程与验证 | pnpm、vue-tsc、Playwright、Python 数据/触发器生成脚本、SQL 自动审计 |

## 快速开始

请直接查看 **[快速开始指南](快速开始.md)**：从环境检查、数据库初始化到启动与访问，按教程逐步运行项目。

## 项目结构

```text
aerostock-inventory/
├─ buildadmin/                 # 后台基座、业务前后端与生产构建产物
│  ├─ app/admin/controller/drone/   # 库存、员工、组织、产品、审计等业务接口
│  └─ web/                    # Vue 3 前端源码
├─ sql/                       # 建表、演示数据、账号授权、审计触发器
├─ tests/                     # SQL 自动审计脚本（31 项检查）
├─ tools/                     # 种子数据与触发器生成工具
├─ docs/                      # 数据库、权限、前端、实现与运行文档
├─ 快速开始.md                 # 只讲如何运行本项目
├─ 使用说明.md                 # 各角色如何使用系统
├─ 启动网站.cmd                # 启动本机 8000 正式地址
├─ 启动开发地址.cmd             # 可选：启动 1818 开发地址
└─ 启动局域网网站.cmd           # 可选：可信局域网内访问
```

## 文档导航

| 文档 | 内容 |
|---|---|
| [快速开始](快速开始.md) | 环境准备、数据库初始化、启动、访问、停止与常见启动问题 |
| [使用说明](使用说明.md) | 各角色功能操作、库存调整、员工管理、审计与界面使用 |
| [技术总览](docs/README.md) | 技术架构、数据基线、脚本顺序与范围边界 |
| [数据库设计说明](docs/数据库设计说明.md) | 表结构、约束、E-R、审计与规范化设计 |
| [数据库用户与权限](docs/数据库用户与权限.md) | 角色矩阵、授权 SQL、列级权限与验证 |
| [前端设计说明](docs/frontend/设计说明.md) | 视觉规范、页面设计与交互说明 |
| [实现与运行说明](docs/frontend/实现与运行说明.md) | 源码结构、接口、构建发布与开发命令 |
| [账号密码](docs/账号密码.md) | 本地演示账号与初始口令（仅用于课程演示） |
| [文档索引](<docs/翼仓 AeroStock v1.3 · 文档索引.md>) | 项目全部文档导航 |

## 版本与许可

- 当前版本：**v1.3**（2026-12-20）
- 许可证：[MIT License](LICENSE)
- 本项目为课程设计作品，仅用于学习与本地演示；公开部署前请更换所有演示凭据并启用 HTTPS。

---

<div align="center">

**翼仓 AeroStock v1.3** · 让每一颗零件，都有迹可循。

</div>
