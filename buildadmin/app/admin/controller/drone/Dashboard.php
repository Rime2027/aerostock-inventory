<?php
declare(strict_types=1);

namespace app\admin\controller\drone;

/**
 * 工作台：库存总览、三地工厂能力与最近变更。
 */
class Dashboard extends Base
{
    public function summary(): void
    {
        $db = $this->inventory();
        $canViewLogs = $this->canViewAuditLogs();

        $productStock = $db->query('SELECT COUNT(*) AS sku_rows, COALESCE(SUM(quantity),0) AS quantity FROM product_stock')[0];
        $partStock    = $db->query('SELECT COUNT(*) AS sku_rows, COALESCE(SUM(quantity),0) AS quantity FROM part_stock')[0];
        $productCount = (int)$db->query('SELECT COUNT(*) AS c FROM product')[0]['c'];
        $partCount    = (int)$db->query('SELECT COUNT(*) AS c FROM part')[0]['c'];
        $workerCount  = (int)$db->query('SELECT COUNT(*) AS c FROM worker')[0]['c'];
        $logCount     = $canViewLogs ? (int)$db->query('SELECT COUNT(*) AS c FROM audit_log')[0]['c'] : 0;

        $categories = $db->query(
            'SELECT c.category_name AS name, COUNT(p.product_id) AS count
             FROM product_category c LEFT JOIN product p ON p.category_id=c.category_id
             GROUP BY c.category_id,c.category_name ORDER BY c.category_id'
        );

        $factories = $db->query(
            "SELECT f.factory_id, f.factory_name, f.manager_name,
                    (SELECT COUNT(*) FROM workshop w WHERE w.factory_id=f.factory_id) AS workshop_count,
                    (SELECT COUNT(DISTINCT wp.product_id) FROM workshop_product wp JOIN workshop w ON w.workshop_id=wp.workshop_id WHERE w.factory_id=f.factory_id) AS product_models,
                    (SELECT COUNT(DISTINCT wpt.part_id) FROM workshop_part wpt JOIN workshop w ON w.workshop_id=wpt.workshop_id WHERE w.factory_id=f.factory_id) AS part_kinds,
                    (SELECT COALESCE(SUM(ps.quantity),0) FROM product_stock ps JOIN warehouse wh ON wh.warehouse_id=ps.warehouse_id WHERE wh.factory_id=f.factory_id) AS product_qty,
                    (SELECT COALESCE(SUM(pts.quantity),0) FROM part_stock pts JOIN warehouse wh ON wh.warehouse_id=pts.warehouse_id WHERE wh.factory_id=f.factory_id) AS part_qty,
                    (SELECT COUNT(*) FROM worker k JOIN workshop w ON w.workshop_id=k.workshop_id WHERE w.factory_id=f.factory_id AND k.employment_status='在职') AS worker_count,
                    (SELECT COUNT(*) FROM worker k JOIN workshop w ON w.workshop_id=k.workshop_id WHERE w.factory_id=f.factory_id AND k.employment_status='离职') AS resigned_count
             FROM factory f ORDER BY FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01')"
        );

        $productWarehouses = $db->query(
            "SELECT wh.warehouse_id, wh.warehouse_name, f.factory_id, f.factory_name,
                    COUNT(ps.product_id) AS sku_count, COALESCE(SUM(ps.quantity),0) AS quantity
             FROM product_stock ps
             JOIN warehouse wh ON wh.warehouse_id=ps.warehouse_id
             JOIN factory f ON f.factory_id=wh.factory_id
             GROUP BY wh.warehouse_id,wh.warehouse_name,f.factory_id,f.factory_name
             ORDER BY FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01')"
        );

        $partWarehouses = $db->query(
            "SELECT wh.warehouse_id, wh.warehouse_name, f.factory_id, f.factory_name,
                    COUNT(pts.part_id) AS sku_count, COALESCE(SUM(pts.quantity),0) AS quantity
             FROM part_stock pts
             JOIN warehouse wh ON wh.warehouse_id=pts.warehouse_id
             JOIN factory f ON f.factory_id=wh.factory_id
             GROUP BY wh.warehouse_id,wh.warehouse_name,f.factory_id,f.factory_name
             ORDER BY FIELD(f.factory_id,'SZ-F01','EZ-F01','XA-F01')"
        );

        $productRanking = $db->query(
            'SELECT p.product_id, p.product_name, pc.category_name, SUM(ps.quantity) AS quantity,
                    COUNT(DISTINCT ps.warehouse_id) AS warehouse_count
             FROM product p
             JOIN product_category pc ON pc.category_id=p.category_id
             JOIN product_stock ps ON ps.product_id=p.product_id
             GROUP BY p.product_id,p.product_name,pc.category_name
             ORDER BY quantity DESC,p.product_id'
        );

        // 界面关注阈值：仅用于前端提示，不写入数据库，也不构成业务约束。
        $lowStock = $db->query(
            "SELECT ps.warehouse_id, f.factory_name, p.product_id, p.product_name, ps.quantity
             FROM product_stock ps
             JOIN warehouse wh ON wh.warehouse_id=ps.warehouse_id
             JOIN factory f ON f.factory_id=wh.factory_id
             JOIN product p ON p.product_id=ps.product_id
             WHERE ps.quantity <= 5
             ORDER BY ps.quantity ASC,p.product_id LIMIT 8"
        );

        $recentLogs = $canViewLogs ? $db->query(
        "SELECT log_id,table_name,operation_type,record_key,operator_name,operator_account,operation_time
             FROM audit_log
             WHERE operation_type<>'INSERT' OR operator_name<>'root'
             ORDER BY log_id DESC LIMIT 5"
        ) : [];

        $logStats = $canViewLogs ? $db->query(
            'SELECT operation_type AS type, COUNT(*) AS count FROM audit_log GROUP BY operation_type'
        ) : [];

        $this->success('', [
            'profile' => $this->roleProfile(),
            'generatedAt' => date('Y-m-d H:i:s'),
            'metrics' => [
                'productQuantity' => (int)$productStock['quantity'],
                'productStockRows' => (int)$productStock['sku_rows'],
                'partQuantity' => (int)$partStock['quantity'],
                'partStockRows' => (int)$partStock['sku_rows'],
                'productModels' => $productCount,
                'partKinds' => $partCount,
                'workers' => $workerCount,
                'logCount' => $logCount,
                'lowStockCount' => count($lowStock),
            ],
            'categories' => $categories,
            'factories' => $factories,
            'productWarehouses' => $productWarehouses,
            'partWarehouses' => $partWarehouses,
            'productRanking' => $productRanking,
            'lowStock' => $lowStock,
            'recentLogs' => $recentLogs,
            'logStats' => $logStats,
        ]);
    }
}
