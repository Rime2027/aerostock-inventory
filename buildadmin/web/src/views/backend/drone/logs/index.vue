<template>
    <div class="drone-page logs-page" v-loading="state.loading">
        <PageHero kicker="AUDIT TRAIL · TRACEABLE BY DESIGN" title="审计日志" subtitle="13张业务表的增删改自动留痕 · 谁在何时改了什么，旧值与新值一目了然">
            <span class="hero-chip"><i></i>不可绕过记录</span>
            <span class="hero-chip">当前范围 {{ state.scopeTotal }} 条日志</span>
        </PageHero>

        <section class="log-stat-grid">
            <article class="log-stat all"><span class="log-stat-icon"><svg viewBox="0 0 24 24" fill="none"><path d="M5 4.5h10l4 4v11H5v-15Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" /><path d="M15 4.5v4h4M8 12h8M8 15h6" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg></span><div><small>{{ currentScope.label }}日志</small><strong class="mono-number">{{ formatNumber(state.scopeTotal) }}<em>条</em></strong></div><span class="log-stat-note">覆盖 {{ state.tables.length }} 张业务表</span></article>
            <article class="log-stat insert"><span class="log-stat-icon"><svg viewBox="0 0 24 24" fill="none"><circle cx="12" cy="12" r="8" stroke="currentColor" stroke-width="1.6" /><path d="M12 8v8M8 12h8" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg></span><div><small>INSERT · 新增</small><strong class="mono-number">{{ formatNumber(operationCount('INSERT')) }}<em>条</em></strong></div><span class="log-stat-note">初始建账与新增记录</span></article>
            <article class="log-stat update"><span class="log-stat-icon"><svg viewBox="0 0 24 24" fill="none"><path d="M4 16.5 15.5 5a1.8 1.8 0 0 1 2.6 2.6L6.5 19.1 4 20l.5-2.5-.5-1Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" /><path d="M5 5h5M15 19h4" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg></span><div><small>UPDATE · 修改</small><strong class="mono-number">{{ formatNumber(operationCount('UPDATE')) }}<em>条</em></strong></div><span class="log-stat-note">仅记录实际发生变化的字段</span></article>
            <article class="log-stat delete"><span class="log-stat-icon"><svg viewBox="0 0 24 24" fill="none"><path d="M5 7h14M9 7V4.5h6V7M7 7l.8 12h8.4L17 7M10 10.5v5M14 10.5v5" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" /></svg></span><div><small>DELETE · 删除</small><strong class="mono-number">{{ formatNumber(operationCount('DELETE')) }}<em>条</em></strong></div><span class="log-stat-note">删除前保留完整旧行</span></article>
        </section>

        <section class="drone-surface logs-card">
            <div class="scope-strip">
                <div class="scope-tabs" role="group" aria-label="日志范围">
                    <button v-for="tab in scopeTabs" :key="tab.value" type="button" :class="{ active: state.scope === tab.value }" :aria-pressed="state.scope === tab.value" @click="setScope(tab.value)">{{ tab.label }}<em>{{ formatNumber(state.sourceStats[tab.value] || 0) }}</em></button>
                </div>
                <span class="scope-hint">{{ currentScope.hint }}</span>
            </div>
            <header class="log-toolbar">
                <div class="op-tabs">
                    <button v-for="tab in opTabs" :key="tab.value" type="button" :class="{ active: state.filters.operation_type === tab.value, ['tab-' + tab.value]: true }" @click="state.filters.operation_type = tab.value"><span class="tab-dot"></span>{{ tab.label }}<em v-if="tab.value !== ''">{{ operationCount(tab.value) }}</em></button>
                </div>
                <div class="log-filters">
                    <el-input v-model="state.filters.keyword" clearable placeholder="搜索记录主键、表名或操作人" class="log-search"><template #prefix><svg class="input-icon" viewBox="0 0 20 20" fill="none"><circle cx="8.8" cy="8.8" r="5.3" stroke="currentColor" stroke-width="1.5" /><path d="m13 13 3.3 3.3" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg></template></el-input>
                    <el-select v-model="state.filters.table_name" clearable placeholder="全部业务表" class="log-select"><el-option v-for="t in state.tables" :key="t" :label="tableLabel(t)" :value="t" /></el-select>
                    <el-select v-model="state.filters.operator_name" clearable placeholder="全部操作人" class="log-select operator-select"><el-option v-for="op in state.operators" :key="op" :label="op" :value="op" /></el-select>
                    <ResetFiltersButton :disabled="activeFilterCount === 0" :count="activeFilterCount" @click="clearFilters" />
                </div>
            </header>
            <div class="log-result-bar"><span>筛选结果 <strong>{{ state.total }}</strong> 条日志</span><span class="result-dot"></span><span>按日志序号倒序 · 最新的操作在最上方</span></div>
            <el-table :data="pagedRows" class="logs-table" row-key="log_id" :empty-text="'没有符合条件的审计日志'">
                <template #empty>
                    <div class="filter-empty"><strong>没有匹配的审计日志</strong><span>试试切换操作类型、业务表或操作人，或清除全部筛选。</span><br /><button type="button" @click="clearFilters">清除筛选</button></div>
                </template>
                <el-table-column label="时间" width="139">
                    <template #default="{ row }"><div class="time-cell"><strong class="mono-number">{{ row.operation_time.slice(11, 19) }}</strong><small>{{ row.operation_time.slice(0, 10) }}</small></div></template>
                </el-table-column>
                <el-table-column label="操作账号" width="180">
                    <template #default="{ row }"><div class="operator-cell"><span class="operator-avatar" :class="operatorClass(row.operator_name)">{{ actorInitial(row) }}</span><div><strong>{{ actorLabel(row) }}</strong><small>{{ operatorRole(row.operator_name) }} · {{ sourceLabel(row.audit_source) }}</small></div></div></template>
                </el-table-column>
                <el-table-column label="业务表" width="137"><template #default="{ row }"><span class="table-tag">{{ tableLabel(row.table_name) }}</span><small class="table-raw">{{ row.table_name }}</small></template></el-table-column>
                <el-table-column label="操作" width="110"><template #default="{ row }"><span class="op-badge" :class="'op-' + row.operation_type.toLowerCase()"><i></i>{{ opShort(row.operation_type) }}</span></template></el-table-column>
                <el-table-column label="记录主键" width="148"><template #default="{ row }"><code class="record-key">{{ row.record_key }}</code></template></el-table-column>
                <el-table-column label="变更摘要" min-width="235"><template #default="{ row }"><span class="change-summary" :title="summaryFull(row)">{{ summaryText(row) }}</span></template></el-table-column>
                <el-table-column label="" width="90" align="right"><template #default="{ row }"><button type="button" class="snapshot-btn" @click="openLog(row)">快照 <span>→</span></button></template></el-table-column>
            </el-table>
            <footer class="log-footer"><span>显示第 {{ (state.page - 1) * state.limit + 1 }}–{{ Math.min(state.page * state.limit, state.total) }} 条，共 {{ state.total }} 条</span><el-pagination v-model:current-page="state.page" v-model:page-size="state.limit" background layout="sizes, prev, pager, next" :page-sizes="[10, 20, 50, 100]" :total="state.total" @current-change="load" @size-change="onLimitChange" /></footer>
        </section>

        <div class="audit-note"><span>盾</span><p><strong>日志由数据库触发器自动产生</strong>，与业务DML在同一事务中，回滚时日志一起回滚。新业务日志记录实际后台登录账号及数据库角色；早期日志或数据库直连操作无法追溯个人，回退显示角色账号。UPDATE仅在字段值实际变化时记录；默认展示业务操作，可切换初始化数据或全部记录。日志只读。</p></div>

        <el-drawer v-model="snapshot.visible" size="620px" :with-header="false">
            <div v-if="snapshot.log" class="snapshot-drawer">
                <header class="snap-head" :class="'snap-' + snapshot.log.operation_type.toLowerCase()">
                    <div class="snap-top"><span class="snap-kicker">AUDIT SNAPSHOT · LOG #{{ snapshot.log.log_id }}</span><button type="button" class="drawer-close" aria-label="关闭日志快照" @click="snapshot.visible = false">×</button></div>
                    <div class="snap-title"><span class="snap-op-badge">{{ opShort(snapshot.log.operation_type) }}</span><div><h2>{{ tableLabel(snapshot.log.table_name) }} · {{ snapshot.log.record_key }}</h2><p>{{ snapshot.log.operation_time }} · {{ actorLabel(snapshot.log) }}（{{ operatorRole(snapshot.log.operator_name) }}） · {{ sourceLabel(snapshot.log.audit_source) }}</p></div></div>
                </header>
                <div class="snap-meta">
                    <div><small>业务表</small><strong>{{ snapshot.log.table_name }}</strong></div><div><small>操作类型</small><strong>{{ snapshot.log.operation_type }}</strong></div><div><small>记录主键</small><strong class="mono-number">{{ snapshot.log.record_key }}</strong></div><div><small>日志来源</small><strong>{{ sourceLabel(snapshot.log.audit_source) }}</strong></div>
                </div>
                <template v-if="snapshot.log.operation_type === 'UPDATE'">
                    <section class="snap-section"><h3>变更字段 <small>{{ changedRows(snapshot.log).length }} 项不同</small></h3>
                        <div v-if="changedRows(snapshot.log).length" class="diff-list">
                            <div v-for="d in changedRows(snapshot.log)" :key="d.key" class="diff-row"><span class="diff-label">{{ fieldLabel(d.key) }}<small>{{ d.key }}</small></span><span class="diff-old">{{ formatValue(d.old) }}</span><span class="diff-arrow">→</span><span class="diff-new">{{ formatValue(d.new) }}</span></div>
                        </div>
                        <p v-else class="same-tip">字段值未发生变化（可能只更新了时间字段）。</p>
                    </section>
                </template>
                <div class="json-pair" :class="{ single: snapshot.log.operation_type !== 'UPDATE' }">
                    <section class="json-block old" v-if="snapshot.log.old_data"><header><span class="json-dot old"></span>旧值 old_data<small>修改前 / 删除前</small></header><pre>{{ pretty(snapshot.log.old_data) }}</pre></section>
                    <section class="json-block new" v-if="snapshot.log.new_data"><header><span class="json-dot new"></span>新值 new_data<small>新增后 / 修改后</small></header><pre>{{ pretty(snapshot.log.new_data) }}</pre></section>
                </div>
                <div class="snap-foot"><span>日志为只读快照，由触发器记录；不包含DDL或TRUNCATE操作。</span><button type="button" @click="snapshot.visible = false">关闭快照</button></div>
            </div>
        </el-drawer>
    </div>
</template>

<script setup lang="ts">
import { computed, onActivated, onMounted, reactive, watch } from 'vue'
import PageHero from '/@/components/drone/PageHero.vue'
import ResetFiltersButton from '/@/components/drone/ResetFiltersButton.vue'
import { getAuditLogs } from '/@/api/drone'

const state = reactive<any>({ loading: true, list: [], total: 0, page: 1, limit: 10, scope: 'business', scopeTotal: 0, sourceStats: { business: 0, seed: 0, all: 0 }, tables: [], operators: [], operationStats: [], filters: { keyword: '', table_name: '', operator_name: '', operation_type: '' } })
const snapshot = reactive<any>({ visible: false, log: null })
const pagedRows = computed(() => state.list)
const opTabs = [{ value: '', label: '全部' }, { value: 'INSERT', label: '新增' }, { value: 'UPDATE', label: '修改' }, { value: 'DELETE', label: '删除' }]
const scopeTabs = [
    { value: 'business', label: '业务操作', hint: '默认视图 · 员工、库存等日常业务变更 + 演示样例，已隐藏初始化建账数据' },
    { value: 'seed', label: '初始化数据', hint: '首次建账生成的初始记录，单独查看，不混入日常操作' },
    { value: 'all', label: '全部记录', hint: '汇总查看业务操作、演示样例与初始化数据' },
]
const currentScope = computed(() => scopeTabs.find((t) => t.value === state.scope) || scopeTabs[0])
const hasFilter = computed(() => !!(state.filters.keyword || state.filters.table_name || state.filters.operator_name || state.filters.operation_type))
const activeFilterCount = computed(() => [state.filters.keyword, state.filters.table_name, state.filters.operator_name, state.filters.operation_type].filter(Boolean).length)
const tableNames: Record<string, string> = { factory: '工厂信息', workshop: '车间信息', warehouse: '仓库信息', worker: '工人信息', product_category: '产品类别', part_category: '零件类别', product: '整机档案', workshop_product: '整机定点', part: '零件档案', workshop_part: '零件制造范围', product_part: '产品BOM', product_stock: '成品库存', part_stock: '零件库存', audit_log: '审计日志' }
const fieldNames: Record<string, string> = { factory_id: '工厂号', factory_name: '工厂名称', manager_name: '厂长', workshop_id: '车间号', director_name: '主任', address: '地址', phone: '电话', warehouse_id: '仓库号', warehouse_name: '仓库名', worker_id: '职工号', worker_name: '姓名', age: '年龄', gender: '性别', job_type: '工种', employment_status: '在职状态', hire_date: '入职日期', leave_date: '离职日期', category_id: '类别号', category_name: '类别名', product_id: '产品号', product_name: '产品名称', price: '价格', part_id: '零件号', part_name: '零件名称', weight: '重量', quantity: '数量' }
let debounceTimer: number | undefined
function formatNumber(value: any) { return Number(value || 0).toLocaleString('en-US') }
function operationCount(type: string) {
    if (!type) return state.scopeTotal
    return Number(state.operationStats.find((i: any) => i.operation_type === type)?.count || 0)
}
function tableLabel(name: string) { return tableNames[name] || name }
function fieldLabel(name: string) { return fieldNames[name] || name }
function opShort(op: string) { return ({ INSERT: '新增', UPDATE: '修改', DELETE: '删除' } as Record<string, string>)[op] || op }
function sourceLabel(source: string) { return ({ app: '业务操作', sample: '演示样例', seed: '初始化数据' } as Record<string, string>)[source] || '业务操作' }
function operatorRole(name: string) {
    return ({ superadmin: '超级管理员', '超级管理员': '超级管理员', admin: '业务管理员', manager: '业务管理员', '管理员': '业务管理员', viewer: '普通用户', liuyaowei: '普通用户', '只读用户': '普通用户', root: '数据库管理员' } as Record<string, string>)[name] || '业务账号'
}
function actorLabel(log: any) { return String(log?.operator_account || '').trim() || String(log?.operator_name || '未知操作人') }
function actorInitial(log: any) { const name = actorLabel(log); return name === 'root' ? 'R' : name.slice(0, 1).toUpperCase() }
function operatorClass(name: string) {
    if (name === '超级管理员' || name === 'superadmin') return 'op-super'
    if (name === '管理员' || name === 'manager') return 'op-manager'
    if (name === 'root') return 'op-root'
    return 'op-viewer'
}
function changedRows(log: any) {
    if (!log?.old_data || !log?.new_data) return []
    const stored = String(log.changed_fields || '').split(',').filter(Boolean)
    const keys = stored.length ? stored : [...new Set([...Object.keys(log.old_data), ...Object.keys(log.new_data)])]
    return keys.filter((key) => JSON.stringify(log.old_data[key]) !== JSON.stringify(log.new_data[key])).map((key) => ({ key, old: log.old_data[key], new: log.new_data[key] }))
}
function formatValue(value: any) { return value === null || value === undefined || value === '' ? '∅ 空' : String(value) }
function recordDescription(log: any, data: any) {
    if (!data) return ''
    switch (log.table_name) {
        case 'worker': return `员工 ${data.worker_name}（${data.worker_id}，${data.job_type}）`
        case 'product_stock': return `库存余额 ${data.warehouse_id} · 成品 ${data.product_id} · ${data.quantity} 件`
        case 'part_stock': return `库存余额 ${data.warehouse_id} · 零件 ${data.part_id} · ${data.quantity} 件`
        case 'product': return `整机 ${data.product_name}（#${data.product_id}）`
        case 'part': return `零件 ${data.part_name}（#${data.part_id}）`
        case 'factory': return `工厂 ${data.factory_name}`
        case 'workshop': return `车间 ${data.workshop_id} · ${data.director_name}`
        case 'warehouse': return `仓库 ${data.warehouse_id} · ${data.warehouse_name}`
        case 'product_category':
        case 'part_category': return `类别 ${data.category_name}`
        case 'workshop_product': return `整机定点 ${data.workshop_id} · 产品 ${data.product_id}`
        case 'workshop_part': return `零件制造范围 ${data.workshop_id} · 零件 ${data.part_id}`
        case 'product_part': return `BOM 产品 ${data.product_id} · 零件 ${data.part_id} · 单件 ${data.quantity}`
        default: return ''
    }
}
function summaryText(log: any) {
    if (log.operation_type === 'INSERT') return `新增${recordDescription(log, log.new_data)}`
    if (log.operation_type === 'DELETE') return `删除${recordDescription(log, log.old_data)}`
    const diffs = changedRows(log)
    if (!diffs.length) return '无字段值差异'
    const d = diffs[0]
    const more = diffs.length > 1 ? ` 等${diffs.length}项` : ''
    return `${fieldLabel(d.key)}：${formatValue(d.old)} → ${formatValue(d.new)}${more}`
}
function summaryFull(log: any) {
    if (log.operation_type !== 'UPDATE') return summaryText(log)
    const context = recordDescription(log, log.new_data)
    const lines = changedRows(log).map((d: any) => `${fieldLabel(d.key)}：${formatValue(d.old)} → ${formatValue(d.new)}`)
    return [context, ...lines].filter(Boolean).join('\n')
}
function pretty(value: any) { return JSON.stringify(value, null, 2) }
function openLog(row: any) { snapshot.log = row; snapshot.visible = true }
function clearFilters() { state.filters.keyword = ''; state.filters.table_name = ''; state.filters.operator_name = ''; state.filters.operation_type = '' }
async function load() {
    state.loading = true
    try {
        const res = await getAuditLogs({ page: state.page, limit: state.limit, scope: state.scope, ...state.filters })
        const data = res.data
        state.list = data.list
        state.total = data.total
        state.scopeTotal = data.scopeTotal
        state.sourceStats = data.sourceStats
        state.tables = data.tables
        state.operators = data.operators
        state.operationStats = data.operationStats
    } finally {
        state.loading = false
    }
}
function onLimitChange() { state.page = 1; load() }
function setScope(scope: string) { state.scope = scope }
watch(() => [state.scope, state.filters.table_name, state.filters.operator_name, state.filters.operation_type], () => { state.page = 1; load() })
watch(() => state.filters.keyword, () => {
    window.clearTimeout(debounceTimer)
    debounceTimer = window.setTimeout(() => { state.page = 1; load() }, 260)
})
onMounted(load)
onActivated(() => { if (state.list.length) load() })
</script>

<style scoped lang="scss">
.logs-page { color:#172033; }
.log-stat-grid { display:grid; grid-template-columns:repeat(4,minmax(0,1fr)); gap:14px; margin-top:16px; }
.log-stat { display:flex; align-items:center; gap:11px; flex-wrap:wrap; min-height:86px; padding:14px 17px; border-radius:16px; background:#fff; border:1px solid #e8eef7; box-shadow:0 5px 18px rgba(15,23,42,.035); }
.log-stat-icon { width:37px; height:37px; flex:0 0 37px; display:inline-flex; align-items:center; justify-content:center; border-radius:11px; background:#eff6ff; color:#2563eb; } .log-stat-icon svg { width:21px; height:21px; } .log-stat.insert .log-stat-icon { color:#059669; background:#ecfdf5; } .log-stat.update .log-stat-icon { color:#d97706; background:#fff7ed; } .log-stat.delete .log-stat-icon { color:#dc2626; background:#fef2f2; }
.log-stat small { display:block; color:#94a3b8; font-size:10.5px; } .log-stat strong { display:block; font-family:var(--aero-font-numeric); font-size:25px; font-weight:600; line-height:1.3; color:#1e293b; } .log-stat strong em { font-style:normal; font-family:var(--aero-font-sans); font-size:10px; font-weight:400; color:#94a3b8; margin-left:3px; } .log-stat-note { flex:1 0 100%; padding-left:48px; margin-top:-6px; color:#94a3b8; font-size:10px; }
.logs-card { margin-top:16px; overflow:hidden; }
.log-toolbar { display:flex; align-items:center; justify-content:space-between; gap:12px; padding:17px 22px 14px; flex-wrap:wrap; }
.op-tabs { display:flex; gap:4px; padding:4px; border-radius:11px; background:#f1f5f9; } .op-tabs button { display:inline-flex; align-items:center; gap:6px; border:0; border-radius:8px; padding:6px 11px; background:transparent; color:#64748b; font-family:inherit; font-size:11.5px; cursor:pointer; white-space:nowrap; transition:all .16s; } .op-tabs button em { font-style:normal; font-family:var(--aero-font-numeric); font-size:10px; color:#94a3b8; } .op-tabs button.active { background:#fff; color:#1d4ed8; font-weight:600; box-shadow:0 2px 7px rgba(15,23,42,.08); } .op-tabs button.active em { color:#2563eb; } .tab-dot { display:inline-block; width:5px; height:5px; border-radius:50%; background:#94a3b8; } .tab-INSERT .tab-dot { background:#22c55e; } .tab-UPDATE .tab-dot { background:#f59e0b; } .tab-DELETE .tab-dot { background:#ef4444; }
.log-filters { display:flex; align-items:center; gap:8px; flex-wrap:wrap; } .log-search { width:245px; } .log-select { width:144px; } .operator-select { width:132px; } .input-icon { width:15px; height:15px; color:#94a3b8; } .clear-filter { border:0; background:none; color:#2563eb; font-family:inherit; font-size:11px; cursor:pointer; white-space:nowrap; }
.log-result-bar { display:flex; align-items:center; gap:7px; padding:0 22px 10px; color:#94a3b8; font-size:10.5px; } .log-result-bar strong { color:#334155; font-family:var(--aero-font-numeric); font-size:12px; } .result-dot { width:3px; height:3px; border-radius:50%; background:#cbd5e1; margin:0 2px; }
.logs-table { width:100%; }
.time-cell strong { display:block; color:#334155; font-family:var(--aero-font-numeric); font-size:12px; font-weight:600; letter-spacing:.2px; } .time-cell small { display:block; margin-top:2px; color:#94a3b8; font-family:var(--aero-font-numeric); font-size:10px; }
.operator-cell { display:flex; align-items:center; gap:7px; } .operator-avatar { width:27px; height:27px; flex:0 0 27px; display:inline-flex; align-items:center; justify-content:center; border-radius:9px; background:#eff6ff; color:#2563eb; font-family:var(--aero-font-numeric); font-size:11px; font-weight:600; } .operator-avatar.op-super { background:#eef2ff; color:#4f46e5; } .operator-avatar.op-manager { background:#ecfdf5; color:#0f766e; } .operator-avatar.op-root { background:#f1f5f9; color:#64748b; } .operator-avatar.op-viewer { background:#fff7ed; color:#d97706; } .operator-cell strong { display:block; color:#334155; font-size:11.5px; font-weight:600; } .operator-cell small { display:block; margin-top:1px; color:#94a3b8; font-size:9.5px; }
.table-tag { display:inline-block; padding:3px 7px; border-radius:6px; color:#475569; background:#f1f5f9; font-size:10.5px; } .table-raw { display:block; margin-top:3px; color:#a0aec0; font-family:Consolas,monospace; font-size:9px; }
.op-badge { display:inline-flex; align-items:center; gap:5px; padding:3px 7px; border-radius:6px; font-size:10.5px; font-weight:500; } .op-badge i { width:5px; height:5px; border-radius:50%; background:currentColor; } .op-badge.op-insert { color:#059669; background:#ecfdf5; } .op-badge.op-update { color:#c2680a; background:#fff7ed; } .op-badge.op-delete { color:#dc2626; background:#fef2f2; }
.record-key { display:inline-block; max-width:126px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; padding:3px 6px; border-radius:5px; background:#f8fafc; border:1px solid #eef2f7; color:#475569; font-family:Consolas,'Courier New',monospace; font-size:10.5px; vertical-align:middle; }
.change-summary { display:block; color:#64748b; font-size:10.5px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
.snapshot-btn { border:0; background:none; padding:0; color:#2563eb; font-family:inherit; font-size:11px; font-weight:500; cursor:pointer; white-space:nowrap; } .snapshot-btn:hover { text-decoration:underline; } .snapshot-btn span { margin-left:3px; }
.log-footer { display:flex; align-items:center; justify-content:space-between; gap:10px; padding:14px 22px 16px; color:#94a3b8; font-size:10.5px; }
.audit-note { display:flex; align-items:flex-start; gap:10px; margin-top:15px; padding:13px 16px; border-radius:13px; background:#eef4fb; border:1px solid #dfeaf6; color:#64748b; } .audit-note > span { width:25px; height:25px; flex:0 0 25px; display:inline-flex; align-items:center; justify-content:center; border-radius:8px; color:#2563eb; background:#dceafd; font-size:11px; font-weight:600; } .audit-note p { margin:1px 0 0; font-size:10.5px; line-height:1.65; } .audit-note strong { color:#475569; font-weight:600; display:block; font-size:11px; margin-bottom:1px; }
.snapshot-drawer { min-height:100%; display:flex; flex-direction:column; }
.snap-head { margin:-24px -20px 0; padding:22px 26px 19px; color:#fff; background:radial-gradient(circle at 90% 0%,rgba(56,189,248,.26),transparent 40%),linear-gradient(125deg,#0b1b33,#123c69); } .snap-head.snap-insert { background:radial-gradient(circle at 90% 0%,rgba(52,211,153,.26),transparent 40%),linear-gradient(125deg,#0b2433,#0e4c4c); } .snap-head.snap-update { background:radial-gradient(circle at 90% 0%,rgba(251,191,36,.25),transparent 40%),linear-gradient(125deg,#16243a,#4e3b28); } .snap-head.snap-delete { background:radial-gradient(circle at 90% 0%,rgba(248,113,113,.26),transparent 40%),linear-gradient(125deg,#1e2034,#552e38); }
.snap-top { display:flex; justify-content:space-between; align-items:center; } .snap-kicker { color:#7dd3fc; font-family:var(--aero-font-numeric); font-size:10px; font-weight:600; letter-spacing:1.4px; } .drawer-close { border:0; background:rgba(255,255,255,.1); color:#e0f2fe; width:26px; height:26px; border-radius:8px; cursor:pointer; font-size:19px; line-height:1; }
.snap-title { display:flex; align-items:center; gap:10px; margin-top:16px; } .snap-op-badge { display:inline-flex; align-items:center; justify-content:center; padding:5px 10px; border-radius:8px; background:rgba(255,255,255,.14); border:1px solid rgba(255,255,255,.16); color:#fff; font-size:11px; font-weight:600; } .snap-title h2 { margin:0; color:#fff; font-size:20px; font-weight:650; line-height:1.35; } .snap-title p { margin:3px 0 0; color:#b2cce2; font-size:10.5px; }
.snap-meta { display:grid; grid-template-columns:1fr 1fr 1.3fr; margin:0 -20px; padding:15px 26px; background:#f8fafc; border-bottom:1px solid #e8eef7; } .snap-meta div { padding-left:14px; border-left:1px solid #e2eaf3; } .snap-meta div:first-child { padding-left:0; border-left:0; } .snap-meta small { display:block; color:#94a3b8; font-size:10px; } .snap-meta strong { display:block; margin-top:4px; color:#334155; font-size:12px; font-weight:600; }
.snap-section { padding:19px 4px 0; } .snap-section h3 { display:flex; align-items:center; gap:7px; margin:0 0 10px; color:#1e293b; font-size:13px; font-weight:650; } .snap-section h3 small { font-weight:400; color:#94a3b8; font-size:10px; }
.diff-list { display:flex; flex-direction:column; gap:6px; } .diff-row { display:flex; align-items:center; gap:9px; padding:9px 11px; border-radius:10px; border:1px solid #eef2f7; background:#fff; font-size:11.5px; flex-wrap:wrap; } .diff-label { flex:0 0 106px; color:#475569; font-weight:600; display:flex; flex-direction:column; gap:2px; } .diff-label small { color:#94a3b8; font-family:Consolas,monospace; font-size:9px; font-weight:400; } .diff-old { flex:1; min-width:90px; padding:4px 8px; border-radius:6px; background:#fef2f2; color:#b4534b; text-decoration:line-through; font-family:Consolas,monospace; font-size:11px; word-break:break-all; } .diff-arrow { color:#94a3b8; } .diff-new { flex:1; min-width:90px; padding:4px 8px; border-radius:6px; background:#ecfdf5; color:#0f766e; font-family:Consolas,monospace; font-size:11px; word-break:break-all; } .same-tip { margin:0; color:#94a3b8; font-size:11px; }
.json-pair { display:grid; grid-template-columns:1fr 1fr; gap:10px; padding:17px 4px 0; } .json-pair.single { grid-template-columns:1fr; }
.json-block { border:1px solid #e8eef7; border-radius:11px; overflow:hidden; background:#f8fafc; } .json-block header { display:flex; align-items:center; gap:6px; padding:8px 10px; color:#475569; font-family:var(--aero-font-numeric); font-size:10.5px; font-weight:600; border-bottom:1px solid #e8eef7; background:#fff; } .json-block header small { margin-left:auto; color:#94a3b8; font-family:var(--aero-font-sans); font-size:9px; font-weight:400; } .json-dot { display:inline-block; width:6px; height:6px; border-radius:50%; background:#ef4444; } .json-dot.new { background:#10b981; }
.json-block pre { margin:0; padding:11px 11px 12px; color:#475569; font-family:Consolas,'Courier New',monospace; font-size:10.5px; line-height:1.65; white-space:pre-wrap; word-break:break-word; }
.snap-foot { display:flex; align-items:center; justify-content:space-between; gap:10px; margin-top:20px; padding-top:15px; border-top:1px solid #eef2f7; color:#94a3b8; font-size:10px; line-height:1.6; } .snap-foot button { flex-shrink:0; padding:6px 13px; border:1px solid #dbe6f2; border-radius:8px; background:#fff; color:#475569; cursor:pointer; font-family:inherit; font-size:10.5px; }
.scope-strip { display:flex; align-items:center; gap:12px; flex-wrap:wrap; padding:17px 22px 0; }
.scope-tabs { display:inline-flex; align-items:center; gap:3px; padding:3px; border:1px solid #e3eaf3; border-radius:8px; background:#f1f5f9; }
.scope-tabs button { display:inline-flex; align-items:center; gap:6px; height:29px; padding:0 11px; border:0; border-radius:5px; background:transparent; color:#64748b; font:inherit; font-size:12.5px; cursor:pointer; white-space:nowrap; transition:background-color .16s ease, color .16s ease, box-shadow .16s ease; }
.scope-tabs button:hover { color:#1d4ed8; background:rgba(255,255,255,.65); }
.scope-tabs button.active { color:#1d4ed8; background:#fff; font-weight:600; box-shadow:0 1px 4px rgba(15,23,42,.1); }
.scope-tabs em { display:inline-flex; align-items:center; justify-content:center; min-width:18px; padding:1px 5px; border-radius:4px; background:rgba(148,163,184,.16); color:#64748b; font-family:var(--aero-font-numeric); font-size:10.5px; font-style:normal; font-weight:600; }
.scope-tabs button.active em { background:#dbeafe; color:#2563eb; }
.scope-hint { color:#6b7a8f; font-size:12px; line-height:1.5; }
.log-toolbar { padding-top:12px; }
.log-stat small { color:#64748b; font-size:12px; }
.log-stat strong { font-size:27px; }
.log-stat strong em { font-size:11.5px; color:#7b8798; }
.log-stat-note { color:#7b8798; font-size:11.5px; }
.op-tabs button { font-size:12.5px; }
.op-tabs button em { font-size:11px; }
.log-result-bar { color:#64748b; font-size:12px; }
.log-result-bar strong { font-size:13px; }
.time-cell strong { font-size:13.5px; }
.time-cell small { color:#7b8798; font-size:11.5px; }
.operator-cell strong { font-size:13px; }
.operator-cell small { color:#7b8798; font-size:11.5px; white-space:nowrap; }
.operator-avatar { font-size:12px; }
.table-tag { font-size:12px; padding:4px 7px; }
.table-raw { color:#7b8798; font-size:10.5px; }
.op-badge { font-size:12px; padding:4px 8px; }
.record-key { font-size:11.5px; }
.change-summary { color:#475569; font-size:12.5px; line-height:1.55; }
.snapshot-btn { font-size:12.5px; }
.log-footer { color:#7b8798; font-size:12px; }
.audit-note p { font-size:12px; color:#64748b; }
.audit-note strong { font-size:12.5px; }
.snap-meta { grid-template-columns:1fr 1fr 1.3fr .9fr; }
.snap-title p { font-size:12px; color:#bcd3e6; }
.snap-meta small { font-size:11px; color:#7b8798; }
.snap-meta strong { font-size:13px; }
.diff-row { font-size:12.5px; }
.diff-label small { font-size:10.5px; }
.diff-old, .diff-new { font-size:12px; }
.json-block header { font-size:11.5px; }
.json-block header small { font-size:10.5px; }
.json-block pre { font-size:11.5px; }
@media(max-width:1180px){ .log-stat-grid{grid-template-columns:repeat(2,1fr);} }
@media(max-width:760px){ .log-stat-grid{grid-template-columns:1fr;} .log-toolbar{align-items:flex-start;} .log-footer{flex-direction:column;align-items:flex-start;} .json-pair{grid-template-columns:1fr;} .log-result-bar{flex-wrap:wrap;} .scope-strip{align-items:flex-start;} .snap-meta{grid-template-columns:1fr 1fr;row-gap:12px;} }
</style>
