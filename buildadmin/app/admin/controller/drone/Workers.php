<?php
declare(strict_types=1);

namespace app\admin\controller\drone;

use DateTimeImmutable;
use Throwable;

/**
 * 员工管理：查询、新增、修改、办理离职（软状态，不物理删除档案）。
 * 只有业务管理员和超级管理员可写。
 */
class Workers extends Base
{
    public function index(): void
    {
        $db = $this->inventory();
        $list = $db->query(
            "SELECT k.worker_id, k.worker_name, k.age, k.gender, k.job_type,
                    k.employment_status, k.hire_date, k.leave_date,
                    k.workshop_id, w.director_name, w.factory_id, f.factory_name
             FROM worker k
             JOIN workshop w ON w.workshop_id=k.workshop_id
             JOIN factory f ON f.factory_id=w.factory_id
             ORDER BY FIELD(k.employment_status,'在职','离职'),
                      FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01'),k.worker_id"
        );
        $workshops = $db->query(
            "SELECT w.workshop_id, w.factory_id, f.factory_name
             FROM workshop w JOIN factory f ON f.factory_id=w.factory_id
             ORDER BY FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01'),w.workshop_id"
        );
        $summary = $db->query(
            "SELECT f.factory_id, f.factory_name,
                    SUM(CASE WHEN k.employment_status='在职' THEN 1 ELSE 0 END) AS active_count,
                    SUM(CASE WHEN k.employment_status='离职' THEN 1 ELSE 0 END) AS resigned_count,
                    COUNT(k.worker_id) AS total_count
             FROM factory f
             LEFT JOIN workshop w ON w.factory_id=f.factory_id
             LEFT JOIN worker k ON k.workshop_id=w.workshop_id
             GROUP BY f.factory_id,f.factory_name
             ORDER BY FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01')"
        );
        foreach ($list as &$row) {
            $row['age'] = (int)$row['age'];
        }
        unset($row);

        $this->success('', [
            'profile' => $this->roleProfile(),
            'list' => $list,
            'workshops' => $workshops,
            'factorySummary' => $summary,
            'jobTypes' => ['装配工', '质检员', '电机装配工', '电子装配工', '测试员', '设备调试员', '焊工'],
        ]);
    }

    public function save(): void
    {
        $this->requireWriter();
        $isNew    = (bool)$this->request->post('is_new/b', false);
        if (!$isNew && !$this->canEditWorkers()) {
            $this->error('仅超级管理员可以编辑员工信息；管理员可新增员工或办理离职。', ['role' => $this->roleKey()], 403);
        }
        $workerId = trim((string)$this->request->post('worker_id', ''));
        $workshop = trim((string)$this->request->post('workshop_id', ''));
        $name     = trim((string)$this->request->post('worker_name', ''));
        $age      = $this->request->post('age/d', 0);
        $gender   = trim((string)$this->request->post('gender', ''));
        $jobType  = trim((string)$this->request->post('job_type', ''));
        $hireDate = trim((string)$this->request->post('hire_date', ''));

        if (!preg_match('/^\d{6}$/', $workerId)) {
            $this->error('职工号必须是6位数字，例如261022。');
        }
        if ($name === '' || mb_strlen($name) > 30) {
            $this->error('请填写姓名，长度不能超过30个字符。');
        }
        if ($age < 18 || $age > 65) {
            $this->error('年龄必须在18～65岁之间。');
        }
        if (!in_array($gender, ['男', '女'], true)) {
            $this->error('请选择正确的性别。');
        }
        if ($jobType === '' || mb_strlen($jobType) > 30) {
            $this->error('请填写工种，长度不能超过30个字符。');
        }
        if (!$this->isValidDate($hireDate)) {
            $this->error('请选择正确的入职日期。');
        }
        if ($hireDate > date('Y-m-d')) {
            $this->error('入职日期不能晚于今天。');
        }

        $db = $this->inventory();
        if (!$db->name('workshop')->where('workshop_id', $workshop)->find()) {
            $this->error('所选车间不存在。');
        }
        $existing = $db->name('worker')->where('worker_id', $workerId)->find();
        if ($isNew && $existing) {
            $this->error("职工号{$workerId}已存在，不能重复新增。");
        }
        if (!$isNew && !$existing) {
            $this->error("要修改的员工{$workerId}不存在，请刷新列表。");
        }
        if (!$isNew && $existing['employment_status'] === '离职' && $hireDate > $existing['leave_date']) {
            $this->error('入职日期不能晚于该员工的离职日期。');
        }

        $data = [
            'workshop_id' => $workshop,
            'worker_name' => $name,
            'age' => $age,
            'gender' => $gender,
            'job_type' => $jobType,
            'hire_date' => $hireDate,
        ];
        try {
            if ($isNew) {
                $data['worker_id'] = $workerId;
                $data['employment_status'] = '在职';
                $data['leave_date'] = null;
                $db->name('worker')->insert($data);
            } else {
                // 在职状态与离职日期只通过“办理离职”流转，不能在编辑资料时篡改。
                $db->name('worker')->where('worker_id', $workerId)->update($data);
            }
        } catch (Throwable $e) {
            $this->error('保存失败：' . $e->getMessage());
        }
        $this->success($isNew ? '员工新增成功，已写入审计日志。' : '员工信息修改成功，已写入审计日志。', ['workerId' => $workerId]);
    }

    public function resign(): void
    {
        $this->requireWriter();
        $workerId  = trim((string)$this->request->post('worker_id', ''));
        $leaveDate = trim((string)$this->request->post('leave_date', ''));
        if (!preg_match('/^\d{6}$/', $workerId)) {
            $this->error('职工号无效。');
        }
        if (!$this->isValidDate($leaveDate)) {
            $this->error('请选择正确的离职日期。');
        }
        if ($leaveDate > date('Y-m-d')) {
            $this->error('离职日期不能晚于今天。');
        }
        $db = $this->inventory();
        $existing = $db->name('worker')->where('worker_id', $workerId)->find();
        if (!$existing) {
            $this->error('该员工不存在，请刷新列表。');
        }
        if ($existing['employment_status'] !== '在职') {
            $this->error('该员工已是离职状态，不能重复办理离职。');
        }
        if ($leaveDate < $existing['hire_date']) {
            $this->error('离职日期不能早于入职日期（' . $existing['hire_date'] . '）。');
        }
        try {
            $db->name('worker')->where('worker_id', $workerId)->update([
                'employment_status' => '离职',
                'leave_date' => $leaveDate,
            ]);
        } catch (Throwable $e) {
            $this->error('办理离职失败：' . $e->getMessage());
        }
        $this->success('已为' . $existing['worker_name'] . '办理离职，员工档案已保留，可在“离职员工”中查看。', [
            'workerId' => $workerId,
            'employmentStatus' => '离职',
            'leaveDate' => $leaveDate,
        ]);
    }

    private function isValidDate(string $value): bool
    {
        $date = DateTimeImmutable::createFromFormat('!Y-m-d', $value);
        return $date !== false && $date->format('Y-m-d') === $value;
    }
}
