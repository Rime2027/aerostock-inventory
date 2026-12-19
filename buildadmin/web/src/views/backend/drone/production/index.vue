<template>
    <div class="drone-page production-page" v-loading="state.loading">
        <PageHero kicker="PRODUCTION FOOTPRINT · CAPABILITY MAP" title="生产布局" subtitle="整机定点与零件制造范围，一眼看清三地工厂能造什么">
            <span class="hero-chip"><i></i>整机 {{ state.products.length }} 款</span>
            <span class="hero-chip">零件 {{ state.parts.length }} 种</span>
            <span class="hero-chip">三座工厂</span>
        </PageHero>

        <section class="factory-overview">
            <article v-for="(f, i) in factoryCards" :key="f.id" class="factory-tile" :class="'tile-' + i">
                <div class="tile-top"><span class="tile-code">{{ f.code }}</span><span class="tile-role">{{ i === 0 ? '总部智造基地' : '区域协同制造基地' }}</span></div>
                <div class="tile-name">{{ f.name }}<small>{{ f.workshopLabel }}</small></div>
                <div class="tile-numbers"><div><span>可产整机</span><strong class="mono-number">{{ f.productCount }}<em>款</em></strong></div><div><span>可造零件</span><strong class="mono-number">{{ f.partCount }}<em>种</em></strong></div></div>
                <div class="tile-bar"><i :style="{ width: (f.productCount / 12) * 100 + '%' }"></i></div>
                <p>{{ i === 0 ? '全部12款整机 + 全部12种零件；独家承担Avata、Mavic、Matrice专用件。' : `7款通用消费机 + 8种通用零件；不生产也不备货深圳系列专用件。` }}</p>
            </article>
        </section>

        <section class="drone-surface matrix-card">
            <header class="matrix-head">
                <div class="matrix-heading">
                    <span class="matrix-index mono-number">01</span>
                    <div><h2>整机定点矩阵</h2><p>workshop_product · 26条有效定点 · 1款机型可被多个总装车间生产</p></div>
                </div>
                <div class="matrix-legend"><span><i class="dot-available"></i>具备总装能力</span><span><i class="dot-none"></i>未定点</span></div>
            </header>
            <div class="matrix-scroll">
                <div class="matrix-grid product-matrix">
                    <div class="matrix-row matrix-header-row">
                        <div class="first-col">整机型号 <small>12 款</small></div>
                        <div v-for="(f, i) in factoryCards" :key="f.id" class="col-head" :class="'head-' + i"><span class="head-code">{{ f.code }}</span><div><strong>{{ f.name }}</strong><small>{{ f.productWorkshop }}</small></div></div>
                    </div>
                    <div v-for="(p, idx) in state.products" :key="p.productId" class="matrix-row matrix-data-row" :class="{ 'industry-row': p.categoryId === 2, 'exclusive-row': p.shenzhenOnly }">
                        <div class="first-col product-name-cell"><span class="row-no mono-number">{{ rankLabel(idx) }}</span><div><strong>{{ p.productName }}</strong><small>{{ p.productId }} · {{ p.categoryId === 2 ? '行业级' : '消费级' }}{{ p.shenzhenOnly ? ' · 仅深圳' : '' }}</small></div></div>
                        <div v-for="f in factoryCards" :key="f.id" class="matrix-cell" :class="{ available: hasProduct(p, f.id) }">
                            <template v-if="hasProduct(p, f.id)"><span class="available-mark"><svg viewBox="0 0 18 18" fill="none"><path d="m4.5 9.2 2.9 2.9 6.2-6.1" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" /></svg></span><span class="cell-text">总装<small>{{ p.productionPlaces.find((pl: any) => pl.factoryId === f.id)?.workshopId }}</small></span></template>
                            <span v-else class="not-available">—</span>
                        </div>
                    </div>
                </div>
            </div>
            <footer class="matrix-foot"><span><i class="rule-dot blue"></i>深圳定点：ALL 12 款</span><span><i class="rule-dot teal"></i>鄂州、西安定点：各 7 款通用消费机</span><span><i class="rule-dot amber"></i>仅在深圳生产：Avata 360 / Avata 2 / Mavic 3 Pro / Mavic 4 Pro / Matrice 5T</span></footer>
        </section>

        <section class="drone-surface matrix-card parts-matrix-card">
            <header class="matrix-head">
                <div class="matrix-heading">
                    <span class="matrix-index mono-number">02</span>
                    <div><h2>零件制造与库存覆盖</h2><p>workshop_part · 28条制造关系 · 库存仓库集合与本厂制造集合完全一致</p></div>
                </div>
                <div class="matrix-legend"><span><i class="dot-available"></i>本厂可制造 / 有库存</span><span><i class="dot-special"></i>深圳专用件</span></div>
            </header>
            <div class="matrix-scroll">
                <div class="matrix-grid part-matrix">
                    <div class="matrix-row matrix-header-row">
                        <div class="first-col">零件名称 <small>12 种</small></div>
                        <div v-for="(f, i) in factoryCards" :key="f.id" class="col-head" :class="'head-' + i"><span class="head-code">{{ f.code }}</span><div><strong>{{ f.name }}</strong><small>{{ f.partWorkshop }} · {{ f.partCount }}种</small></div></div>
                    </div>
                    <div v-for="(pt, idx) in state.parts" :key="pt.partId" class="matrix-row matrix-data-row" :class="{ 'special-part-row': pt.shenzhenOnly }">
                        <div class="first-col product-name-cell"><span class="row-no mono-number">{{ rankLabel(idx) }}</span><div><strong>{{ pt.partName }}<em v-if="pt.shenzhenOnly">专用件</em></strong><small>#{{ pt.partId }} · {{ pt.categoryName }} · 用于 {{ pt.usageCount }} 款整机</small></div></div>
                        <div v-for="f in factoryCards" :key="f.id" class="matrix-cell" :class="{ available: hasPart(pt, f.id), 'special-cell': pt.shenzhenOnly && hasPart(pt, f.id) }">
                            <template v-if="hasPart(pt, f.id)"><span class="available-mark"><svg viewBox="0 0 18 18" fill="none"><path d="m4.5 9.2 2.9 2.9 6.2-6.1" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" /></svg></span><span class="cell-text">制造 · 备货<small>{{ stockOf(pt, f.id) }} 件</small></span></template>
                            <span v-else class="not-available">—</span>
                        </div>
                    </div>
                </div>
            </div>
            <footer class="matrix-foot"><span><i class="rule-dot teal"></i>8种通用零件：三地均可制造、三地均有库存</span><span><i class="rule-dot amber"></i>4种专用件仅在深圳 SZ-102 制造，仅 SZ-WH02 库存</span></footer>
        </section>

        <section class="logic-strip">
            <div class="logic-title"><span class="logic-icon">✦</span><div><strong>配套逻辑校验</strong><small>数据库约束 + 审计校验双重保障</small></div></div>
            <div class="logic-item"><span class="logic-num mono-number">01</span><p><b>整机 → 零件</b>每个总装车间生产机型的每种BOM零件，都能在本厂制造。<small>审计 S09 · 违规 0 条</small></p></div>
            <div class="logic-item"><span class="logic-num mono-number">02</span><p><b>零件 → 整机</b>每个零部件车间制造的零件，均被本厂至少一款机型使用。<small>审计 S10 · 违规 0 条</small></p></div>
            <div class="logic-item"><span class="logic-num mono-number">03</span><p><b>库存 → 制造</b>每厂零部件仓的库存品种集合，恰好等于该厂制造品种集合。<small>审计 S11 · 28条库存一致</small></p></div>
        </section>
        <div class="production-foot">生产范围来自 workshop_product；零件范围来自 workshop_part；库存来自 part_stock。静态范围不代表排产计划。</div>
    </div>
</template>

<script setup lang="ts">
import { computed, onMounted, reactive } from 'vue'
import PageHero from '/@/components/drone/PageHero.vue'
import { getPartCatalog, getProductCatalog } from '/@/api/drone'

const state = reactive<any>({ loading: true, products: [], parts: [] })
const meta = [
    { id: 'SZ-F01', code: 'SZ', name: '深圳工厂', workshopLabel: 'SZ-101 总装 / SZ-102 零部件', productWorkshop: 'SZ-101 总装车间', partWorkshop: 'SZ-102' },
    { id: 'EZ-F01', code: 'EZ', name: '鄂州工厂', workshopLabel: 'EZ-201 总装 / EZ-202 零部件', productWorkshop: 'EZ-201 总装车间', partWorkshop: 'EZ-202' },
    { id: 'XA-F01', code: 'XA', name: '西安工厂', workshopLabel: 'XA-301 总装 / XA-302 零部件', productWorkshop: 'XA-301 总装车间', partWorkshop: 'XA-302' },
]
const factoryCards = computed(() => meta.map((f) => ({
    ...f,
    productCount: state.products.filter((p: any) => hasProduct(p, f.id)).length,
    partCount: state.parts.filter((p: any) => hasPart(p, f.id)).length,
})))
function hasProduct(product: any, factoryId: string) {
    return product.productionPlaces.some((place: any) => place.factoryId === factoryId)
}
function hasPart(part: any, factoryId: string) {
    return part.makers.some((m: any) => m.factoryId === factoryId)
}
function stockOf(part: any, factoryId: string) {
    return part.stocks.find((s: any) => s.factoryId === factoryId)?.quantity ?? 0
}
function rankLabel(index: any) {
    return String(Number(index) + 1).padStart(2, '0')
}
async function load() {
    state.loading = true
    try {
        const [products, parts] = await Promise.all([getProductCatalog(), getPartCatalog()])
        state.products = products.data.list
        state.parts = parts.data.list
    } finally {
        state.loading = false
    }
}
onMounted(load)
</script>

<style scoped lang="scss">
.production-page { color:#172033; }
.factory-overview { display:grid; grid-template-columns:repeat(3,minmax(0,1fr)); gap:15px; margin-top:16px; }
.factory-tile { position:relative; overflow:hidden; padding:17px 19px 15px; border-radius:17px; background:#fff; border:1px solid #e8eef7; box-shadow:0 5px 18px rgba(15,23,42,.035); }
.factory-tile::after { content:''; position:absolute; width:110px; height:110px; border-radius:50%; right:-55px; top:-55px; background:#ecf5ff; }
.tile-1::after { background:#e7fbf5; } .tile-2::after { background:#f2edff; }
.tile-top { display:flex; justify-content:space-between; align-items:center; position:relative; z-index:1; }
.tile-code { display:inline-flex; align-items:center; justify-content:center; width:34px; height:26px; border-radius:8px; color:#1d4ed8; background:#eff6ff; font-family:var(--aero-font-numeric); font-size:11px; font-weight:600; letter-spacing:.5px; } .tile-1 .tile-code { color:#0f766e; background:#ecfdf5; } .tile-2 .tile-code { color:#7c3aed; background:#f5f3ff; }
.tile-role { color:#94a3b8; font-size:10px; }
.tile-name { margin-top:9px; font-size:16px; font-weight:650; color:#172033; } .tile-name small { display:block; margin-top:3px; font-size:10px; font-weight:400; color:#94a3b8; }
.tile-numbers { display:flex; gap:24px; margin-top:12px; } .tile-numbers span { display:block; color:#94a3b8; font-size:10px; } .tile-numbers strong { display:block; font-family:var(--aero-font-numeric); font-size:24px; font-weight:600; color:#1e293b; line-height:1.3; } .tile-numbers em { font-family:var(--aero-font-sans); font-size:9px; color:#94a3b8; font-weight:400; font-style:normal; margin-left:2px; }
.tile-bar { height:4px; border-radius:5px; background:#eef3f9; margin-top:10px; overflow:hidden; } .tile-bar i { display:block; height:100%; border-radius:inherit; background:linear-gradient(90deg,#60a5fa,#2563eb); } .tile-1 .tile-bar i { background:linear-gradient(90deg,#5eead4,#0d9488); } .tile-2 .tile-bar i { background:linear-gradient(90deg,#c4b5fd,#7c3aed); }
.factory-tile p { margin:10px 0 0; color:#7d8fa4; font-size:10.5px; line-height:1.65; }
.matrix-card { margin-top:16px; overflow:hidden; }
.matrix-head { display:flex; align-items:center; justify-content:space-between; gap:12px; padding:19px 22px 15px; flex-wrap:wrap; }
.matrix-heading { display:flex; align-items:center; gap:11px; } .matrix-index { display:inline-flex; align-items:center; justify-content:center; width:34px; height:34px; border-radius:10px; color:#2563eb; background:#eff6ff; font-size:13px; font-weight:650; }
.matrix-heading h2 { margin:0; font-size:16px; line-height:1.4; font-weight:650; } .matrix-heading p { margin:3px 0 0; color:#94a3b8; font-size:10.5px; }
.matrix-legend { display:flex; align-items:center; gap:14px; color:#7c8ca1; font-size:10.5px; white-space:nowrap; } .matrix-legend i { display:inline-block; width:7px; height:7px; border-radius:50%; margin-right:4px; } .dot-available { background:#22c55e; } .dot-none { background:#cbd5e1; } .dot-special { background:#f59e0b; }
.matrix-scroll { overflow-x:auto; padding:0 22px; }
.matrix-grid { min-width:700px; }
.matrix-row { display:grid; grid-template-columns:minmax(235px,1.18fr) repeat(3,minmax(140px,1fr)); column-gap:8px; align-items:center; }
.matrix-header-row { background:#f8fafc; border-radius:10px; padding:8px 10px; margin:0 -10px 4px; color:#94a3b8; font-size:10px; }
.first-col { display:flex; align-items:center; gap:6px; } .first-col small { margin-left:3px; color:#a6b4c6; font-size:9.5px; }
.col-head { display:flex; align-items:center; gap:7px; } .head-code { display:inline-flex; align-items:center; justify-content:center; width:29px; height:22px; border-radius:6px; background:#eff6ff; color:#2563eb; font-family:var(--aero-font-numeric); font-size:9px; font-weight:600; } .col-head strong { display:block; color:#475569; font-size:11px; font-weight:600; line-height:1.2; } .col-head small { display:block; color:#94a3b8; font-size:9px; margin-top:2px; }
.head-1 .head-code { color:#0f766e; background:#ecfdf5; } .head-2 .head-code { color:#7c3aed; background:#f5f3ff; }
.matrix-data-row { padding:8px 0; border-top:1px solid #f1f5f9; min-height:45px; }
.product-name-cell { min-width:0; } .row-no { width:22px; color:#a8b6c9; font-size:11px; font-weight:500; } .product-name-cell div { min-width:0; } .product-name-cell strong { display:block; color:#334155; font-size:12px; font-weight:600; line-height:1.4; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; } .product-name-cell small { display:block; margin-top:2px; color:#94a3b8; font-size:9.5px; }
.product-name-cell em { margin-left:5px; padding:1px 4px; border-radius:4px; background:#fff7ed; color:#c26a1b; font-style:normal; font-size:8.5px; font-weight:400; }
.exclusive-row .product-name-cell strong { color:#172033; }
.industry-row { background:#f8fffd; border-radius:8px; border-top-color:transparent; padding-left:7px; margin-left:-7px; }
.industry-row .product-name-cell strong { color:#0f766e; }
.matrix-cell { display:flex; align-items:center; justify-content:center; gap:5px; min-height:30px; color:#b8c6d7; font-size:14px; } .matrix-cell.available { color:#2563eb; }
.available-mark { display:inline-flex; align-items:center; justify-content:center; width:20px; height:20px; border-radius:50%; background:#eff6ff; } .available-mark svg { width:14px; height:14px; }
.cell-text { display:flex; flex-direction:column; color:#2563eb; font-size:10.5px; line-height:1.25; white-space:nowrap; } .cell-text small { color:#89a6cb; font-size:8.5px; font-family:var(--aero-font-numeric); }
.not-available { color:#d6dfe9; font-size:14px; }
.parts-matrix-card .available { color:#0d9488; } .parts-matrix-card .available-mark { background:#ecfdf5; } .parts-matrix-card .cell-text { color:#0b7a72; } .parts-matrix-card .cell-text small { color:#82b7b1; }
.special-part-row { background:#fffdf9; border-radius:8px; margin-left:-7px; padding-left:7px; border-top-color:transparent; } .special-part-row + .matrix-data-row { border-top-color:transparent; }
.special-part-row .available { color:#d97706; } .special-part-row .available-mark { background:#fff7ed; } .special-part-row .cell-text { color:#b45309; } .special-part-row .cell-text small { color:#c6a16e; }
.special-part-row .product-name-cell strong { color:#7c4a16; }
.matrix-foot { display:flex; align-items:center; gap:20px; flex-wrap:wrap; padding:13px 22px 15px; border-top:1px solid #f1f5f9; color:#7c8ca1; font-size:10.5px; line-height:1.6; } .rule-dot { display:inline-block; width:6px; height:6px; border-radius:50%; margin-right:4px; } .rule-dot.blue { background:#3b82f6; } .rule-dot.teal { background:#14b8a6; } .rule-dot.amber { background:#f59e0b; }
.logic-strip { display:flex; align-items:center; gap:22px; margin-top:16px; padding:16px 20px; border-radius:16px; background:#fff; border:1px solid #e8eef7; flex-wrap:wrap; }
.logic-title { display:flex; align-items:center; gap:8px; padding-right:5px; } .logic-icon { width:31px; height:31px; display:inline-flex; align-items:center; justify-content:center; border-radius:9px; background:#eff6ff; color:#2563eb; font-size:15px; } .logic-title strong { display:block; font-size:12px; color:#1e293b; } .logic-title small { display:block; margin-top:2px; color:#94a3b8; font-size:9.5px; }
.logic-item { display:flex; gap:8px; flex:1; min-width:200px; } .logic-num { font-family:var(--aero-font-numeric); font-size:10px; color:#94a3b8; padding-top:2px; } .logic-item p { margin:0; color:#64748b; font-size:10.5px; line-height:1.65; } .logic-item p b { color:#334155; font-weight:600; margin-right:3px; } .logic-item p small { display:block; color:#94a3b8; font-size:9.5px; }
.production-foot { padding:14px 4px 0; color:#94a3b8; font-size:10.5px; }
@media(max-width:1000px){ .factory-overview{grid-template-columns:1fr;} }
</style>
