<template>
    <div class="drone-page parts-page" v-loading="state.loading">
        <PageHero kicker="COMPONENT LIBRARY · PARTS" title="零件档案" subtitle="12种零件 · 8种通用件三地齐备，4种系列专用件仅深圳制造与备货">
            <span class="hero-chip"><i></i>8 种通用零件</span>
            <span class="hero-chip">4 种深圳专用件</span>
        </PageHero>

        <section class="part-metrics">
            <div class="part-metric"><span class="metric-icon blue"><svg viewBox="0 0 24 24" fill="none"><path d="m12 2.8 8.3 4.8v8.8L12 21.2l-8.3-4.8V7.6L12 2.8Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" /><circle cx="12" cy="12" r="3.1" stroke="currentColor" stroke-width="1.6" /></svg></span><div><small>零件种类</small><strong class="mono-number">{{ state.list.length }}<em>种</em></strong></div><i>覆盖7个类别</i></div>
            <div class="part-metric"><span class="metric-icon teal"><svg viewBox="0 0 24 24" fill="none"><path d="M4.5 12.5 12 5l7.5 7.5M6.5 10.8 12 5.3l5.5 5.5M12 5v14" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" /><circle cx="12" cy="19" r="2" stroke="currentColor" stroke-width="1.6" /></svg></span><div><small>通用零件</small><strong class="mono-number">{{ commonCount }}<em>种</em></strong></div><i>三地均制造 · 均有库存</i></div>
            <div class="part-metric"><span class="metric-icon amber"><svg viewBox="0 0 24 24" fill="none"><path d="m12 2.8 8.3 4.8v8.8L12 21.2l-8.3-4.8V7.6L12 2.8Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" /><path d="m8.8 12 2.1 2.1 4.3-4.5" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" /></svg></span><div><small>深圳专用零件</small><strong class="mono-number">{{ specialList.length }}<em>种</em></strong></div><i>仅 SZ-102 制造 · 仅 SZ-WH02 库存</i></div>
            <div class="part-metric"><span class="metric-icon violet"><svg viewBox="0 0 24 24" fill="none"><path d="M5 7.5 12 4l7 3.5v5c0 4-3 6.3-7 7.8-4-1.5-7-3.8-7-7.8v-5Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" /><path d="M8.5 11.2h7M12 8v6.4" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg></span><div><small>零件库存合计</small><strong class="mono-number">{{ formatNumber(totalPartStock) }}<em>件</em></strong></div><i>28 条仓库零件余额</i></div>
        </section>

        <section class="drone-surface parts-table-card">
            <header class="parts-head">
                <div><h2>零件主数据清单</h2><p>按用途与制造范围管理零件主数据；专用零件强调深圳专属制造与备货</p></div>
                <div class="parts-tabs">
                    <button v-for="tab in scopeTabs" :key="tab.value" type="button" :class="{ active: state.scope === tab.value }" @click="state.scope = tab.value">{{ tab.label }}<span>{{ tab.count }}</span></button>
                </div>
                <el-select v-model="state.category" clearable placeholder="全部类别" class="category-select">
                    <el-option v-for="cat in categoryOptions" :key="cat.id" :label="cat.name" :value="cat.id" />
                </el-select>
                <div class="part-search">
                    <svg viewBox="0 0 20 20" fill="none"><circle cx="8.8" cy="8.8" r="5.3" stroke="currentColor" stroke-width="1.5" /><path d="m13 13 3.3 3.3" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg>
                    <input v-model="state.keyword" type="search" placeholder="搜索零件名称/编号…" aria-label="搜索零件" />
                </div>
                <ResetFiltersButton :disabled="activeFilterCount === 0" :count="activeFilterCount" @click="clearFilters" />
            </header>
            <el-table :data="filtered" :row-class-name="rowClass" class="part-table" :empty-text="'没有符合条件的零件'">
                <template #empty>
                    <div class="filter-empty"><strong>没有匹配的零件</strong><span>试试其他关键词、制造范围或类别。</span><br /><button type="button" @click="clearFilters">清除筛选</button></div>
                </template>
                <el-table-column label="零件" min-width="225">
                    <template #default="{ row }">
                        <div class="part-cell">
                            <span class="part-thumb" :class="{ special: row.shenzhenOnly }">
                                <svg viewBox="0 0 24 24" fill="none"><path d="m12 3 8.2 4.7v8.6L12 21l-8.2-4.7V7.7L12 3Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round" /><circle cx="12" cy="12" r="3.2" stroke="currentColor" stroke-width="1.5" /></svg>
                            </span>
                            <div><div class="part-name">{{ row.partName }}<span v-if="row.shenzhenOnly" class="special-pill">深圳专用</span></div><div class="part-sub">PART #{{ row.partId }} · {{ row.categoryName }}</div></div>
                        </div>
                    </template>
                </el-table-column>
                <el-table-column label="重量" width="82" align="right"><template #default="{ row }"><span class="mono-number weight-value">{{ row.weight.toFixed(0) }}<small> g</small></span></template></el-table-column>
                <el-table-column label="模拟成本" width="106" align="right"><template #default="{ row }"><span class="mono-number cost-value">¥{{ formatMoney(row.price) }}</span></template></el-table-column>
                <el-table-column label="适用整机" min-width="184">
                    <template #default="{ row }">
                        <div class="usage-cell"><strong class="mono-number">{{ row.usageCount }}<small>款</small></strong><span :title="row.usedByModels.map((m: any) => m.productName).join('、')">{{ row.usedByModels.map((m: any) => m.productName.replace('DJI ', '')).join('、') }}</span></div>
                    </template>
                </el-table-column>
                <el-table-column label="制造布局" min-width="132">
                    <template #default="{ row }">
                        <div class="factory-pills"><span v-for="m in row.makers" :key="m.factoryId" class="factory-pill" :class="'pill-' + m.factoryId.slice(0,2).toLowerCase()">{{ m.factoryId.slice(0,2) }}</span><small v-if="row.shenzhenOnly">仅深圳</small><small v-else>三地均造</small></div>
                    </template>
                </el-table-column>
                <el-table-column label="库存合计" width="112" align="right"><template #default="{ row }"><span class="mono-number stock-sum">{{ formatNumber(row.stockQuantity) }}<small> 件</small></span></template></el-table-column>
                <el-table-column label="" width="95" align="right"><template #default="{ row }"><button type="button" class="detail-btn" @click="openDetail(row)">详情 <span>→</span></button></template></el-table-column>
            </el-table>
            <footer class="parts-foot"><span>筛选结果 {{ filtered.length }} 种零件</span><span>重量、内部成本为模拟数据 · 通用件用于全部 12 款机型，专用件仅用于对应系列</span></footer>
        </section>

        <div class="parts-legend">
            <span><i class="legend-dot blue"></i>通用件：三地零部件车间均可制造，三地零部件仓均有库存</span>
            <span><i class="legend-dot amber"></i>系列专用件：仅深圳 SZ-102 制造，仅 SZ-WH02 有库存，其他工厂不制造也不备货</span>
        </div>

        <el-drawer v-model="detail.visible" size="500px" :with-header="false">
            <div v-if="detail.part" class="part-drawer">
                <header class="part-drawer-head">
                    <div class="drawer-top"><span class="bom-kicker">COMPONENT PROFILE · PART #{{ detail.part.partId }}</span><button type="button" class="drawer-close" aria-label="关闭零件详情" @click="detail.visible = false">×</button></div>
                    <div class="drawer-title"><span class="part-thumb large" :class="{ special: detail.part.shenzhenOnly }"><svg viewBox="0 0 24 24" fill="none"><path d="m12 3 8.2 4.7v8.6L12 21l-8.2-4.7V7.7L12 3Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round" /><circle cx="12" cy="12" r="3.2" stroke="currentColor" stroke-width="1.5" /></svg></span><div><h2>{{ detail.part.partName }}</h2><p>{{ detail.part.categoryName }}{{ detail.part.shenzhenOnly ? ' · 深圳专用零件' : ' · 通用零件' }}</p></div></div>
                </header>
                <div class="drawer-stat-row"><div><small>单件重量</small><strong>{{ detail.part.weight.toFixed(0) }} <em>g</em></strong></div><div><small>模拟成本</small><strong>¥{{ formatMoney(detail.part.price) }}</strong></div><div><small>适用整机</small><strong>{{ detail.part.usageCount }} <em>款</em></strong></div><div><small>库存合计</small><strong>{{ formatNumber(detail.part.stockQuantity) }} <em>件</em></strong></div></div>
                <section class="drawer-section"><h4>制造布局 <small>{{ detail.part.shenzhenOnly ? '仅深圳制造' : '三地均具备制造能力' }}</small></h4><div class="maker-list"><div v-for="m in detail.part.makers" :key="m.workshopId" class="maker-row"><span class="factory-pill" :class="'pill-' + m.factoryId.slice(0,2).toLowerCase()">{{ m.factoryId.slice(0,2) }}</span><div><strong>{{ m.factoryName }}</strong><small>综合零部件车间 · {{ m.workshopId }}</small></div><em>制造</em></div></div></section>
                <section class="drawer-section"><h4>仓库库存 <small>当前余额，单位件</small></h4><div class="maker-list"><div v-for="s in detail.part.stocks" :key="s.warehouseId" class="maker-row"><span class="factory-pill" :class="'pill-' + s.factoryId.slice(0,2).toLowerCase()">{{ s.factoryId.slice(0,2) }}</span><div><strong>{{ s.warehouseName }}</strong><small>{{ s.warehouseId }} · {{ s.warehouseName }}</small></div><em class="stock-em">{{ s.quantity }}</em></div></div></section>
                <section class="drawer-section"><h4>用于哪些整机 <small>单件装配用量</small></h4><div class="model-chips"><span v-for="m in detail.part.usedByModels" :key="m.productId">{{ m.productName }}<small>× {{ m.quantity }}</small></span></div></section>
                <div class="drawer-foot-note">零件主数据只读；库存数量请在“零件库存”中由管理员手工或批量调整。</div>
            </div>
        </el-drawer>
    </div>
</template>

<script setup lang="ts">
import { computed, onMounted, reactive } from 'vue'
import PageHero from '/@/components/drone/PageHero.vue'
import ResetFiltersButton from '/@/components/drone/ResetFiltersButton.vue'
import { getPartCatalog } from '/@/api/drone'

const state = reactive<any>({ loading: true, list: [], scope: 'all', category: '', keyword: '' })
const detail = reactive<any>({ visible: false, part: null })
const commonCount = computed(() => state.list.filter((p: any) => !p.shenzhenOnly).length)
const specialList = computed(() => state.list.filter((p: any) => p.shenzhenOnly))
const totalPartStock = computed(() => state.list.reduce((sum: number, p: any) => sum + Number(p.stockQuantity), 0))
const scopeTabs = computed(() => [
    { label: '全部零件', value: 'all', count: state.list.length },
    { label: '通用零件', value: 'common', count: commonCount.value },
    { label: '深圳专用件', value: 'special', count: specialList.value.length },
])
const categoryOptions = computed(() => {
    const map = new Map<number, string>()
    state.list.forEach((p: any) => map.set(Number(p.categoryId), p.categoryName))
    return [...map.entries()].sort((a, b) => a[0] - b[0]).map(([id, name]) => ({ id, name }))
})
const filtered = computed(() => {
    const kw = state.keyword.trim().toLowerCase()
    return state.list.filter((p: any) => {
        if (state.scope === 'common' && p.shenzhenOnly) return false
        if (state.scope === 'special' && !p.shenzhenOnly) return false
        if (state.category && Number(p.categoryId) !== Number(state.category)) return false
        if (!kw) return true
        return p.partName.toLowerCase().includes(kw) || String(p.partId).includes(kw) || p.categoryName.includes(kw)
    })
})
const activeFilterCount = computed(() => (state.keyword.trim() ? 1 : 0) + (state.scope !== 'all' ? 1 : 0) + (state.category ? 1 : 0))
function clearFilters() {
    state.keyword = ''
    state.scope = 'all'
    state.category = ''
}
function formatNumber(value: any) {
    return Number(value || 0).toLocaleString('zh-CN')
}
function formatMoney(value: any) {
    return Number(value || 0).toLocaleString('zh-CN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })
}
function rowClass({ row }: any) { return row.shenzhenOnly ? 'special-row' : '' }
function openDetail(row: any) { detail.part = row; detail.visible = true }
async function load() {
    state.loading = true
    try {
        const res = await getPartCatalog()
        state.list = res.data.list
    } finally {
        state.loading = false
    }
}
onMounted(load)
</script>

<style scoped lang="scss">
.parts-page { color:#172033; }
.part-metrics { display:grid; grid-template-columns:repeat(4,minmax(0,1fr)); gap:14px; margin-top:16px; }
.part-metric { position:relative; display:flex; align-items:center; gap:11px; flex-wrap:wrap; min-height:88px; padding:14px 16px; border-radius:16px; background:#fff; border:1px solid #e8eef7; box-shadow:0 5px 18px rgba(15,23,42,.035); }
.metric-icon { width:37px; height:37px; flex:0 0 37px; display:inline-flex; align-items:center; justify-content:center; border-radius:11px; }
.metric-icon svg { width:21px; height:21px; }
.metric-icon.blue { background:#eff6ff; color:#2563eb; } .metric-icon.teal { background:#ecfdf5; color:#0d9488; } .metric-icon.amber { background:#fff7ed; color:#d97706; } .metric-icon.violet { background:#f5f3ff; color:#7c3aed; }
.part-metric div { display:flex; flex-direction:column; } .part-metric small { color:#94a3b8; font-size:10.5px; line-height:1.35; } .part-metric strong { color:#0f172a; font-family:var(--aero-font-numeric); font-size:24px; font-weight:600; line-height:1.3; } .part-metric strong em { margin-left:2px; font-family:var(--aero-font-sans); font-size:10px; font-weight:400; color:#94a3b8; }
.part-metric > i { flex:1 0 100%; order:3; font-style:normal; font-size:10px; color:#94a3b8; padding-left:48px; margin-top:-6px; }
.parts-table-card { margin-top:16px; overflow:hidden; }
.parts-head { display:flex; align-items:center; gap:14px; padding:19px 22px 14px; flex-wrap:wrap; }
.parts-head > div:first-child { margin-right:auto; } .parts-head h2 { margin:0; font-size:16px; line-height:1.4; font-weight:650; } .parts-head p { margin:4px 0 0; font-size:11px; color:#94a3b8; }
.parts-tabs { display:flex; gap:3px; padding:3px; border-radius:9px; background:#f1f5f9; }
.parts-tabs button { display:inline-flex; align-items:center; gap:5px; border:0; padding:5px 9px; border-radius:7px; background:transparent; color:#64748b; cursor:pointer; font-family:inherit; font-size:11px; white-space:nowrap; } .parts-tabs button span { min-width:15px; padding:1px 4px; border-radius:8px; background:rgba(100,116,139,.12); font-family:var(--aero-font-numeric); font-size:9.5px; text-align:center; } .parts-tabs button.active { background:#fff; color:#1d4ed8; font-weight:600; box-shadow:0 2px 7px rgba(15,23,42,.08); } .parts-tabs button.active span { color:#2563eb; background:#e8f1ff; }
.category-select { width:128px; }
.part-search { display:flex; align-items:center; gap:6px; width:194px; height:32px; padding:0 9px; border:1px solid #dfe7f1; border-radius:9px; color:#94a3b8; } .part-search svg { width:15px; height:15px; flex:0 0 15px; } .part-search input { flex:1; min-width:0; border:0; outline:none; background:transparent; font-family:inherit; font-size:11px; color:#334155; } .part-search input::placeholder { color:#9aabba; }
.part-table { width:100%; }
.part-cell { display:flex; align-items:center; gap:9px; }
.part-thumb { width:30px; height:30px; flex:0 0 30px; display:inline-flex; align-items:center; justify-content:center; border-radius:9px; background:#f1f5f9; color:#64748b; } .part-thumb svg { width:17px; height:17px; } .part-thumb.special { color:#c26a1b; background:#fff7ed; }
.part-name { display:flex; align-items:center; gap:6px; color:#1e293b; font-size:12.5px; font-weight:600; line-height:1.4; }
.special-pill { padding:1px 5px; border-radius:4px; font-size:9px; font-weight:400; color:#c26a1b; background:#fff7ed; }
.part-sub { margin-top:2px; color:#94a3b8; font-size:9.5px; letter-spacing:.1px; }
.weight-value, .stock-sum { color:#475569; font-size:12.5px; } .weight-value small,.stock-sum small { font-family:var(--aero-font-sans); font-size:9.5px; color:#94a3b8; } .cost-value { color:#1e293b; font-size:12px; }
.usage-cell { display:flex; align-items:center; gap:7px; min-width:0; } .usage-cell strong { flex:0 0 auto; padding:2px 5px; border-radius:5px; background:#eff6ff; color:#2563eb; font-size:12px; font-weight:600; } .usage-cell strong small { font-family:var(--aero-font-sans); font-size:9px; font-weight:400; margin-left:1px; } .usage-cell > span { color:#64748b; font-size:10.5px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; max-width:120px; }
.factory-pills { display:flex; align-items:center; gap:3px; } .factory-pill { display:inline-flex; align-items:center; justify-content:center; width:25px; height:20px; border-radius:5px; font-family:var(--aero-font-numeric); font-size:9px; font-weight:600; letter-spacing:.2px; } .pill-sz { background:#eff6ff; color:#1d4ed8; } .pill-ez { background:#ecfdf5; color:#0f766e; } .pill-xa { background:#f5f3ff; color:#7c3aed; } .factory-pills small { margin-left:3px; color:#94a3b8; font-size:9px; white-space:nowrap; }
.detail-btn { border:0; background:none; padding:0; color:#2563eb; font-family:inherit; font-size:11px; font-weight:500; cursor:pointer; white-space:nowrap; } .detail-btn span { margin-left:3px; } .detail-btn:hover { color:#1d4ed8; text-decoration:underline; }
.parts-foot { display:flex; justify-content:space-between; gap:12px; padding:13px 22px 16px; color:#94a3b8; font-size:10.5px; border-top:1px solid #f1f5f9; }
.parts-legend { display:flex; flex-wrap:wrap; gap:16px; padding:13px 4px 0; color:#7c8ca1; font-size:10.5px; } .legend-dot { display:inline-block; width:6px; height:6px; border-radius:50%; margin-right:5px; } .legend-dot.blue { background:#3b82f6; } .legend-dot.amber { background:#f59e0b; }
.part-drawer { min-height:100%; display:flex; flex-direction:column; }
.part-drawer-head { margin:-24px -20px 0; padding:23px 26px 20px; color:#fff; background:radial-gradient(circle at 88% 0%,rgba(45,212,191,.25),transparent 38%),linear-gradient(125deg,#0b1b33,#123c69); }
.drawer-top { display:flex; justify-content:space-between; align-items:center; } .bom-kicker { color:#7dd3fc; font-family:var(--aero-font-numeric); font-size:10px; letter-spacing:1.3px; font-weight:600; } .drawer-close { width:26px; height:26px; border:0; border-radius:8px; background:rgba(255,255,255,.1); color:#dbeafe; font-size:19px; line-height:1; cursor:pointer; }
.drawer-title { display:flex; align-items:center; gap:12px; margin-top:15px; } .drawer-title .part-thumb.large { width:48px; height:48px; flex-basis:48px; color:#bae6fd; background:rgba(125,211,252,.12); } .drawer-title .part-thumb.large svg { width:27px; height:27px; } .drawer-title .part-thumb.special { color:#fcd34d; background:rgba(251,191,36,.13); } .drawer-title h2 { margin:0; font-size:22px; font-weight:650; } .drawer-title p { margin:4px 0 0; color:#a9c9e4; font-size:11px; }
.drawer-stat-row { display:grid; grid-template-columns:repeat(4,1fr); gap:0; margin:0 -20px; padding:17px 26px; background:#f8fafc; border-bottom:1px solid #e8eef7; } .drawer-stat-row div { padding-left:13px; border-left:1px solid #e2eaf3; } .drawer-stat-row div:first-child { padding-left:0; border-left:0; } .drawer-stat-row small { display:block; color:#94a3b8; font-size:10px; } .drawer-stat-row strong { display:block; margin-top:5px; font-family:var(--aero-font-numeric); font-size:18px; color:#1e293b; font-weight:600; } .drawer-stat-row strong em { font-family:var(--aero-font-sans); font-size:9px; font-style:normal; font-weight:400; color:#94a3b8; }
.drawer-section { padding:19px 4px 0; } .drawer-section h4 { margin:0 0 10px; display:flex; align-items:center; gap:7px; font-size:12.5px; font-weight:650; color:#1e293b; } .drawer-section h4 small { font-weight:400; font-size:10px; color:#94a3b8; }
.maker-list { display:flex; flex-direction:column; gap:7px; } .maker-row { display:flex; align-items:center; gap:9px; padding:9px 11px; border:1px solid #eef2f7; border-radius:10px; background:#fff; } .maker-row div { flex:1; display:flex; flex-direction:column; gap:2px; } .maker-row strong { font-size:11.5px; color:#334155; font-weight:600; } .maker-row small { font-size:10px; color:#94a3b8; } .maker-row > em { font-style:normal; font-size:10px; color:#059669; background:#ecfdf5; padding:2px 6px; border-radius:5px; } .maker-row > em.stock-em { color:#1e293b; background:#f1f5f9; font-family:var(--aero-font-numeric); font-size:12px; }
.model-chips { display:flex; flex-wrap:wrap; gap:6px; } .model-chips span { display:inline-flex; align-items:center; gap:5px; padding:5px 8px; border:1px solid #e8eef7; border-radius:7px; background:#fff; font-size:10.5px; color:#475569; } .model-chips small { font-family:var(--aero-font-numeric); color:#2563eb; font-size:10px; }
.drawer-foot-note { margin-top:20px; padding:11px 13px; border-radius:10px; background:#f8fafc; color:#94a3b8; font-size:10.5px; line-height:1.6; }
:deep(.el-table__row.special-row) { --el-table-tr-bg-color: #fffdf9; }
@media(max-width:1180px){ .part-metrics{grid-template-columns:repeat(2,1fr);} }
@media(max-width:760px){ .part-metrics{grid-template-columns:1fr;} .parts-head{align-items:flex-start;} .parts-foot{flex-direction:column;} }
</style>
