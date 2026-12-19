import createAxios from '/@/utils/axios'

/**
 * 翼仓 AeroStock · 无人机库存业务接口
 * 复用 BuildAdmin 的 axios 封装（自动携带 batoken、统一错误处理和loading）。
 * 业务API全部需要后台登录；读取和写入的权限由后端按当前账号选择对应MySQL账号。
 */

export function getDashboardSummary() {
    return createAxios({ url: '/admin/drone.Dashboard/summary', method: 'get' })
}

export function getProductCatalog() {
    return createAxios({ url: '/admin/drone.Catalog/products', method: 'get' })
}

export function getPartCatalog() {
    return createAxios({ url: '/admin/drone.Catalog/parts', method: 'get' })
}

export function getOrganization() {
    return createAxios({ url: '/admin/drone.Organization/index', method: 'get' })
}

export function saveFactory(data: anyObj) {
    return createAxios(
        { url: '/admin/drone.Organization/saveFactory', method: 'post', data },
        { showSuccessMessage: true, loading: true },
        { text: '正在保存工厂信息…' }
    )
}

export function saveWorkshop(data: anyObj) {
    return createAxios(
        { url: '/admin/drone.Organization/saveWorkshop', method: 'post', data },
        { showSuccessMessage: true, loading: true },
        { text: '正在保存车间信息…' }
    )
}

export function getStockList(type: 'product' | 'part') {
    return createAxios({ url: '/admin/drone.Stock/index', method: 'get', params: { type } })
}

export function adjustStock(data: anyObj) {
    return createAxios(
        { url: '/admin/drone.Stock/adjust', method: 'post', data },
        { showSuccessMessage: true, loading: true },
        { text: '正在调整库存…' }
    )
}

export function batchAdjustStock(data: anyObj) {
    return createAxios(
        { url: '/admin/drone.Stock/batchAdjust', method: 'post', data },
        { showSuccessMessage: true, loading: true },
        { text: '正在批量调整库存…' }
    )
}

export function getWorkers() {
    return createAxios({ url: '/admin/drone.Workers/index', method: 'get' })
}

export function saveWorker(data: anyObj) {
    return createAxios(
        { url: '/admin/drone.Workers/save', method: 'post', data },
        { showSuccessMessage: true, loading: true },
        { text: '正在保存工人信息…' }
    )
}

export function resignWorker(data: anyObj) {
    return createAxios(
        { url: '/admin/drone.Workers/resign', method: 'post', data },
        { showSuccessMessage: true, loading: true },
        { text: '正在办理离职…' }
    )
}

export function getAuditLogs(params: anyObj) {
    return createAxios({ url: '/admin/drone.Logs/index', method: 'get', params })
}
