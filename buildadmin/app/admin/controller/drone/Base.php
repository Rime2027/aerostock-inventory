<?php
declare(strict_types=1);

namespace app\admin\controller\drone;

use app\common\controller\Backend;
use think\facade\Db;

/**
 * 无人机库存业务控制器基类。
 *
 * 登录仍由 BuildAdmin 的后台鉴权负责。业务角色按账号的有效分组解析，
 * 不按用户名硬编码：拥有全部规则(*)的超级管理员组 → super，业务管理员组(5)
 * → manager，其余账号 → viewer。多个分组取最高角色。
 * 每种角色固定映射一个 MySQL 业务账号连接，因此任何加入业务管理员组的新账号
 * 都与 admin 拥有相同的界面、API 与数据库权限。
 */
abstract class Base extends Backend
{
    // 自定义业务页的按钮权限由 MySQL 账号授权与前端角色提示共同约束。
    protected array $noNeedPermission = ['*'];

    /** 由 install.sql 创建的业务管理员分组 ID；普通用户组与自定义默认组按只读处理。 */
    protected const BUSINESS_MANAGER_GROUP_ID = 5;

    /** 首次解析后同请求内复用，避免每个权限辅助方法重复查询分组。 */
    private ?string $resolvedRoleKey = null;

    protected array $roleConnections = [
        'super' => 'inventory_super',
        'manager' => 'inventory_manager',
        'viewer' => 'inventory_viewer',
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
        if ($this->resolvedRoleKey !== null) {
            return $this->resolvedRoleKey;
        }

        try {
            // 以 BuildAdmin 的有效规则为准：任何拥有通配规则的分组都等价于超级管理员。
            if ($this->auth->isSuperAdmin()) {
                return $this->resolvedRoleKey = 'super';
            }
            // getGroups() 只返回状态启用的直接分组；默认拒绝，未分组或未知分组均为只读。
            foreach ($this->auth->getGroups() as $group) {
                if ((int)($group['group_id'] ?? 0) === self::BUSINESS_MANAGER_GROUP_ID) {
                    return $this->resolvedRoleKey = 'manager';
                }
            }
        } catch (\Throwable $e) {
            // 权限解析异常时失败关闭为只读，不能降级成可写。
        }

        return $this->resolvedRoleKey = 'viewer';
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

    /** 工厂与车间是组织主数据，只允许超级管理员维护；管理员和普通用户只读。 */
    protected function canEditOrganization(): bool
    {
        return $this->roleKey() === 'super';
    }

    protected function requireWriter(): void
    {
        if (!$this->canWrite()) {
            $this->error('当前账号为普通用户，只能查看，不能修改数据。', ['role' => 'viewer'], 403);
        }
    }

    protected function inventory()
    {
        $connection = $this->roleConnections[$this->roleKey()] ?? 'inventory_viewer';
        $db = Db::connect($connection);
        // 数据库触发器通过该会话变量记录实际后台登录账号；种子/直连SQL未设置时保持NULL。
        $db->execute('SET @audit_account = ?', [$this->loginName()]);
        return $db;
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
            'canEditOrganization' => $this->canEditOrganization(),
            'permissions' => $this->roleKey() === 'viewer'
                ? ['查看库存、产品与员工档案（只读）']
                : ($this->roleKey() === 'manager'
                    ? ['查看库存、产品与员工档案', '维护产品库存与零件库存', '新增员工与办理离职', '不可编辑员工档案', '查看审计日志与快照']
                    : ['全部对象权限', '查看/维护全部业务数据', '编辑员工档案', '维护工厂与车间信息', '查看审计日志', '账号与权限管理']),
        ];
    }

    protected function logMessage(string $message): void
    {
        // 前端可通过响应的 msg 展示明确结果；这里保留统一出口。
    }
}
