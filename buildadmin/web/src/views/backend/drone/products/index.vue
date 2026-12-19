<template>
    <div class="drone-page products-page" v-loading="state.loading">
        <PageHero kicker="FLEET ARCHIVE · PRODUCTS" title="整机档案" subtitle="12款在册整机 · 官方参考价、模拟BOM与生产定点">
            <span class="hero-chip"><i></i>共 {{ state.list.length }} 款整机</span>
            <span class="hero-chip">2 大类别</span>
            <span class="hero-chip">{{ state.list.reduce((sum: number, p: any) => sum + p.bom.length, 0) }} 条 BOM 关系</span>
        </PageHero>

        <div class="archive-toolbar">
            <div class="category-tabs">
                <button v-for="tab in tabs" :key="tab.value" type="button" :class="{ active: state.category === tab.value }" @click="state.category = tab.value">
                    {{ tab.label }}<span>{{ tab.count }}</span>
                </button>
            </div>
            <div class="archive-search">
                <svg viewBox="0 0 20 20" fill="none"><circle cx="8.8" cy="8.8" r="5.3" stroke="currentColor" stroke-width="1.5" /><path d="m13 13 3.3 3.3" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg>
                <input v-model="state.keyword" type="search" placeholder="搜索整机名称或产品号…" aria-label="搜索整机" />
                <button v-if="state.keyword" type="button" aria-label="清空搜索" @click="state.keyword = ''">×</button>
            </div>
            <ResetFiltersButton :disabled="activeFilterCount === 0" :count="activeFilterCount" @click="resetFilters" />
            <span class="result-count">显示 {{ filtered.length }} / {{ state.list.length }} 款</span>
        </div>

        <div v-if="filtered.length" class="product-grid">
            <article v-for="(p, index) in filtered" :key="p.productId" class="product-card" :class="{ industry: p.categoryId === 2, 'shenzhen-only': p.shenzhenOnly }">
                <div class="product-top">
                    <div class="product-code">
                        <span class="code-prefix">型号</span>
                        <strong class="mono-number">{{ p.productId }}</strong>
                    </div>
                    <div class="product-badges">
                        <span class="cat-tag" :class="{ industry: p.categoryId === 2 }">{{ p.categoryName }}</span>
                        <span v-if="p.shenzhenOnly" class="only-sz-tag">仅深圳生产</span>
                    </div>
                </div>
                <div class="product-identity">
                    <div class="product-symbol" :class="symbolClass(index)">
                        <svg viewBox="0 0 88 66" fill="none" aria-hidden="true">
                            <ellipse cx="44" cy="34" rx="34" ry="11" stroke="currentColor" stroke-opacity=".18" stroke-dasharray="2 4" />
                            <g transform="rotate(-9 44 34)">
                                <path d="M17 30c10-4 16 0 22 5l5-5 5 5c6-5 12-9 22-5l1 3c-10-2-16 2-22 7l-2 5H42l-2-5c-6-5-12-9-22-7l-1-3Z" fill="currentColor" fill-opacity=".13" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round" />
                                <path d="M40 32.5 44 27l4 5.5" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round" />
                                <circle cx="44" cy="36" r="3.6" stroke="currentColor" stroke-width="1.5" />
                                <path d="M10 27h18M60 27h18M38 21v-5M50 21v-5" stroke="currentColor" stroke-opacity=".55" stroke-width="1.6" stroke-linecap="round" />
                                <circle cx="10" cy="27" r="2.5" fill="currentColor" fill-opacity=".7" /><circle cx="78" cy="27" r="2.5" fill="currentColor" fill-opacity=".7" />
                            </g>
                        </svg>
                    </div>
                    <div class="product-title">
                        <h3>{{ p.productName }}</h3>
                        <span>DJI 官方型号 · {{ p.categoryId === 2 ? '行业应用' : '消费级航拍' }}</span>
                    </div>
                </div>
                <div class="product-price">
                    <div><small>官网参考价</small><strong class="mono-number"><em>¥</em>{{ formatNumber(p.price) }}</strong></div>
                    <span class="price-note">人民币含税参考</span>
                </div>
                <div class="product-meta">
                    <div class="meta-block"><span>BOM 组成</span><strong class="mono-number">{{ p.bomKinds }}<small>种</small></strong></div>
                    <div class="meta-block"><span>单机用量</span><strong class="mono-number">{{ p.bomPieces }}<small>件</small></strong></div>
                    <div class="meta-block"><span>模拟毛利率</span><strong class="mono-number">{{ p.grossMargin.toFixed(1) }}<small>%</small></strong></div>
                </div>
                <div class="product-bottom">
                    <div class="production-places">
                        <span class="place-label">生产布局</span>
                        <span v-for="place in p.productionPlaces" :key="place.workshopId" class="place-badge" :class="place.factoryId === 'SZ-F01' ? 'p-sz' : place.factoryId === 'EZ-F01' ? 'p-ez' : 'p-xa'">{{ place.short }}</span>
                    </div>
                    <button type="button" class="bom-btn" @click="openBom(p)">查看 BOM <span>→</span></button>
                </div>
            </article>
        </div>
        <div v-else class="drone-surface empty-state">
            <span class="empty-mark">∅</span>
            <h3>没有匹配的整机型号</h3>
            <p>试试更换类别，或清空搜索关键词。</p>
            <el-button size="small" @click="resetFilters">重置筛选</el-button>
        </div>

        <div class="archive-footnote">
            <span><i></i> 官网参考价为2026-12-18核对口径；BOM、重量、模拟成本为课程设计数据，不代表真实产品结构。</span>
            <span>主数据只读 · 需变更由超级管理员维护</span>
        </div>

        <el-drawer v-model="bom.visible" size="580px" :with-header="false" direction="rtl">
            <div v-if="bom.product" class="bom-drawer">
                <header class="bom-head">
                    <div class="bom-head-top">
                        <span class="bom-kicker">BILL OF MATERIALS · BOM</span>
                        <button type="button" class="drawer-close" aria-label="关闭BOM详情" @click="bom.visible = false">×</button>
                    </div>
                    <div class="bom-title-row">
                        <div class="bom-icon"><svg viewBox="0 0 88 66" fill="none"><path d="M17 30c10-4 16 0 22 5l5-5 5 5c6-5 12-9 22-5l1 3c-10-2-16 2-22 7l-2 5H42l-2-5c-6-5-12-9-22-7l-1-3Z" fill="currentColor" fill-opacity=".13" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round" /><circle cx="44" cy="36" r="3.6" stroke="currentColor" stroke-width="1.5" /></svg></div>
                        <div><h2>{{ bom.product.productName }}</h2><p>产品号 {{ bom.product.productId }} · {{ bom.product.categoryName }} · 共 {{ bom.product.bomKinds }} 种 / {{ bom.product.bomPieces }} 件</p></div>
                    </div>
                    <div class="bom-stats">
                        <div><span>模拟物料成本</span><strong class="mono-number">¥{{ formatMoney(bom.product.bomCost) }}</strong></div>
                        <div><span>官网参考价</span><strong class="mono-number">¥{{ formatNumber(bom.product.price) }}</strong></div>
                        <div><span>模拟毛利率</span><strong class="mono-number teal">{{ bom.product.grossMargin.toFixed(1) }}%</strong></div>
                    </div>
                </header>
                <div class="bom-path">
                    <span>整机定点</span>
                    <template v-for="place in bom.product.productionPlaces" :key="place.workshopId"><em>{{ place.factoryName }} · {{ place.workshopId }}</em></template>
                    <span v-if="bom.product.shenzhenOnly" class="exclusive-note">该型号仅深圳生产</span>
                </div>
                <div class="bom-list-head"><span>组成零件</span><span>单件用量</span><span>模拟成本小计</span></div>
                <div class="bom-list">
                    <div v-for="item in bom.product.bom" :key="item.part_id" class="bom-row">
                        <span class="bom-part-icon" :class="{ special: [2005, 2008, 2011, 2012].includes(Number(item.part_id)) }"><svg viewBox="0 0 24 24" fill="none"><path d="m12 3 8.2 4.7v8.6L12 21l-8.2-4.7V7.7L12 3Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round" /><circle cx="12" cy="12" r="3" stroke="currentColor" stroke-width="1.5" /></svg></span>
                        <div class="bom-part-info"><strong>{{ item.part_name }}</strong><small>#{{ item.part_id }} · {{ item.category_name }}</small></div>
                        <span class="bom-qty">× {{ item.quantity }}</span>
                        <span class="bom-cost mono-number">¥{{ formatMoney(item.line_cost) }}</span>
                    </div>
                </div>
                <footer class="bom-foot">
                    <span>BOM 为简化一层教学结构，模拟成本不含研发、人工、制造、渠道等费用。</span>
                    <button type="button" class="bom-close-btn" @click="bom.visible = false">关闭详情</button>
                </footer>
            </div>
        </el-drawer>
    </div>
</template>

<script setup lang="ts">
import { computed, onMounted, reactive } from 'vue'
import PageHero from '/@/components/drone/PageHero.vue'
import ResetFiltersButton from '/@/components/drone/ResetFiltersButton.vue'
import { getProductCatalog } from '/@/api/drone'

const state = reactive<any>({ loading: true, list: [], keyword: '', category: 'all' })
const bom = reactive<any>({ visible: false, product: null })
const tabs = computed(() => [
    { label: '全部整机', value: 'all', count: state.list.length },
    { label: '消费级无人机', value: '1', count: state.list.filter((p: any) => Number(p.categoryId) === 1).length },
    { label: '行业级无人机', value: '2', count: state.list.filter((p: any) => Number(p.categoryId) === 2).length },
])
const filtered = computed(() => {
    const kw = state.keyword.trim().toLowerCase()
    return state.list.filter((p: any) => {
        if (state.category !== 'all' && String(p.categoryId) !== state.category) return false
        if (!kw) return true
        return p.productName.toLowerCase().includes(kw) || String(p.productId).includes(kw)
    })
})
const activeFilterCount = computed(() => (state.keyword.trim() ? 1 : 0) + (state.category !== 'all' ? 1 : 0))
function formatNumber(value: any) {
    return Number(value || 0).toLocaleString('zh-CN', { maximumFractionDigits: 0 })
}
function formatMoney(value: any) {
    return Number(value || 0).toLocaleString('zh-CN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })
}
function resetFilters() {
    state.keyword = ''
    state.category = 'all'
}
function symbolClass(index: any) {
    return `symbol-${Number(index) % 4}`
}
function openBom(product: any) {
    bom.product = product
    bom.visible = true
}
async function load() {
    state.loading = true
    try {
        const res = await getProductCatalog()
        state.list = res.data.list
    } finally {
        state.loading = false
    }
}
onMounted(load)
</script>

<style scoped lang="scss">
.products-page { color: #172033; }
.archive-toolbar { display:flex; align-items:center; gap:14px; margin-top:16px; margin-bottom:14px; }
.category-tabs { display:flex; align-items:center; gap:4px; padding:4px; border-radius:11px; background:#e9eff8; }
.category-tabs button { display:inline-flex; align-items:center; gap:6px; padding:7px 13px; border:none; border-radius:8px; background:transparent; color:#64748b; font-family:inherit; font-size:12px; cursor:pointer; white-space:nowrap; transition:all .18s; }
.category-tabs button span { min-width:16px; padding:1px 5px; border-radius:10px; background:rgba(100,116,139,.12); color:#64748b; font-family:var(--aero-font-numeric); font-size:10px; text-align:center; }
.category-tabs button.active { background:#fff; color:#1d4ed8; font-weight:600; box-shadow:0 2px 8px rgba(15,23,42,.08); }
.category-tabs button.active span { color:#2563eb; background:#e8f1ff; }
.archive-search { display:flex; align-items:center; gap:7px; width:246px; height:34px; padding:0 10px; border:1px solid #dfe7f1; border-radius:9px; background:#fff; color:#94a3b8; }
.archive-search svg { width:15px; height:15px; flex:0 0 15px; }
.archive-search input { flex:1; min-width:0; height:100%; border:0; outline:none; background:transparent; color:#334155; font-family:inherit; font-size:12px; }
.archive-search input::placeholder { color:#a0aec0; }
.archive-search button { border:0; background:none; color:#94a3b8; cursor:pointer; font-size:17px; line-height:1; padding:0 1px; }
.result-count { margin-left:auto; color:#94a3b8; font-size:11px; white-space:nowrap; }
.product-grid { display:grid; grid-template-columns:repeat(3,minmax(0,1fr)); gap:15px; }
.product-card { position:relative; overflow:hidden; display:flex; flex-direction:column; min-height:294px; padding:17px 18px 14px; border:1px solid #e8eef7; border-radius:17px; background:#fff; box-shadow:0 5px 18px rgba(15,23,42,.035); transition:transform .2s ease,box-shadow .2s ease,border-color .2s ease; }
.product-card:hover { transform:translateY(-3px); box-shadow:0 13px 28px rgba(15,39,76,.09); border-color:#d6e4f5; }
.product-card::before { content:''; position:absolute; left:0; top:19px; width:3px; height:24px; border-radius:0 3px 3px 0; background:#60a5fa; }
.product-card.industry::before { background:#2dd4bf; }
.product-card.industry { background:linear-gradient(145deg,#f8fffd 0%,#ffffff 48%); }
.product-card.shenzhen-only::before { background:#f59e0b; }
.product-top { display:flex; align-items:center; justify-content:space-between; gap:8px; }
.product-code { display:flex; align-items:center; gap:5px; color:#94a3b8; font-size:9.5px; letter-spacing:.4px; }
.product-code strong { font-size:12px; font-weight:600; color:#475569; letter-spacing:.6px; }
.code-prefix { font-size:9.5px; }
.product-badges { display:flex; gap:4px; align-items:center; flex-wrap:wrap; justify-content:flex-end; }
.cat-tag,.only-sz-tag { display:inline-block; padding:2px 6px; border-radius:5px; font-size:9.5px; line-height:1.55; white-space:nowrap; }
.cat-tag { color:#2563eb; background:#eff6ff; } .cat-tag.industry { color:#0f766e; background:#ccfbf1; }
.only-sz-tag { color:#b45309; background:#fff7ed; }
.product-identity { display:flex; align-items:center; gap:11px; margin-top:10px; }
.product-symbol { flex:0 0 69px; width:69px; height:51px; display:inline-flex; align-items:center; justify-content:center; border-radius:12px; color:#2563eb; background:linear-gradient(135deg,#eff6ff,#dbeafe); }
.product-symbol.symbol-1 { color:#7c3aed; background:linear-gradient(135deg,#f5f3ff,#ede9fe); }
.product-symbol.symbol-2 { color:#0d9488; background:linear-gradient(135deg,#ecfdf5,#d1fae5); }
.product-symbol.symbol-3 { color:#0891b2; background:linear-gradient(135deg,#ecfeff,#cffafe); }
.product-symbol svg { width:64px; height:49px; }
.product-title { min-width:0; }
.product-title h3 { margin:0; font-size:16.5px; line-height:1.35; font-weight:650; color:#172033; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
.product-title span { display:block; margin-top:3px; font-size:10px; color:#94a3b8; white-space:nowrap; }
.product-price { display:flex; align-items:flex-end; justify-content:space-between; margin-top:13px; padding-bottom:11px; border-bottom:1px solid #f1f5f9; }
.product-price small { display:block; color:#94a3b8; font-size:9.5px; }
.product-price strong { display:block; margin-top:1px; font-family:var(--aero-font-numeric); font-size:22px; font-weight:600; color:#0f172a; line-height:1.2; letter-spacing:.1px; }
.product-price strong em { font-family:Georgia,serif; font-style:normal; font-size:14px; color:#64748b; margin-right:2px; font-weight:400; }
.price-note { margin-bottom:4px; color:#b0bdcb; font-size:9.5px; }
.product-meta { display:grid; grid-template-columns:repeat(3,1fr); gap:0; padding:11px 0 10px; }
.meta-block { padding-left:10px; border-left:1px solid #eef2f7; } .meta-block:first-child { padding-left:0; border-left:0; }
.meta-block span { display:block; color:#94a3b8; font-size:10px; white-space:nowrap; }
.meta-block strong { display:block; margin-top:3px; color:#334155; font-family:var(--aero-font-numeric); font-size:16px; font-weight:600; line-height:1.2; }
.meta-block strong small { margin-left:2px; font-family:var(--aero-font-sans); font-weight:400; font-size:9px; color:#94a3b8; }
.product-bottom { display:flex; align-items:center; justify-content:space-between; gap:8px; margin-top:auto; padding-top:8px; border-top:1px dashed #e9eef5; }
.production-places { display:flex; align-items:center; gap:4px; }
.place-label { margin-right:2px; color:#94a3b8; font-size:9.5px; }
.place-badge { display:inline-flex; align-items:center; justify-content:center; width:24px; height:19px; border-radius:5px; font-family:var(--aero-font-numeric); font-size:9px; font-weight:600; letter-spacing:.3px; }
.p-sz { color:#1d4ed8; background:#eff6ff; } .p-ez { color:#0f766e; background:#ecfdf5; } .p-xa { color:#7c3aed; background:#f5f3ff; }
.bom-btn { padding:0; border:none; background:none; color:#2563eb; font-family:inherit; font-size:11px; font-weight:500; cursor:pointer; white-space:nowrap; }
.bom-btn span { margin-left:4px; }
.bom-btn:hover { color:#1d4ed8; }
.empty-state { padding:48px; text-align:center; } .empty-mark { display:inline-flex; align-items:center; justify-content:center; width:42px; height:42px; border-radius:12px; background:#f1f5f9; color:#94a3b8; font-size:20px; } .empty-state h3 { margin:12px 0 4px; font-size:15px; } .empty-state p { margin:0 0 14px; color:#94a3b8; font-size:12px; }
.archive-footnote { display:flex; justify-content:space-between; gap:20px; padding:15px 4px 0; color:#94a3b8; font-size:10.5px; line-height:1.6; }
.archive-footnote i { display:inline-block; width:5px; height:5px; border-radius:50%; background:#94a3b8; margin-right:4px; vertical-align:1px; }
.bom-drawer { height:100%; display:flex; flex-direction:column; }
.bom-head { padding:24px 26px 17px; color:#fff; background:radial-gradient(circle at 90% 0%,rgba(56,189,248,.26),transparent 40%),linear-gradient(125deg,#0b1b33,#123c69); }
.bom-head-top { display:flex; justify-content:space-between; align-items:center; }
.bom-kicker { color:#7dd3fc; font-family:var(--aero-font-numeric); font-size:10px; letter-spacing:1.5px; font-weight:600; }
.drawer-close { border:0; background:rgba(255,255,255,.1); width:26px; height:26px; border-radius:8px; color:#dbeafe; font-size:19px; cursor:pointer; line-height:1; }
.bom-title-row { display:flex; align-items:center; gap:13px; margin-top:16px; }
.bom-icon { width:62px; height:49px; border-radius:12px; display:flex; align-items:center; justify-content:center; color:#bae6fd; background:rgba(125,211,252,.12); border:1px solid rgba(125,211,252,.15); }
.bom-icon svg { width:58px; height:43px; }
.bom-title-row h2 { margin:0; font-size:22px; line-height:1.3; font-weight:650; } .bom-title-row p { margin:3px 0 0; color:#a9c9e4; font-size:11px; }
.bom-stats { display:grid; grid-template-columns:repeat(3,1fr); margin-top:18px; padding-top:14px; border-top:1px solid rgba(147,197,253,.16); }
.bom-stats span { display:block; color:#92b4d3; font-size:10.5px; }
.bom-stats strong { display:block; margin-top:3px; color:#f0f9ff; font-family:var(--aero-font-numeric); font-size:18px; font-weight:600; } .bom-stats strong.teal { color:#5eead4; }
.bom-path { display:flex; align-items:center; gap:6px; padding:13px 26px; background:#f8fafc; border-bottom:1px solid #eef2f7; color:#94a3b8; font-size:10.5px; flex-wrap:wrap; }
.bom-path em { font-style:normal; color:#475569; background:#fff; border:1px solid #e2eaf3; border-radius:5px; padding:2px 7px; }
.bom-path .exclusive-note { margin-left:auto; color:#b45309; background:#fff7ed; border-radius:5px; padding:2px 6px; font-size:9.5px; }
.bom-list-head,.bom-row { display:grid; grid-template-columns:32px minmax(0,1fr) 70px 96px; align-items:center; column-gap:8px; }
.bom-list-head { padding:16px 26px 8px; color:#94a3b8; font-size:10px; }
.bom-list-head span:first-child { grid-column:1 / 3; } .bom-list-head span:nth-child(2) { grid-column:3; text-align:right; } .bom-list-head span:nth-child(3) { grid-column:4; text-align:right; }
.bom-list { padding:0 26px; flex:1; overflow:auto; }
.bom-row { padding:10px 0; border-bottom:1px solid #f1f5f9; }
.bom-part-icon { width:28px; height:28px; display:inline-flex; align-items:center; justify-content:center; border-radius:8px; background:#f8fafc; color:#64748b; }
.bom-part-icon svg { width:16px; height:16px; } .bom-part-icon.special { color:#c26a1b; background:#fff7ed; }
.bom-part-info strong { display:block; color:#334155; font-size:12px; font-weight:600; line-height:1.4; } .bom-part-info small { display:block; margin-top:2px; color:#94a3b8; font-size:9.5px; }
.bom-qty { text-align:right; color:#475569; font-family:var(--aero-font-numeric); font-size:13px; } .bom-cost { text-align:right; color:#1e293b; font-size:12px; }
.bom-foot { padding:16px 26px 22px; border-top:1px solid #eef2f7; color:#94a3b8; font-size:10.5px; line-height:1.6; }
.bom-close-btn { display:block; margin-top:12px; padding:7px 15px; border:1px solid #dbe6f2; border-radius:8px; background:#fff; color:#475569; cursor:pointer; font-family:inherit; font-size:11px; }
@media(max-width:1180px){ .product-grid{grid-template-columns:repeat(2,minmax(0,1fr));} }
@media(max-width:760px){ .archive-toolbar{flex-wrap:wrap;} .result-count{margin-left:0;} .product-grid{grid-template-columns:1fr;} .archive-footnote{flex-direction:column;gap:4px;} }
</style>
