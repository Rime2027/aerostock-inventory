<?php
declare(strict_types=1);

namespace app\admin\controller\drone;

/**
 * 基础档案：整机档案、零件档案与生产/制造/库存覆盖。
 */
class Catalog extends Base
{
    public function products(): void
    {
        $db = $this->inventory();

        $products = $db->query(
            "SELECT p.product_id, p.product_name, p.category_id, pc.category_name, p.price,
                    COUNT(pp.part_id) AS bom_kinds, COALESCE(SUM(pp.quantity),0) AS bom_pieces,
                    CAST(COALESCE(SUM(pp.quantity * pt.price),0) AS DECIMAL(12,2)) AS bom_cost
             FROM product p
             JOIN product_category pc ON pc.category_id=p.category_id
             LEFT JOIN product_part pp ON pp.product_id=p.product_id
             LEFT JOIN part pt ON pt.part_id=pp.part_id
             GROUP BY p.product_id,p.product_name,p.category_id,pc.category_name,p.price
             ORDER BY p.product_id"
        );

        $boms = $db->query(
            "SELECT pp.product_id, pp.part_id, pt.part_name, pc.category_name, pp.quantity,
                    pt.price AS unit_cost, CAST(pp.quantity * pt.price AS DECIMAL(12,2)) AS line_cost
             FROM product_part pp
             JOIN part pt ON pt.part_id=pp.part_id
             JOIN part_category pc ON pc.category_id=pt.category_id
             ORDER BY pp.product_id,pp.part_id"
        );
        $bomByProduct = [];
        foreach ($boms as $bom) {
            $bomByProduct[(int)$bom['product_id']][] = $bom;
        }

        $production = $db->query(
            "SELECT wp.product_id, f.factory_id, f.factory_name, w.workshop_id
             FROM workshop_product wp
             JOIN workshop w ON w.workshop_id=wp.workshop_id
             JOIN factory f ON f.factory_id=w.factory_id
             ORDER BY wp.product_id,FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01')"
        );
        $placesByProduct = [];
        foreach ($production as $place) {
            $pid = (int)$place['product_id'];
            $placesByProduct[$pid][] = [
                'factoryId' => $place['factory_id'],
                'factoryName' => $place['factory_name'],
                'workshopId' => $place['workshop_id'],
                'short' => mb_substr((string)$place['factory_name'], 0, 2),
            ];
        }

        $rows = [];
        foreach ($products as $p) {
            $pid = (int)$p['product_id'];
            $price = (float)$p['price'];
            $cost = (float)$p['bom_cost'];
            $rows[] = [
                'productId' => $pid,
                'productName' => $p['product_name'],
                'categoryId' => (int)$p['category_id'],
                'categoryName' => $p['category_name'],
                'price' => $price,
                'bomKinds' => (int)$p['bom_kinds'],
                'bomPieces' => (int)$p['bom_pieces'],
                'bomCost' => $cost,
                'grossMargin' => $price > 0 ? round(($price - $cost) / $price * 100, 1) : 0,
                'shenzhenOnly' => count($placesByProduct[$pid] ?? []) === 1,
                'productionPlaces' => $placesByProduct[$pid] ?? [],
                'bom' => $bomByProduct[$pid] ?? [],
            ];
        }

        $this->success('', [
            'profile' => $this->roleProfile(),
            'list' => $rows,
        ]);
    }

    public function parts(): void
    {
        $db = $this->inventory();
        $parts = $db->query(
            "SELECT pt.part_id, pt.part_name, pt.category_id, pc.category_name, pt.weight, pt.price,
                    (SELECT COUNT(*) FROM product_part pp WHERE pp.part_id=pt.part_id) AS usage_count,
                    (SELECT COALESCE(SUM(pp.quantity),0) FROM product_part pp WHERE pp.part_id=pt.part_id) AS usage_pieces,
                    (SELECT COALESCE(SUM(pts.quantity),0) FROM part_stock pts WHERE pts.part_id=pt.part_id) AS stock_quantity,
                    (SELECT COUNT(DISTINCT w.factory_id) FROM workshop_part wpt JOIN workshop w ON w.workshop_id=wpt.workshop_id WHERE wpt.part_id=pt.part_id) AS maker_count
             FROM part pt
             JOIN part_category pc ON pc.category_id=pt.category_id
             ORDER BY pt.part_id"
        );

        $makers = $db->query(
            "SELECT wpt.part_id, f.factory_id, f.factory_name, wpt.workshop_id
             FROM workshop_part wpt
             JOIN workshop w ON w.workshop_id=wpt.workshop_id
             JOIN factory f ON f.factory_id=w.factory_id
             ORDER BY wpt.part_id,FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01')"
        );
        $makerByPart = [];
        foreach ($makers as $m) {
            $makerByPart[(int)$m['part_id']][] = [
                'factoryId' => $m['factory_id'],
                'factoryName' => $m['factory_name'],
                'workshopId' => $m['workshop_id'],
            ];
        }

        $stocks = $db->query(
            "SELECT ps.part_id, f.factory_id, f.factory_name, wh.warehouse_id, wh.warehouse_name, ps.quantity
             FROM part_stock ps
             JOIN warehouse wh ON wh.warehouse_id=ps.warehouse_id
             JOIN factory f ON f.factory_id=wh.factory_id
             ORDER BY ps.part_id,FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01')"
        );
        $stockByPart = [];
        foreach ($stocks as $s) {
            $stockByPart[(int)$s['part_id']][] = [
                'factoryId' => $s['factory_id'],
                'factoryName' => $s['factory_name'],
                'warehouseId' => $s['warehouse_id'],
                'warehouseName' => $s['warehouse_name'],
                'quantity' => (int)$s['quantity'],
            ];
        }

        $models = $db->query(
            "SELECT pp.part_id, p.product_id, p.product_name, pp.quantity
             FROM product_part pp JOIN product p ON p.product_id=pp.product_id
             ORDER BY pp.part_id,pp.product_id"
        );
        $modelsByPart = [];
        foreach ($models as $m) {
            $modelsByPart[(int)$m['part_id']][] = [
                'productId' => (int)$m['product_id'],
                'productName' => $m['product_name'],
                'quantity' => (int)$m['quantity'],
            ];
        }

        $rows = [];
        foreach ($parts as $pt) {
            $id = (int)$pt['part_id'];
            $rows[] = [
                'partId' => $id,
                'partName' => $pt['part_name'],
                'categoryId' => (int)$pt['category_id'],
                'categoryName' => $pt['category_name'],
                'weight' => (float)$pt['weight'],
                'price' => (float)$pt['price'],
                'usageCount' => (int)$pt['usage_count'],
                'usagePieces' => (int)$pt['usage_pieces'],
                'stockQuantity' => (int)$pt['stock_quantity'],
                'makerCount' => (int)$pt['maker_count'],
                'shenzhenOnly' => (int)$pt['maker_count'] === 1,
                'makers' => $makerByPart[$id] ?? [],
                'stocks' => $stockByPart[$id] ?? [],
                'usedByModels' => $modelsByPart[$id] ?? [],
            ];
        }

        $this->success('', [
            'profile' => $this->roleProfile(),
            'list' => $rows,
        ]);
    }
}
