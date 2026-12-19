<?php
declare(strict_types=1);

namespace app\admin\controller\drone;

use Throwable;

/**
 * 工厂与车间：三地制造组织主数据。
 * 所有后台角色可读；只有超级管理员可修改，且每次保存均由审计触发器留痕。
 */
class Organization extends Base
{
    public function index(): void
    {
        $db = $this->inventory();

        $factories = $db->query(
            "SELECT f.factory_id, f.factory_name, f.manager_name,
                    (SELECT COUNT(*) FROM workshop w WHERE w.factory_id=f.factory_id) AS workshop_count,
                    (SELECT COUNT(*) FROM worker k JOIN workshop w ON w.workshop_id=k.workshop_id WHERE w.factory_id=f.factory_id) AS worker_count,
                    (SELECT COUNT(*) FROM worker k JOIN workshop w ON w.workshop_id=k.workshop_id WHERE w.factory_id=f.factory_id AND k.employment_status='在职') AS active_count,
                    (SELECT COUNT(*) FROM workshop_product wp JOIN workshop w ON w.workshop_id=wp.workshop_id WHERE w.factory_id=f.factory_id) AS product_count,
                    (SELECT COUNT(*) FROM workshop_part wpt JOIN workshop w ON w.workshop_id=wpt.workshop_id WHERE w.factory_id=f.factory_id) AS part_count,
                    (SELECT COUNT(*) FROM warehouse wh WHERE wh.factory_id=f.factory_id) AS warehouse_count
             FROM factory f
             ORDER BY FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01')"
        );
        $workshops = $db->query(
            "SELECT w.workshop_id, w.factory_id, w.director_name, w.address, w.phone, f.factory_name,
                    (SELECT COUNT(*) FROM worker k WHERE k.workshop_id=w.workshop_id) AS worker_count,
                    (SELECT COUNT(*) FROM worker k WHERE k.workshop_id=w.workshop_id AND k.employment_status='在职') AS active_count,
                    (SELECT COUNT(*) FROM workshop_product wp WHERE wp.workshop_id=w.workshop_id) AS product_count,
                    (SELECT COUNT(*) FROM workshop_part wpt WHERE wpt.workshop_id=w.workshop_id) AS part_count
             FROM workshop w JOIN factory f ON f.factory_id=w.factory_id
             ORDER BY FIELD(w.factory_id,'SZ-F01','EZ-F01','XA-F01'),w.workshop_id"
        );

        foreach ($factories as &$factory) {
            foreach (['workshop_count', 'worker_count', 'active_count', 'product_count', 'part_count', 'warehouse_count'] as $key) {
                $factory[$key] = (int)$factory[$key];
            }
        }
        unset($factory);
        foreach ($workshops as &$workshop) {
            foreach (['worker_count', 'active_count', 'product_count', 'part_count'] as $key) {
                $workshop[$key] = (int)$workshop[$key];
            }
            $workshop['is_assembly'] = in_array(substr((string)$workshop['workshop_id'], -3), ['101', '201', '301'], true);
            $workshop['type_label'] = $workshop['is_assembly'] ? '整机总装' : '综合零部件';
        }
        unset($workshop);

        $this->success('', [
            'profile' => $this->roleProfile(),
            'factories' => $factories,
            'workshops' => $workshops,
        ]);
    }

    public function saveFactory(): void
    {
        $this->requireOrganizationEditor();
        $factoryId = trim((string)$this->request->post('factory_id', ''));
        $factoryName = trim((string)$this->request->post('factory_name', ''));
        $managerName = trim((string)$this->request->post('manager_name', ''));
        if ($factoryId === '') {
            $this->error('工厂编号不能为空。');
        }
        if ($factoryName === '' || mb_strlen($factoryName) > 50) {
            $this->error('请填写工厂名称，长度不能超过50个字符。');
        }
        if ($managerName === '' || mb_strlen($managerName) > 30) {
            $this->error('请填写厂长姓名，长度不能超过30个字符。');
        }

        $db = $this->inventory();
        $existing = $db->name('factory')->where('factory_id', $factoryId)->find();
        if (!$existing) {
            $this->error('工厂不存在，请刷新页面后重试。');
        }
        if ((string)$existing['factory_name'] === $factoryName && (string)$existing['manager_name'] === $managerName) {
            $this->error('没有修改任何信息。');
        }
        try {
            $db->name('factory')->where('factory_id', $factoryId)->update([
                'factory_name' => $factoryName,
                'manager_name' => $managerName,
            ]);
        } catch (Throwable $e) {
            $this->error('保存失败：工厂名称可能重复，请检查后重试。');
        }
        $this->success('工厂信息已更新，变更已写入审计日志。', ['factoryId' => $factoryId]);
    }

    public function saveWorkshop(): void
    {
        $this->requireOrganizationEditor();
        $workshopId = trim((string)$this->request->post('workshop_id', ''));
        $directorName = trim((string)$this->request->post('director_name', ''));
        $address = trim((string)$this->request->post('address', ''));
        $phone = trim((string)$this->request->post('phone', ''));
        if ($workshopId === '') {
            $this->error('车间编号不能为空。');
        }
        if ($directorName === '' || mb_strlen($directorName) > 30) {
            $this->error('请填写车间主任姓名，长度不能超过30个字符。');
        }
        if ($address === '' || mb_strlen($address) > 100) {
            $this->error('请填写车间地址，长度不能超过100个字符。');
        }
        if (!preg_match('/^[0-9+\\- ]{6,20}$/', $phone)) {
            $this->error('联系电话应为6～20位数字，可使用短横线或加号。');
        }

        $db = $this->inventory();
        $existing = $db->name('workshop')->where('workshop_id', $workshopId)->find();
        if (!$existing) {
            $this->error('车间不存在，请刷新页面后重试。');
        }
        $data = [
            'director_name' => $directorName,
            'address' => $address,
            'phone' => $phone,
        ];
        $unchanged = true;
        foreach ($data as $key => $value) {
            if ((string)$existing[$key] !== $value) {
                $unchanged = false;
                break;
            }
        }
        if ($unchanged) {
            $this->error('没有修改任何信息。');
        }
        try {
            $db->name('workshop')->where('workshop_id', $workshopId)->update($data);
        } catch (Throwable $e) {
            $this->error('保存失败：' . $e->getMessage());
        }
        $this->success('车间信息已更新，变更已写入审计日志。', ['workshopId' => $workshopId]);
    }

    private function requireOrganizationEditor(): void
    {
        if (!$this->canEditOrganization()) {
            $this->error('仅超级管理员可以修改工厂与车间信息。', ['role' => $this->roleKey()], 403);
        }
    }
}
