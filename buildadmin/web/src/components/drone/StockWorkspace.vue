<template>
    <div class="drone-page stock-page" v-loading="state.loading">
        <PageHero :kicker="isProduct ? 'INVENTORY · FINISHED GOODS' : 'INVENTORY · COMPONENTS'" :title="isProduct ? '成品库存' : '零件库存'" :subtitle="subtitle">
            <span class="hero-chip"><i></i>库存余额直连数据库</span>
            <span class="hero-chip">共 {{ state.rowCount }} 条余额</span>
        </PageHero>

        <div v-if="!state.profile.canWrite" class="readonly-tip">
            <span class="readonly-icon">i</span>
            当前登录身份为「{{ state.profile.username }}」，仅可查看库存和审计日志；库存调整入口已隐藏。
        </div>

        <section class="stock-overview">
            <article class="overview-total">
                <div class="overview-total-copy">
                    <span class="overview-label">{{ isProduct ? '成品' : '零件' }}库存总量</span>
                    <strong class="mono-number">{{ formatNumber(state.totalQuantity) }}<small>件</small></strong>
                    <span class="overview-note">{{ state.rowCount }} 条仓库 × {{ isProduct ? '整机' : '零件' }}余额 · 单位：件</span>
                </div>
                <div class="total-orbit" aria-hidden="true">
                    <span class="orbit-ring"></span>
                    <svg viewBox="0 0 52 52" fill="none"><path v-if="isProduct" d="M7 27c7-11 13-11 19-2 6-9 12-9 19 2-7 11-13 11-19 2-6 9-12 9-19-2Z" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" /><path v-if="isProduct" d="M26 16v22" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" /><path v-else d="m26 7 16 9v18l-16 10L10 34V16l16-9Z" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" /><circle v-if="!isProduct" cx="26" cy="26" r="5.5" stroke="currentColor" stroke-width="1.7" /></svg>
                </div>
            </article>
            <article v-for="(wh, index) in state.warehouseSummary" :key="wh.warehouse_id" class="overview-warehouse" :class="'wh-' + index">
                <div class="wh-top"><span class="wh-code">{{ wh.warehouse_id }}</span><span class="wh-share">{{ percent(wh.quantity, state.totalQuantity) }}%</span></div>
                <div class="wh-name">{{ wh.warehouse_name }}<small>{{ wh.factory_name }}</small></div>
                <div class="wh-bottom"><strong class="mono-number">{{ formatNumber(wh.quantity) }}</strong><span>{{ wh.sku_count }} 个{{ isProduct ? '型号' : '零件品种' }}</span></div>
                <div class="wh-progress"><i :style="{ width: percent(wh.quantity, state.totalQuantity) + '%' }"></i></div>
            </article>
        </section>

        <section class="drone-surface stock-table-card">
            <header class="table-top">
                <div>
                    <div class="table-heading-line">
                        <h2>{{ isProduct ? '成品库存明细' : '零件库存明细' }}</h2>
                        <span class="stock-result-badge">筛选 <b>{{ filteredRows.length }}</b> 条<em>共 {{ state.rowCount }} 条余额</em></span>
                    </div>
                    <p>按仓库查看当前余额{{ state.profile.canWrite ? '，支持单条手工调整与勾选批量调整' : '，当前为只读视图' }}</p>
                </div>
                <div class="table-actions">
                    <span v-if="state.profile.canWrite && selectedRows.length" class="selected-hint">已选 <b>{{ selectedRows.length }}</b> 项</span>
                    <el-button v-if="state.profile.canWrite" type="primary" :disabled="!selectedRows.length" @click="openBatch">
                        <svg class="btn-svg" viewBox="0 0 20 20" fill="none"><path d="M4 6h12M4 10h12M4 14h8" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /><path d="m15 13 2 2-2 2" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" /></svg>
                        批量调整{{ selectedRows.length ? `（${selectedRows.length}）` : '' }}
                    </el-button>
                    <el-tooltip content="重新读取库存" placement="top">
                        <button class="icon-button" type="button" aria-label="刷新库存" @click="load"><svg viewBox="0 0 20 20" fill="none"><path d="M16 7.5A6.5 6.5 0 1 0 16.2 12" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /><path d="M16 4v3.8h-3.8" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" /></svg></button>
                    </el-tooltip>
                </div>
            </header>
            <div class="filter-row filter-toolbar-surface stock-filter-row">
                <el-input v-model="filters.keyword" clearable :placeholder="isProduct ? '产品名称 / 产品号 / 仓库' : '零件名称 / 零件号 / 仓库'" class="search-input stock-search">
                    <template #prefix><svg class="input-icon" viewBox="0 0 20 20" fill="none"><circle cx="8.8" cy="8.8" r="5.3" stroke="currentColor" stroke-width="1.5" /><path d="m13 13 3.3 3.3" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg></template>
                </el-input>
                <el-select v-model="filters.warehouse" clearable placeholder="全部仓库" class="filter-select stock-warehouse">
                    <el-option v-for="wh in warehouseOptions" :key="wh.warehouse_id" :label="wh.warehouse_name" :value="wh.warehouse_id" />
                </el-select>
                <el-select v-model="filters.category" clearable placeholder="全部类别" class="filter-select stock-category">
                    <el-option v-for="cat in categoryOptions" :key="cat" :label="cat" :value="cat" />
                </el-select>
                <el-select v-if="isProduct" v-model="filters.model" clearable filterable placeholder="全部机型" class="filter-select stock-model">
                    <el-option v-for="model in modelOptions" :key="model.product_id" :label="`${model.product_name} · ${model.product_id}`" :value="String(model.product_id)" />
                </el-select>
                <div class="level-tabs" role="group" aria-label="库存状态快速筛选">
                    <button type="button" :class="{ active: filters.level === '' }" :aria-pressed="filters.level === ''" @click="filters.level = ''"><i class="level-dot all"></i>全部<em>{{ levelCounts.all }}</em></button>
                    <button type="button" :class="{ active: filters.level === 'ok' }" :aria-pressed="filters.level === 'ok'" @click="filters.level = 'ok'"><i class="level-dot ok"></i>充足<em>{{ levelCounts.ok }}</em></button>
                    <button type="button" :class="{ active: filters.level === 'mid' }" :aria-pressed="filters.level === 'mid'" @click="filters.level = 'mid'"><i class="level-dot mid"></i>适中<em>{{ levelCounts.mid }}</em></button>
                    <button type="button" :class="{ active: filters.level === 'low' }" :aria-pressed="filters.level === 'low'" @click="filters.level = 'low'"><i class="level-dot low"></i>关注<em>{{ levelCounts.low }}</em></button>
                </div>
                <ResetFiltersButton :disabled="activeFilterCount === 0" :count="activeFilterCount" @click="clearFilters" />
            </div>

            <el-table ref="tableRef" :data="pagedRows" @selection-change="onSelectionChange" row-key="rowKey" class="stock-table" :empty-text="'没有符合条件的库存记录'" @row-click="onRowClick">
                <template #empty>
                    <div class="filter-empty"><strong>没有匹配的库存记录</strong><span>试试其他关键词或仓库，或一键清除当前筛选。</span><br /><button type="button" @click="clearFilters">清除筛选</button></div>
                </template>
                <el-table-column v-if="state.profile.canWrite" type="selection" width="48" :selectable="() => true" reserve-selection />
                <el-table-column label="仓库存放" min-width="190">
                    <template #default="{ row }">
                        <div class="warehouse-cell">
                            <span class="wh-dot" :class="'dot-' + factoryIndex(row.factory_id)">{{ factoryCode(row.factory_id) }}</span>
                            <div><div class="cell-main">{{ row.warehouse_name }}</div><div class="cell-sub">{{ row.warehouse_id }} · {{ row.factory_name }}</div></div>
                        </div>
                    </template>
                </el-table-column>
                <el-table-column :label="isProduct ? '整机型号' : '零件名称'" min-width="220">
                    <template #default="{ row }">
                        <div class="item-cell">
                            <span class="item-icon" :class="{ specialized: row.shenzhenOnly }">
                                <svg v-if="isProduct" viewBox="0 0 24 24" fill="none"><path d="m3.5 13 17-7-5 14-3.1-5.2L3.5 13Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round" /></svg>
                                <svg v-else viewBox="0 0 24 24" fill="none"><path d="m12 3 8.2 4.7v8.6L12 21l-8.2-4.7V7.7L12 3Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round" /><circle cx="12" cy="12" r="3" stroke="currentColor" stroke-width="1.5" /></svg>
                            </span>
                            <div><div class="cell-main">{{ isProduct ? row.product_name : row.part_name }}</div><div class="cell-sub">{{ isProduct ? 'ID ' + row.product_id : 'ID ' + row.part_id }}{{ isProduct ? '' : ' · ' + row.weight + ' g' }}</div></div>
                        </div>
                    </template>
                </el-table-column>
                <el-table-column label="类别" min-width="118">
                    <template #default="{ row }"><span class="soft-tag" :class="row.category_name === '行业级无人机' ? 'tag-industry' : ''">{{ row.category_name }}</span></template>
                </el-table-column>
                <el-table-column :label="isProduct ? '官方参考价' : '模拟成本'" min-width="112" align="right">
                    <template #default="{ row }"><span class="price-text mono-number">¥{{ formatMoney(row.price) }}</span></template>
                </el-table-column>
                <el-table-column label="当前库存" min-width="144" align="right">
                    <template #default="{ row }">
                        <div class="qty-cell" :class="'qty-' + row.quantity_level">
                            <span class="qty-badge"><i></i></span>
                            <strong class="mono-number">{{ formatNumber(row.quantity) }}</strong><small>件</small>
                            <em>{{ levelLabel(row.quantity_level) }}</em>
                        </div>
                    </template>
                </el-table-column>
                <el-table-column v-if="state.profile.canWrite" label="操作" width="118" fixed="right" align="right">
                    <template #default="{ row }">
                        <button class="adjust-link" type="button" @click.stop="openAdjust(row)">
                            <svg viewBox="0 0 20 20" fill="none"><path d="M4 14.5h2.2L15.3 5.4a1.5 1.5 0 0 0-2.1-2.1L4.1 12.4 4 14.5Z" stroke="currentColor" stroke-width="1.45" stroke-linejoin="round" /><path d="m11.8 4.8 2.1 2.1M4 17h12" stroke="currentColor" stroke-width="1.45" stroke-linecap="round" /></svg>
                            调整库存
                        </button>
                    </template>
                </el-table-column>
            </el-table>
            <footer class="table-footer">
                <span>共 {{ filteredRows.length }} 条{{ state.profile.canWrite ? ' · 点击行首方框可批量调整 · 每次调整自动写入审计日志' : '' }}</span>
                <el-pagination v-model:current-page="pagination.page" v-model:page-size="pagination.size" background layout="sizes, prev, pager, next" :page-sizes="[10, 20, 50, 100]" :total="filteredRows.length" />
            </footer>
        </section>

        <el-dialog v-model="adjust.visible" :title="adjustTitle" width="468px" align-center destroy-on-close>
            <div class="adjust-context">
                <span class="adjust-item-icon"><svg viewBox="0 0 24 24" fill="none"><path d="m3.5 13 17-7-5 14-3.1-5.2L3.5 13Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round" /></svg></span>
                <div><strong>{{ adjust.row?.product_name || adjust.row?.part_name }}</strong><small>{{ adjust.row?.warehouse_name }} · {{ adjust.row?.warehouse_id }} · 当前库存 {{ adjust.row?.quantity }} 件</small></div>
            </div>
            <div class="mode-tabs">
                <button v-for="opt in modeOptions" :key="opt.value" type="button" :class="{ active: adjust.mode === opt.value }" @click="adjust.mode = opt.value">{{ opt.label }}</button>
            </div>
            <div class="amount-row">
                <label for="adjust-amount">调整数量</label>
                <el-input-number id="adjust-amount" v-model="adjust.amount" :min="adjust.mode === 'set' ? 0 : 1" :max="999999" :step="1" step-strictly controls-position="right" />
                <span class="amount-unit">件</span>
            </div>
            <div class="preview-line" :class="{ danger: previewTarget < 0 || previewNoChange, readonly: state.profile.role !== 'super' && false }">
                <span>调整结果预览</span>
                <strong v-if="previewTarget >= 0 && !previewNoChange" class="mono-number">{{ adjust.row?.quantity }} <i>→</i> {{ previewTarget }} <small>件</small></strong>
                <strong v-else-if="previewTarget < 0" class="invalid-text">库存不足，无法减少</strong>
                <strong v-else class="invalid-text">数量没有变化</strong>
            </div>
            <div class="dialog-note"><span>i</span>库存余额直接变更，审计触发器自动记录操作前后的数据；本操作不可在页面撤销。</div>
            <template #footer>
                <el-button @click="adjust.visible = false">取消</el-button>
                <el-button type="primary" :loading="adjust.saving" :disabled="!adjustValid" @click="confirmAdjust">确认调整</el-button>
            </template>
        </el-dialog>

        <el-dialog v-model="batch.visible" title="批量调整库存" width="500px" align-center destroy-on-close>
            <div class="batch-summary">
                <span class="batch-count mono-number">{{ selectedRows.length }}</span>
                <div><strong>已勾选 {{ selectedRows.length }} 条库存记录</strong><small>将统一执行同一种调整，任一记录失败则整批回滚</small></div>
            </div>
            <div class="selected-preview">
                <span v-for="row in selectedRows.slice(0, 4)" :key="row.rowKey" class="selected-chip">{{ row.product_name || row.part_name }}<small>{{ row.warehouse_id }}</small></span>
                <span v-if="selectedRows.length > 4" class="more-chip">+{{ selectedRows.length - 4 }}</span>
            </div>
            <div class="mode-tabs">
                <button v-for="opt in modeOptions" :key="opt.value" type="button" :class="{ active: batch.mode === opt.value }" @click="batch.mode = opt.value">{{ opt.label }}</button>
            </div>
            <div class="amount-row">
                <label for="batch-amount">统一调整数量</label>
                <el-input-number id="batch-amount" v-model="batch.amount" :min="batch.mode === 'set' ? 0 : 1" :max="999999" :step="1" step-strictly controls-position="right" />
                <span class="amount-unit">件</span>
            </div>
            <div class="batch-impact">
                <span>操作范围</span>
                <div class="impact-tags"><span v-for="wh in selectedWarehouses" :key="wh.id">{{ wh.name }} <b>{{ wh.count }}</b></span></div>
            </div>
            <div v-if="batchInvalidCount" class="dialog-note danger"><span>!</span>已选记录中有 {{ batchInvalidCount }} 条执行后将低于 0 件或没有变化，请调整方式或数量。</div>
            <div v-else class="dialog-note"><span>i</span>确认后逐条更新，整批共 {{ selectedRows.length }} 条审计日志。任何一条失败整批回滚。</div>
            <template #footer>
                <el-button @click="batch.visible = false">取消</el-button>
                <el-button type="primary" :loading="batch.saving" :disabled="!batchValid" @click="confirmBatch">确认批量调整</el-button>
            </template>
        </el-dialog>
    </div>
</template>

<script setup lang="ts">
import { computed, onActivated, onMounted, reactive, ref, watch } from 'vue'
import { ElMessage } from 'element-plus'
import PageHero from '/@/components/drone/PageHero.vue'
import ResetFiltersButton from '/@/components/drone/ResetFiltersButton.vue'
import { adjustStock, batchAdjustStock, getStockList } from '/@/api/drone'

const props = defineProps<{ kind: 'product' | 'part' }>()
const isProduct = computed(() => props.kind === 'product')
const subtitle = computed(() =>
    isProduct.value
        ? '三地成品仓实时余额 · 支持单条与批量调整，自动留痕'
        : '三地零部件仓实时余额 · 8种通用件三地库存，4种专用件仅深圳库存'
)

const state = reactive<any>({
    loading: true,
    profile: {},
    list: [],
    warehouseSummary: [],
    totalQuantity: 0,
    rowCount: 0,
})
const tableRef = ref()
const selectedRows = ref<any[]>([])
const filters = reactive({ keyword: '', warehouse: '', category: '', model: '', level: '' })
const pagination = reactive({ page: 1, size: 10 })
const modeOptions = [
    { value: 'add', label: '增加库存' },
    { value: 'sub', label: '减少库存' },
    { value: 'set', label: '设为指定值' },
]
const adjust = reactive<any>({ visible: false, saving: false, row: null, mode: 'add', amount: 1 })
const batch = reactive<any>({ visible: false, saving: false, mode: 'add', amount: 1 })

const warehouseOptions = computed(() => {
    const seen = new Map<string, any>()
    for (const row of state.list) {
        if (!seen.has(row.warehouse_id)) seen.set(row.warehouse_id, { warehouse_id: row.warehouse_id, warehouse_name: row.warehouse_name })
    }
    return [...seen.values()]
})
const categoryOptions = computed<string[]>(() => [...new Set<string>(state.list.map((r: any) => String(r.category_name)))])
const modelOptions = computed(() => {
    if (!isProduct.value) return []
    const seen = new Map<string, any>()
    for (const row of state.list) {
        if (!seen.has(String(row.product_id))) seen.set(String(row.product_id), { product_id: row.product_id, product_name: row.product_name })
    }
    return [...seen.values()]
})
const activeFilterCount = computed(() => [filters.keyword.trim(), filters.warehouse, filters.category, filters.model, filters.level].filter(Boolean).length)
const baseFilteredRows = computed(() => {
    const kw = filters.keyword.trim().toLowerCase()
    return state.list.filter((row: any) => {
        if (filters.warehouse && row.warehouse_id !== filters.warehouse) return false
        if (filters.category && row.category_name !== filters.category) return false
        if (isProduct.value && filters.model && String(row.product_id) !== filters.model) return false
        if (!kw) return true
        const text = [row.product_name, row.part_name, row.product_id, row.part_id, row.warehouse_id, row.warehouse_name, row.factory_name].join(' ').toLowerCase()
        return text.includes(kw)
    })
})
const levelCounts = computed(() => ({
    all: baseFilteredRows.value.length,
    ok: baseFilteredRows.value.filter((r: any) => r.quantity_level === 'ok').length,
    mid: baseFilteredRows.value.filter((r: any) => r.quantity_level === 'mid').length,
    low: baseFilteredRows.value.filter((r: any) => r.quantity_level === 'low').length,
}))
const filteredRows = computed(() => filters.level ? baseFilteredRows.value.filter((r: any) => r.quantity_level === filters.level) : baseFilteredRows.value)
const pagedRows = computed(() => {
    const start = (pagination.page - 1) * pagination.size
    return filteredRows.value.slice(start, start + pagination.size)
})
watch(() => [filters.keyword, filters.warehouse, filters.category, filters.model, filters.level], () => (pagination.page = 1))
watch(() => pagination.size, () => (pagination.page = 1))
function clearFilters() {
    filters.keyword = ''
    filters.warehouse = ''
    filters.category = ''
    filters.model = ''
    filters.level = ''
    pagination.page = 1
}

const adjustTitle = computed(() => (isProduct.value ? '调整成品库存' : '调整零件库存'))
const previewTarget = computed(() => {
    if (!adjust.row) return 0
    const old = Number(adjust.row.quantity)
    const amount = Number(adjust.amount || 0)
    return adjust.mode === 'add' ? old + amount : adjust.mode === 'sub' ? old - amount : amount
})
const previewNoChange = computed(() => adjust.row && previewTarget.value === Number(adjust.row.quantity))
const adjustValid = computed(() => {
    if (!adjust.row) return false
    if (adjust.mode === 'set') return adjust.amount >= 0 && !previewNoChange.value
    return adjust.amount > 0 && previewTarget.value >= 0 && !previewNoChange.value
})
const batchInvalidCount = computed(() => {
    const amount = Number(batch.amount || 0)
    return selectedRows.value.filter((row) => {
        const old = Number(row.quantity)
        const next = batch.mode === 'add' ? old + amount : batch.mode === 'sub' ? old - amount : amount
        return next < 0 || next === old
    }).length
})
const batchValid = computed(() => selectedRows.value.length > 0 && batch.amount >= 0 && (batch.mode === 'set' || batch.amount > 0) && batchInvalidCount.value === 0)
const selectedWarehouses = computed(() => {
    const map = new Map<string, any>()
    for (const row of selectedRows.value) {
        if (!map.has(row.warehouse_id)) map.set(row.warehouse_id, { id: row.warehouse_id, name: row.warehouse_name, count: 0 })
        map.get(row.warehouse_id).count++
    }
    return [...map.values()]
})

function factoryIndex(id: string) {
    return ({ 'SZ-F01': 0, 'EZ-F01': 1, 'XA-F01': 2 } as Record<string, number>)[id] ?? 0
}
function factoryCode(id: string) {
    return ({ 'SZ-F01': 'SZ', 'EZ-F01': 'EZ', 'XA-F01': 'XA' } as Record<string, string>)[id] || id.slice(0, 2)
}
function formatNumber(v: any) {
    return Number(v || 0).toLocaleString('en-US')
}
function formatMoney(v: any) {
    return Number(v || 0).toLocaleString('zh-CN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })
}
function percent(v: any, total: any) {
    const t = Number(total || 0)
    return t ? ((Number(v || 0) / t) * 100).toFixed(1) : '0.0'
}
function levelLabel(level: string) {
    return ({ low: '关注', mid: '适中', ok: '充足' } as Record<string, string>)[level] || ''
}

function onSelectionChange(rows: any[]) {
    selectedRows.value = rows
}
function onRowClick(row: any) {
    if (!state.profile.canWrite || !tableRef.value) return
    tableRef.value.toggleRowSelection(row, true)
}
async function load() {
    state.loading = true
    try {
        tableRef.value?.clearSelection()
        selectedRows.value = []
        const res = await getStockList(props.kind)
        const data = res.data
        state.profile = data.profile
        state.list = data.list.map((row: any) => ({
            ...row,
            rowKey: `${row.warehouse_id}|${isProduct.value ? row.product_id : row.part_id}`,
            itemId: isProduct.value ? row.product_id : row.part_id,
            shenzhenOnly: isProduct.value ? row.product_id === 1012 : [2005, 2008, 2011, 2012].includes(Number(row.part_id)),
        }))
        state.warehouseSummary = data.warehouseSummary
        state.totalQuantity = data.totalQuantity
        state.rowCount = data.rowCount
        if (pagination.page > 1 && pagedRows.value.length === 0) pagination.page = 1
    } finally {
        state.loading = false
    }
}
function openAdjust(row: any) {
    adjust.row = row
    adjust.mode = 'add'
    adjust.amount = 1
    adjust.saving = false
    adjust.visible = true
}
async function confirmAdjust() {
    if (!adjust.row || !adjustValid.value) return
    adjust.saving = true
    try {
        await adjustStock({
            type: props.kind,
            warehouse_id: adjust.row.warehouse_id,
            item_id: adjust.row.itemId,
            mode: adjust.mode,
            amount: adjust.amount,
        })
        adjust.visible = false
        await load()
    } catch (e) {
        // 全局 axios 拦截器已显示错误原因。
    } finally {
        adjust.saving = false
    }
}
function openBatch() {
    if (!selectedRows.value.length) return
    batch.mode = 'add'
    batch.amount = 1
    batch.saving = false
    batch.visible = true
}
async function confirmBatch() {
    if (!batchValid.value) return
    batch.saving = true
    try {
        await batchAdjustStock({
            type: props.kind,
            items: selectedRows.value.map((r) => ({ warehouse_id: r.warehouse_id, item_id: r.itemId })),
            mode: batch.mode,
            amount: batch.amount,
        })
        batch.visible = false
        selectedRows.value = []
        tableRef.value?.clearSelection()
        await load()
    } catch (e) {
        // 后端整批回滚并返回具体提示。
    } finally {
        batch.saving = false
    }
}

onMounted(load)
onActivated(() => {
    if (state.list.length) load()
})
</script>

<style scoped lang="scss">
.stock-page { color: #172033; }
.readonly-tip { display:flex; align-items:center; gap:8px; margin-top:14px; padding:10px 14px; border-radius:11px; color:#475569; background:#eef4fb; border:1px solid #deebf8; font-size:12px; line-height:1.6; }
.readonly-icon { display:inline-flex; align-items:center; justify-content:center; width:16px; height:16px; border-radius:50%; color:#fff; background:#64748b; font-family:Georgia,serif; font-size:11px; font-style:italic; flex:0 0 16px; }
.stock-overview { display:grid; grid-template-columns:1.06fr repeat(3,1fr); gap:14px; margin-top:16px; }
.overview-total { position:relative; overflow:hidden; display:flex; align-items:center; min-height:123px; padding:18px 20px; border-radius:16px; color:#fff; background:linear-gradient(124deg,#0b2545 0%,#123b68 100%); box-shadow:0 10px 22px rgba(15,39,76,.13); }
.overview-label { display:block; color:#9bd4ff; font-size:12px; letter-spacing:.4px; }
.overview-total strong { display:block; margin-top:2px; font-size:34px; font-weight:650; line-height:1.25; letter-spacing:-.2px; }
.overview-total strong small { margin-left:6px; font-family:var(--aero-font-sans); font-size:12px; font-weight:500; color:#b7d7f2; }
.overview-note { display:block; margin-top:4px; color:#9cc0de; font-size:11.5px; white-space:nowrap; }
.total-orbit { position:absolute; right:13px; top:50%; transform:translateY(-50%); width:70px; height:70px; color:#7dd3fc; display:flex; align-items:center; justify-content:center; }
.total-orbit .orbit-ring { position:absolute; inset:0; border:1px solid rgba(125,211,252,.17); border-radius:50%; box-shadow:0 0 0 8px rgba(125,211,252,.045); }
.total-orbit svg { width:43px; height:43px; position:relative; z-index:1; opacity:.8; }
.overview-warehouse { position:relative; overflow:hidden; display:flex; flex-direction:column; justify-content:center; min-height:123px; padding:16px 18px; border-radius:16px; background:#fff; border:1px solid #e8eef7; box-shadow:0 5px 18px rgba(15,23,42,.035); }
.wh-top { display:flex; align-items:center; justify-content:space-between; }
.wh-code { display:inline-block; padding:3px 7px; border-radius:6px; color:#1d4ed8; background:#eff6ff; font-family:var(--aero-font-numeric); font-size:11px; font-weight:600; letter-spacing:.3px; }
.wh-share { color:#7b8798; font-family:var(--aero-font-numeric); font-size:11.5px; }
.wh-name { margin-top:7px; color:#1e293b; font-size:14px; font-weight:600; display:flex; gap:6px; align-items:baseline; }
.wh-name small { color:#7b8798; font-size:11.5px; font-weight:400; }
.wh-bottom { display:flex; align-items:baseline; gap:7px; margin-top:2px; }
.wh-bottom strong { font-size:26px; line-height:1.25; font-weight:650; color:#0f172a; }
.wh-bottom span { color:#7b8798; font-size:11.5px; }
.wh-progress { position:absolute; left:0; bottom:0; width:100%; height:3px; background:#f1f5f9; }
.wh-progress i { display:block; height:100%; border-radius:0 3px 3px 0; background:#60a5fa; }
.wh-1 .wh-code { color:#0f766e; background:#ecfdf5; } .wh-1 .wh-progress i { background:#2dd4bf; } .wh-1 .wh-share { color:#7c9da5; }
.wh-2 .wh-code { color:#6d28d9; background:#f5f3ff; } .wh-2 .wh-progress i { background:#a78bfa; } .wh-2 .wh-share { color:#9f99b7; }
.stock-table-card { margin-top:16px; overflow:hidden; }
.table-top { display:flex; align-items:flex-start; justify-content:space-between; gap:16px; padding:20px 22px 13px; }
.table-heading-line { display:flex; align-items:center; gap:8px; flex-wrap:wrap; }
.table-top h2 { margin:0; font-size:17px; line-height:1.4; font-weight:700; color:#172033; }
.table-top p { margin:4px 0 0; color:#7b8798; font-size:12.5px; }
.stock-result-badge { display:inline-flex; align-items:center; gap:4px; padding:2px 7px; border-radius:4px; background:#eff6ff; color:#64748b; font-size:11px; line-height:1.5; white-space:nowrap; } .stock-result-badge b { font-family:var(--aero-font-numeric); font-size:12px; color:#2563eb; } .stock-result-badge em { margin-left:3px; padding-left:6px; border-left:1px solid #dbe8f8; font-style:normal; color:#6b7a8f; }
.table-actions { display:flex; align-items:center; gap:8px; padding-top:4px; }
.selected-hint { color:#64748b; font-size:12px; margin-right:4px; } .selected-hint b { color:#2563eb; font-family:var(--aero-font-numeric); }
.btn-svg { width:15px; height:15px; margin-right:5px; vertical-align:-2px; }
.icon-button { width:32px; height:32px; display:inline-flex; align-items:center; justify-content:center; border:1px solid #e2eaf3; border-radius:9px; background:#fff; color:#64748b; cursor:pointer; transition:all .18s; }
.icon-button:hover { color:#2563eb; border-color:#bfdbfe; background:#eff6ff; }
.icon-button svg { width:16px; height:16px; }
.stock-filter-row { display:flex; align-items:center; gap:7px; flex-wrap:nowrap; margin:0 22px 15px; padding:8px 10px; border:1px solid #e7edf4; border-radius:8px; background:#f8fafc; }
.stock-search { flex:1 1 180px; min-width:160px; max-width:none; }
.filter-select { flex:0 0 142px; width:142px; }
.stock-category { flex-basis:148px; width:148px; }
.stock-model { flex-basis:168px; width:168px; }
.stock-filter-row :deep(.el-input__wrapper), .stock-filter-row :deep(.el-select__wrapper) { min-height:30px; padding:0 8px; border-radius:5px; }
.stock-filter-row :deep(.el-input__inner), .stock-filter-row :deep(.el-select__placeholder) { font-size:12px; }
.stock-filter-row :deep(.filter-reset-btn) { height:30px; flex:0 0 auto; margin-left:2px; }
.level-tabs { display:inline-flex; align-items:center; gap:2px; height:30px; padding:2px; border:1px solid #e1e8f0; border-radius:6px; background:#eef3f8; }
.level-tabs button { display:inline-flex; align-items:center; gap:4px; height:24px; padding:0 8px; border:0; border-radius:4px; background:transparent; color:#64748b; font:inherit; font-size:11.5px; white-space:nowrap; cursor:pointer; transition:background-color .15s ease, color .15s ease, box-shadow .15s ease; }
.level-tabs button:hover { color:#1e4f95; background:rgba(255,255,255,.65); }
.level-tabs button.active { color:#1d4ed8; background:#fff; font-weight:600; box-shadow:0 1px 3px rgba(15,23,42,.1); }
.level-tabs em { min-width:15px; padding:1px 4px; border-radius:3px; background:rgba(148,163,184,.15); color:#64748b; font-family:var(--aero-font-numeric); font-size:10px; font-style:normal; font-weight:600; line-height:1.35; text-align:center; }
.level-tabs button.active em { background:#dbeafe; color:#2563eb; }
.level-dot { display:inline-block; width:5px; height:5px; border-radius:50%; background:#94a3b8; }
.level-dot.ok { background:#10b981; } .level-dot.mid { background:#f59e0b; } .level-dot.low { background:#ef4444; }
.input-icon { width:15px; height:15px; color:#94a3b8; vertical-align:middle; }
.stock-table { width:100%; }
.warehouse-cell,.item-cell { display:flex; align-items:center; gap:9px; }
.wh-dot { flex:0 0 30px; width:30px; height:30px; display:inline-flex; align-items:center; justify-content:center; border-radius:9px; background:#eff6ff; color:#2563eb; font-family:var(--aero-font-numeric); font-size:11px; font-weight:650; letter-spacing:.1px; }
.wh-dot.dot-1 { background:#ecfdf5; color:#0d9488; } .wh-dot.dot-2 { background:#f5f3ff; color:#7c3aed; }
.item-icon { flex:0 0 27px; width:27px; height:27px; display:inline-flex; align-items:center; justify-content:center; border-radius:8px; color:#64748b; background:#f8fafc; }
.item-icon svg { width:16px; height:16px; }
.item-icon.specialized { color:#b45309; background:#fff7ed; }
.cell-main { color:#1e293b; font-size:14px; font-weight:600; line-height:1.4; }
.cell-sub { margin-top:2px; color:#7b8798; font-size:11.5px; line-height:1.35; }
.soft-tag { display:inline-block; padding:3px 7px; border-radius:6px; color:#475569; background:#f1f5f9; font-size:11.5px; white-space:nowrap; }
.soft-tag.tag-industry { color:#0f766e; background:#ccfbf1; }
.price-text { color:#475569; font-size:13px; }
.qty-cell { display:flex; align-items:center; justify-content:flex-end; gap:4px; }
.qty-badge { width:14px; height:14px; display:inline-flex; align-items:center; justify-content:center; margin-right:2px; }
.qty-badge i { width:6px; height:6px; border-radius:50%; background:#22c55e; box-shadow:0 0 0 3px rgba(34,197,94,.1); }
.qty-cell strong { font-size:18px; font-weight:650; color:#1e293b; }
.qty-cell small { color:#7b8798; font-size:11.5px; margin-right:3px; }
.qty-cell em { font-style:normal; font-size:11px; padding:1px 5px; border-radius:4px; background:#ecfdf5; color:#059669; white-space:nowrap; }
.qty-mid .qty-badge i { background:#f59e0b; box-shadow:0 0 0 3px rgba(245,158,11,.1); } .qty-mid em { color:#d97706; background:#fffbeb; }
.qty-low .qty-badge i { background:#ef4444; box-shadow:0 0 0 3px rgba(239,68,68,.1); } .qty-low em { color:#dc2626; background:#fef2f2; } .qty-low strong { color:#dc2626; }
.adjust-link { display:inline-flex; align-items:center; gap:4px; padding:4px 2px; border:none; background:transparent; color:#2563eb; cursor:pointer; font-family:inherit; font-size:12.5px; font-weight:500; white-space:nowrap; }
.adjust-link:hover { color:#1d4ed8; text-decoration:underline; }
.adjust-link svg { width:14px; height:14px; }
.table-footer { display:flex; align-items:center; justify-content:space-between; gap:12px; padding:14px 22px 16px; color:#7b8798; font-size:12px; }
.adjust-context { display:flex; align-items:center; gap:11px; padding:12px 13px; margin-bottom:16px; border-radius:11px; background:#f8fafc; border:1px solid #eef2f7; }
.adjust-item-icon { width:36px; height:36px; flex:0 0 36px; display:inline-flex; align-items:center; justify-content:center; border-radius:10px; color:#2563eb; background:#eaf3ff; }
.adjust-item-icon svg { width:20px; height:20px; }
.adjust-context strong { display:block; color:#1e293b; font-size:14px; font-weight:600; line-height:1.45; } .adjust-context small { display:block; color:#7b8798; font-size:11.5px; margin-top:2px; }
.mode-tabs { display:flex; gap:4px; padding:4px; border-radius:10px; background:#f1f5f9; margin-bottom:16px; }
.mode-tabs button { flex:1; border:none; padding:8px 6px; border-radius:8px; background:transparent; color:#64748b; font-family:inherit; font-size:12px; cursor:pointer; transition:all .18s; }
.mode-tabs button.active { color:#1d4ed8; background:#fff; font-weight:600; box-shadow:0 2px 7px rgba(15,23,42,.08); }
.amount-row { display:flex; align-items:center; gap:10px; }
.amount-row label { flex:1; font-size:12px; color:#475569; }
.amount-row .el-input-number { width:145px; }
.amount-unit { color:#94a3b8; font-size:11px; }
.preview-line { display:flex; align-items:center; justify-content:space-between; gap:10px; margin-top:14px; padding:10px 12px; border-radius:10px; background:#f0f9ff; color:#64748b; font-size:11.5px; min-height:40px; }
.preview-line strong { font-family:var(--aero-font-numeric); color:#0b4f71; font-size:18px; font-weight:600; }
.preview-line strong i { font-style:normal; margin:0 4px; color:#38bdf8; font-weight:400; } .preview-line strong small { font-family:var(--aero-font-sans); font-size:11.5px; font-weight:400; color:#7b9eb4; }
.preview-line.danger { background:#fef2f2; } .preview-line strong.invalid-text { font-family:inherit; font-size:11.5px; font-weight:500; color:#dc2626; }
.dialog-note { display:flex; gap:6px; align-items:flex-start; margin-top:14px; padding:0 2px; color:#7b8798; font-size:11.5px; line-height:1.65; }
.dialog-note > span { flex:0 0 15px; width:15px; height:15px; display:inline-flex; align-items:center; justify-content:center; border-radius:50%; background:#e2e8f0; color:#64748b; font-family:Georgia,serif; font-size:10px; }
.dialog-note.danger { color:#b91c1c; } .dialog-note.danger > span { background:#fee2e2; color:#dc2626; font-family:var(--aero-font-numeric); font-weight:700; }
.batch-summary { display:flex; gap:11px; align-items:center; margin-bottom:11px; }
.batch-count { width:43px; height:43px; display:inline-flex; align-items:center; justify-content:center; border-radius:12px; background:#eff6ff; color:#2563eb; font-size:19px; font-weight:650; }
.batch-summary strong { display:block; font-size:14px; color:#1e293b; } .batch-summary small { display:block; font-size:11.5px; color:#7b8798; margin-top:2px; }
.selected-preview { display:flex; flex-wrap:wrap; gap:5px; margin-bottom:15px; }
.selected-chip { display:inline-flex; align-items:center; gap:4px; padding:4px 7px; border-radius:6px; background:#f8fafc; border:1px solid #edf2f7; color:#475569; font-size:11px; }
.selected-chip small { color:#7b8798; font-size:10px; } .more-chip { display:inline-flex; align-items:center; padding:4px 7px; border-radius:6px; background:#eff6ff; color:#2563eb; font-size:11px; font-family:var(--aero-font-numeric); }
.batch-impact { display:flex; align-items:center; justify-content:space-between; gap:10px; margin-top:14px; font-size:11.5px; color:#64748b; }
.impact-tags { display:flex; gap:5px; flex-wrap:wrap; justify-content:flex-end; }
.impact-tags span { padding:3px 7px; border-radius:6px; background:#f1f5f9; color:#475569; font-size:10px; } .impact-tags b { color:#2563eb; font-family:var(--aero-font-numeric); margin-left:2px; }
@media (max-width: 1360px) { .stock-filter-row { flex-wrap:wrap; } }
@media (max-width: 1180px) { .stock-overview { grid-template-columns:repeat(2,1fr); } }
@media (max-width: 760px) { .stock-overview { grid-template-columns:1fr; } .table-top { flex-direction:column; } .filter-select, .stock-category { flex:1 1 140px; width:auto; } .level-tabs { max-width:100%; overflow-x:auto; } .table-footer { flex-direction:column; align-items:flex-start; } }
</style>
