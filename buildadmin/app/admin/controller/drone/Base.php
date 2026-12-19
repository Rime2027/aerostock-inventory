<?php
declare(strict_types=1);

namespace app\admin\controller\drone;

use app\common\controller\Backend;
use think\facade\Db;

/**
 * 无人机库存业务控制器基类。
 *
 * 登录仍由 BuildAdmin 的后台鉴权负责；业务数据库按当前后台账号名选择
 * 对应的 MySQL 账号连接，因此 MySQL 自身的表级授权和 audit_log 触发器
 * 记录的 operator_name 仍对应真实业务身份。
 */
abstract class Base extends Backend
{
    // 自定义业务页的按钮权限由 MySQL 账号授权与前端角色提示共同约束。
    protected array $noNeedPermission = ['*'];

    protected array $inventoryConnections = [
        'superadmin' => 'inventory_super',
        'admin' => 'inventory_manager',
        'liuyaowei' => 'inventory_viewer',
    ];

    /** BuildAdmin 登录名（ASCII，登录校验只允许这种格式）。 */
    protected function loginName(): string
    {
        return (string)($this->auth->getInfo()['username'] ?? '');
    }

    /** 页面与消息中展示的中文身份名，对应真实MySQL业务账号。 */
    protected function accountName(): string
    {
        $info = $this->auth->getInfo();
        return (string)($info['nickname'] ?? $info['username'] ?? '');
    }

    protected function roleKey(): string
    {
        return match ($this->loginName()) {
            'superadmin' => 'super',
            'admin' => 'manager',
            default => 'viewer',
        };
    }

    protected function canWrite(): bool
    {
        return in_array($this->roleKey(), ['super', 'manager'], true);
    }

    /** 只有超级管理员可以编辑既有员工档案；管理员可新增与办理离职。 */
    protected function canEditWorkers(): bool
    {
        return $this->roleKey() === 'super';
    }

    /** 超级管理员与管理员可以查看审计日志；普通用户不可见（菜单、API、工作台预览一致）。 */
    protected function canViewAuditLogs(): bool
    {
        return in_array($this->roleKey(), ['super', 'manager'], true);
    }

    protected function requireWriter(): void
    {
        if (!$this->canWrite()) {
            $this->error('当前账号为普通用户，只能查看，不能修改数据。', ['role' => 'viewer'], 403);
        }
    }

    protected function inventory()
    {
        $connection = $this->inventoryConnections[$this->loginName()] ?? 'inventory_viewer';
        return Db::connect($connection);
    }

    protected function roleProfile(): array
    {
        $labels = [
            'super' => '超级管理员',
            'manager' => '业务管理员',
            'viewer' => '普通用户',
        ];
        return [
            'username' => $this->accountName(),
            'role' => $this->roleKey(),
            'roleLabel' => $labels[$this->roleKey()],
            'canWrite' => $this->canWrite(),
            'canAddWorkers' => $this->canWrite(),
            'canEditWorkers' => $this->canEditWorkers(),
            'canResignWorkers' => $this->canWrite(),
            'canViewAuditLogs' => $this->canViewAuditLogs(),
            'permissions' => $this->roleKey() === 'viewer'
                ? ['查看库存、产品与员工档案（只读）']
                : ($this->roleKey() === 'manager'
                    ? ['查看库存、产品与员工档案', '维护产品库存与零件库存', '新增员工与办理离职', '不可编辑员工档案', '查看审计日志与快照']
                    : ['全部对象权限', '查看/维护全部业务数据', '编辑员工档案', '查看审计日志', '账号与权限管理']),
        ];
    }

    protected function logMessage(string $message): void
    {
        // 前端可通过响应的 msg 展示明确结果；这里保留统一出口。
    }
}
