<?php
declare(strict_types=1);

namespace app\admin\controller\drone;

/**
 * 审计日志：按来源范围分页查询，按操作/业务表/账号/关键字筛选，返回旧新 JSON。
 * 超级管理员与管理员可读；普通用户不可访问。
 */
class Logs extends Base
{
    public function index(): void
    {
        if (!$this->canViewAuditLogs()) {
            $this->error('当前账号无权查看审计日志。', ['role' => $this->roleKey()], 403);
        }
        $db = $this->inventory();
        $page  = max(1, (int)$this->request->get('page/d', 1));
        $limit = (int)$this->request->get('limit/d', 10);
        $limit = max(1, min(100, $limit));
        $scope = trim((string)$this->request->get('scope/s', 'business'));
        if (!in_array($scope, ['business', 'seed', 'all'], true)) {
            $scope = 'business';
        }
        $table = trim((string)$this->request->get('table_name/s', ''));
        $operation = trim((string)$this->request->get('operation_type/s', ''));
        $operator = trim((string)$this->request->get('operator_name/s', ''));
        $keyword = trim((string)$this->request->get('keyword/s', ''));

        // 来源范围：业务操作=app+sample；初始化=seed；全部=三者。
        // audit_source 由触发器写入，UPDATE无实际字段变化不记日志。
        $scopeWhere = [];
        if ($scope === 'business') {
            $scopeWhere[] = ['audit_source', 'in', ['app', 'sample']];
        } elseif ($scope === 'seed') {
            $scopeWhere[] = ['audit_source', '=', 'seed'];
        }

        $where = $scopeWhere;
        if ($table !== '') {
            $where['table_name'] = $table;
        }
        if ($operation !== '') {
            $where['operation_type'] = $operation;
        }
        if ($operator !== '') {
            // 新日志按实际上后台账号匹配，历史日志没有 operator_account 时回退到原角色账号。
            $where[] = static function ($query) use ($operator): void {
                $query->whereRaw("COALESCE(NULLIF(operator_account, ''), operator_name) = ?", [$operator]);
            };
        }
        if ($keyword !== '') {
            $where[] = ['record_key|table_name|operator_name|operator_account', 'LIKE', '%' . $keyword . '%'];
        }

        $total = $db->name('audit_log')->where($where)->count();
        $rows = $db->name('audit_log')
            ->where($where)
            ->order('log_id', 'desc')
            ->page($page, $limit)
            ->select()
            ->toArray();

        foreach ($rows as &$row) {
            $row['log_id'] = (int)$row['log_id'];
            $row['old_data'] = is_string($row['old_data']) ? json_decode($row['old_data'], true) : $row['old_data'];
            $row['new_data'] = is_string($row['new_data']) ? json_decode($row['new_data'], true) : $row['new_data'];
        }
        unset($row);

        $tables = $db->name('audit_log')->where($scopeWhere)->distinct(true)->column('table_name');
        sort($tables);
        $operatorRows = $db->name('audit_log')->where($scopeWhere)->field('operator_name,operator_account')->select()->toArray();
        $operatorSet = [];
        foreach ($operatorRows as $operatorRow) {
            $actor = trim((string)($operatorRow['operator_account'] ?? ''));
            $actor = $actor !== '' ? $actor : (string)$operatorRow['operator_name'];
            $operatorSet[$actor] = true;
        }
        $operators = array_keys($operatorSet);
        sort($operators);
        $operationStats = $db->name('audit_log')->where($scopeWhere)->field('operation_type,COUNT(*) AS count')->group('operation_type')->select()->toArray();
        $sourceRows = $db->name('audit_log')->field('audit_source,COUNT(*) AS count')->group('audit_source')->select()->toArray();
        $bySource = ['app' => 0, 'sample' => 0, 'seed' => 0];
        foreach ($sourceRows as $sourceRow) {
            $bySource[$sourceRow['audit_source']] = (int)$sourceRow['count'];
        }
        $sourceStats = [
            'business' => $bySource['app'] + $bySource['sample'],
            'seed' => $bySource['seed'],
            'all' => array_sum($bySource),
        ];
        $scopeTotal = $sourceStats[$scope];

        $this->success('', [
            'profile' => $this->roleProfile(),
            'list' => $rows,
            'total' => (int)$total,
            'page' => $page,
            'limit' => $limit,
            'scope' => $scope,
            'scopeTotal' => (int)$scopeTotal,
            'sourceStats' => $sourceStats,
            'tables' => $tables,
            'operators' => $operators,
            'operationStats' => $operationStats,
        ]);
    }
}
