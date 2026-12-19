<?php
declare(strict_types=1);

namespace app\admin\controller\drone;

use RuntimeException;
use Throwable;

/**
 * 成品库存 / 零件库存：查询、单条手工调整、勾选批量调整。
 */
class Stock extends Base
{
    private function kind(): string
    {
        // 查询接口用GET的type，调整接口用JSON POST体的type，param()统一读取。
        $type = (string)$this->request->param('type', 'product');
        if (!in_array($type, ['product', 'part'], true)) {
            $this->error('库存类型参数无效。');
        }
        return $type;
    }

    private function meta(?string $type = null): array
    {
        $type = $type ?: $this->kind();
        if ($type === 'product') {
            return [
                'type' => 'product',
                'label' => '成品库存',
                'table' => 'product_stock',
                'idField' => 'product_id',
                'idName' => '产品号码',
                'itemLabel' => '整机',
                'unit' => '件',
            ];
        }
        return [
            'type' => 'part',
            'label' => '零件库存',
            'table' => 'part_stock',
            'idField' => 'part_id',
            'idName' => '零件号码',
            'itemLabel' => '零件',
            'unit' => '件',
        ];
    }

    public function index(): void
    {
        $db   = $this->inventory();
        $type = $this->kind();

        if ($type === 'product') {
            $list = $db->query(
                "SELECT ps.warehouse_id, wh.warehouse_name, wh.factory_id, f.factory_name,
                        ps.product_id, p.product_name, p.category_id, pc.category_name,
                        p.price, ps.quantity
                 FROM product_stock ps
                 JOIN warehouse wh ON wh.warehouse_id=ps.warehouse_id
                 JOIN factory f ON f.factory_id=wh.factory_id
                 JOIN product p ON p.product_id=ps.product_id
                 JOIN product_category pc ON pc.category_id=p.category_id
                 ORDER BY FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01'),ps.product_id"
            );
        } else {
            $list = $db->query(
                "SELECT ps.warehouse_id, wh.warehouse_name, wh.factory_id, f.factory_name,
                        ps.part_id, pt.part_name, pt.category_id, pc.category_name,
                        pt.weight, pt.price, ps.quantity
                 FROM part_stock ps
                 JOIN warehouse wh ON wh.warehouse_id=ps.warehouse_id
                 JOIN factory f ON f.factory_id=wh.factory_id
                 JOIN part pt ON pt.part_id=ps.part_id
                 JOIN part_category pc ON pc.category_id=pt.category_id
                 ORDER BY FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01'),ps.part_id"
            );
        }

        foreach ($list as &$row) {
            $row['quantity'] = (int)$row['quantity'];
            $row['quantity_level'] = $row['quantity'] <= 5 ? 'low' : ($row['quantity'] <= 20 ? 'mid' : 'ok');
        }
        unset($row);

        $warehouseSummary = $db->query(
            $type === 'product'
                ? "SELECT wh.warehouse_id,wh.warehouse_name,f.factory_id,f.factory_name,COUNT(*) AS sku_count,SUM(ps.quantity) AS quantity
                   FROM product_stock ps JOIN warehouse wh ON wh.warehouse_id=ps.warehouse_id JOIN factory f ON f.factory_id=wh.factory_id
                   GROUP BY wh.warehouse_id,wh.warehouse_name,f.factory_id,f.factory_name ORDER BY FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01')"
                : "SELECT wh.warehouse_id,wh.warehouse_name,f.factory_id,f.factory_name,COUNT(*) AS sku_count,SUM(ps.quantity) AS quantity
                   FROM part_stock ps JOIN warehouse wh ON wh.warehouse_id=ps.warehouse_id JOIN factory f ON f.factory_id=wh.factory_id
                   GROUP BY wh.warehouse_id,wh.warehouse_name,f.factory_id,f.factory_name ORDER BY FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01')"
        );

        $this->success('', [
            'profile' => $this->roleProfile(),
            'meta' => $this->meta($type),
            'list' => $list,
            'warehouseSummary' => $warehouseSummary,
            'totalQuantity' => array_sum(array_map(static fn ($r) => (int)$r['quantity'], $list)),
            'rowCount' => count($list),
        ]);
    }

    public function adjust(): void
    {
        $this->requireWriter();
        $type   = $this->kind();
        $meta   = $this->meta($type);
        $wh     = trim((string)$this->request->post('warehouse_id', ''));
        $itemId = $this->request->post('item_id/d', 0);
        $mode   = (string)$this->request->post('mode', '');
        $amount = $this->request->post('amount/d', -1);

        if ($wh === '' || $itemId <= 0) {
            $this->error('库存记录参数不完整。');
        }
        if (!in_array($mode, ['add', 'sub', 'set'], true)) {
            $this->error('调整方式无效。');
        }
        if ($mode === 'set' && $amount < 0) {
            $this->error('设置库存不能小于0。');
        }
        if ($mode !== 'set' && $amount < 1) {
            $this->error('增加或减少的数量必须大于0。');
        }

        $this->applyOne($wh, $itemId, $mode, $amount, $meta);
        $this->success('库存调整成功，变更已记入审计日志。', [
            'warehouseId' => $wh,
            'itemId' => $itemId,
        ]);
    }

    public function batchAdjust(): void
    {
        $this->requireWriter();
        $type   = $this->kind();
        $meta   = $this->meta($type);
        $items  = $this->request->post('items/a', []);
        $mode   = (string)$this->request->post('mode', '');
        $amount = $this->request->post('amount/d', -1);

        if (!$items) {
            $this->error('请至少勾选一条库存记录。');
        }
        if (count($items) > 200) {
            $this->error('一次批量调整不能超过200条记录。');
        }
        if (!in_array($mode, ['add', 'sub', 'set'], true)) {
            $this->error('调整方式无效。');
        }
        if ($mode === 'set' && $amount < 0) {
            $this->error('设置库存不能小于0。');
        }
        if ($mode !== 'set' && $amount < 1) {
            $this->error('增加或减少的数量必须大于0。');
        }

        $normalized = [];
        foreach ($items as $item) {
            $warehouse = trim((string)($item['warehouse_id'] ?? ''));
            $itemId    = (int)($item['item_id'] ?? 0);
            if ($warehouse === '' || $itemId <= 0) {
                $this->error('批量列表中存在无效记录。');
            }
            $normalized[$warehouse . '|' . $itemId] = ['warehouse_id' => $warehouse, 'item_id' => $itemId];
        }

        $db = $this->inventory();
        $db->startTrans();
        $updated = 0;
        $totalDelta = 0;
        try {
            foreach ($normalized as $item) {
                $totalDelta += $this->updateQuantity($db, $meta, $item['warehouse_id'], $item['item_id'], $mode, $amount);
                $updated++;
            }
            $db->commit();
        } catch (Throwable $e) {
            $db->rollback();
            $this->error($e->getMessage());
        }

        $this->success("已批量调整{$updated}条记录，变更已记入审计日志。", [
            'updated' => $updated,
            'totalDelta' => $totalDelta,
        ]);
    }

    private function applyOne(string $warehouse, int $itemId, string $mode, int $amount, array $meta): void
    {
        $db = $this->inventory();
        $db->startTrans();
        try {
            $this->updateQuantity($db, $meta, $warehouse, $itemId, $mode, $amount);
            $db->commit();
        } catch (Throwable $e) {
            $db->rollback();
            $this->error($e->getMessage());
        }
    }

    /**
     * 锁定单条余额并写入目标值。UPDATE会触发audit_log的UPDATE触发器。
     * @return int 本次净变动量
     */
    private function updateQuantity($db, array $meta, string $warehouse, int $itemId, string $mode, int $amount): int
    {
        $idField = $meta['idField'];
        $row = $db->name($meta['table'])
            ->where(['warehouse_id' => $warehouse, $idField => $itemId])
            ->lock(true)
            ->find();
        if (!$row) {
            throw new RuntimeException("库存记录不存在：{$warehouse} / {$itemId}");
        }
        $old = (int)$row['quantity'];
        $new = match ($mode) {
            'add' => $old + $amount,
            'sub' => $old - $amount,
            default => $amount,
        };
        if ($new < 0) {
            throw new RuntimeException("库存不足：当前仅有{$old}{$meta['unit']}，不能减少{$amount}{$meta['unit']}。");
        }
        if ($new === $old) {
            throw new RuntimeException('调整前后库存数量相同，本次没有写入。');
        }
        $db->name($meta['table'])
            ->where(['warehouse_id' => $warehouse, $idField => $itemId])
            ->update(['quantity' => $new]);
        return $new - $old;
    }
}
