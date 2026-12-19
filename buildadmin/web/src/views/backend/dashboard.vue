<template>
    <div class="drone-page drone-dashboard" v-loading="state.loading">
        <section class="hero-card">
            <div class="hero-grid" aria-hidden="true"></div>
            <div class="hero-orb hero-orb-a" aria-hidden="true"></div>
            <div class="hero-orb hero-orb-b" aria-hidden="true"></div>
            <div class="hero-copy">
                <div class="eyebrow"><span class="eyebrow-dot"></span> AEROSTOCK · INVENTORY COMMAND</div>
                <h1>{{ greeting }}，{{ profile?.username || adminInfo.nickname || '管理员' }}</h1>
                <p>三地工厂，十二款整机，十二种零件。把每一次库存变动，都看在眼里。</p>
                <div class="hero-actions">
                    <button class="hero-btn primary" type="button" @click="go('/admin/drone/stockProduct')">
                        <span>查看库存</span>
                        <span class="btn-arrow">→</span>
                    </button>
                    <button v-if="canViewLogs" class="hero-btn ghost" type="button" @click="go('/admin/drone/logs')">
                        <span>审计动态</span>
                    </button>
                </div>
            </div>
            <div class="hero-visual" aria-hidden="true">
                <div class="radar radar-1"></div>
                <div class="radar radar-2"></div>
                <div class="radar radar-3"></div>
                <div class="radar-line radar-line-a"></div>
                <div class="radar-line radar-line-b"></div>
                <svg class="drone-art" viewBox="0 0 460 230" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <defs>
                        <linearGradient id="droneBody" x1="115" y1="88" x2="350" y2="160" gradientUnits="userSpaceOnUse">
                            <stop stop-color="#E0F2FE" />
                            <stop offset="1" stop-color="#7DD3FC" />
                        </linearGradient>
                        <linearGradient id="droneGlow" x1="80" y1="60" x2="390" y2="200" gradientUnits="userSpaceOnUse">
                            <stop stop-color="#38BDF8" stop-opacity=".65" />
                            <stop offset="1" stop-color="#818CF8" stop-opacity=".15" />
                        </linearGradient>
                    </defs>
                    <ellipse cx="232" cy="132" rx="170" ry="60" fill="url(#droneGlow)" opacity=".22" />
                    <g opacity=".28" stroke="#7DD3FC" stroke-width="1.2">
                        <ellipse cx="232" cy="132" rx="186" ry="67" />
                        <ellipse cx="232" cy="132" rx="128" ry="45" />
                        <path d="M46 132H418M232 65V199" stroke-dasharray="3 9" />
                    </g>
                    <g transform="rotate(-8 232 132)">
                        <path d="M115 112C155 100 185 112 210 124L232 115L254 124C279 112 309 100 349 112L354 121C312 113 282 124 258 138L247 151H217L206 138C182 124 152 113 110 121L115 112Z" fill="url(#droneBody)" />
                        <path d="M209 123L232 105L255 123L248 129L232 119L216 129L209 123Z" fill="#BAE6FD" />
                        <rect x="222" y="132" width="20" height="17" rx="8" fill="#0B1B33" stroke="#7DD3FC" stroke-width="1.5" />
                        <circle cx="232" cy="140.5" r="4.5" fill="#38BDF8" />
                        <path d="M188 127C176 144 174 158 192 164M276 127C288 144 290 158 272 164" stroke="#7DD3FC" stroke-width="3" stroke-linecap="round" />
                        <g stroke="#E0F2FE" stroke-width="3" stroke-linecap="round">
                            <path d="M86 108H146M318 108H378" />
                            <path d="M84 115H102M124 115H148M314 115H338M360 115H380" />
                        </g>
                        <g fill="#38BDF8">
                            <circle cx="84" cy="111.5" r="4" />
                            <circle cx="147" cy="111.5" r="4" />
                            <circle cx="316" cy="111.5" r="4" />
                            <circle cx="380" cy="111.5" r="4" />
                        </g>
                        <circle cx="232" cy="140.5" r="20" fill="none" stroke="#7DD3FC" stroke-opacity=".18" />
                    </g>
                    <g fill="#7DD3FC" opacity=".6">
                        <circle cx="393" cy="155" r="3" />
                        <circle cx="69" cy="86" r="2.5" />
                        <circle cx="358" cy="186" r="2" />
                    </g>
                </svg>
                <div class="orbit-tag tag-a"><span></span>3 地工厂</div>
                <div class="orbit-tag tag-b"><span></span>实时库存</div>
            </div>
            <div class="hero-role" :class="'role-' + (profile?.role || 'viewer')">
                <span class="role-dot"></span>{{ profile?.roleLabel || '读取中…' }}
            </div>
        </section>

        <section class="kpi-grid" :class="{ 'without-audit': !canViewLogs }" aria-label="核心指标">
            <article class="kpi-card kpi-blue">
                <div class="kpi-top">
                    <span class="kpi-label">成品总库存</span>
                    <span class="kpi-icon">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M12 3 3.8 7.5v9L12 21l8.2-4.5v-9L12 3Z" stroke="currentColor" stroke-width="1.6" /><path d="m3.8 7.5 8.2 4.6 8.2-4.6M12 12.1V21" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" /></svg>
                    </span>
                </div>
                <div class="kpi-value">{{ formatNumber(metrics.productQuantity) }}<small>件</small></div>
                <div class="kpi-foot"><span class="trend-dot"></span>{{ metrics.productStockRows || 0 }} 条库存余额<span class="sep">·</span>3 个成品仓</div>
                <svg class="kpi-wave" viewBox="0 0 220 54" preserveAspectRatio="none" aria-hidden="true"><path d="M0 42C25 38 31 20 54 28S88 46 109 31s33-21 52-16 35 19 59 6" fill="none" stroke="currentColor" stroke-width="2" /><path d="M0 42C25 38 31 20 54 28S88 46 109 31s33-21 52-16 35 19 59 6V54H0Z" fill="currentColor" opacity=".07" /></svg>
            </article>
            <article class="kpi-card kpi-teal">
                <div class="kpi-top">
                    <span class="kpi-label">零件总库存</span>
                    <span class="kpi-icon">
                        <svg viewBox="0 0 24 24" fill="none"><path d="m12 2.8 8.3 4.8v8.8L12 21.2l-8.3-4.8V7.6L12 2.8Z" stroke="currentColor" stroke-width="1.6" /><circle cx="12" cy="12" r="3.1" stroke="currentColor" stroke-width="1.6" /><path d="M12 5.6v3.3M18.2 8.5l-2.8 1.7M18.2 15.5l-2.8-1.7M12 18.4v-3.3M5.8 15.5l2.8-1.7M5.8 8.5l2.8 1.7" stroke="currentColor" stroke-width="1.5" /></svg>
                    </span>
                </div>
                <div class="kpi-value">{{ formatNumber(metrics.partQuantity) }}<small>件</small></div>
                <div class="kpi-foot"><span class="trend-dot"></span>{{ metrics.partStockRows || 0 }} 条库存余额<span class="sep">·</span>8 种通用 + 4 种专用</div>
                <svg class="kpi-wave" viewBox="0 0 220 54" preserveAspectRatio="none" aria-hidden="true"><path d="M0 46C20 48 37 28 58 29s30 14 49 2 33-29 52-18 35 4 61-2" fill="none" stroke="currentColor" stroke-width="2" /><path d="M0 46C20 48 37 28 58 29s30 14 49 2 33-29 52-18 35 4 61-2V54H0Z" fill="currentColor" opacity=".07" /></svg>
            </article>
            <article class="kpi-card kpi-violet">
                <div class="kpi-top">
                    <span class="kpi-label">在册产品型号</span>
                    <span class="kpi-icon">
                        <svg viewBox="0 0 24 24" fill="none"><path d="m3.5 13 17-7-5 14-3.1-5.2L3.5 13Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" /><path d="m12.4 14.8 2.1-5.1" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg>
                    </span>
                </div>
                <div class="kpi-value">{{ formatNumber(metrics.productModels) }}<small>款</small></div>
                <div class="kpi-foot"><span class="trend-dot"></span>消费级 11 款<span class="sep">·</span>行业级 1 款</div>
                <div class="kpi-bubbles" aria-hidden="true"><i></i><i></i><i></i></div>
            </article>
            <article v-if="canViewLogs" class="kpi-card kpi-amber">
                <div class="kpi-top">
                    <span class="kpi-label">审计留痕</span>
                    <span class="kpi-icon">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M12 3 4.5 6v5.4c0 4.3 3.1 7.3 7.5 9.1 4.4-1.8 7.5-4.8 7.5-9.1V6L12 3Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" /><path d="m8.7 11.8 2.2 2.2 4.4-4.5" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" /></svg>
                    </span>
                </div>
                <div class="kpi-value">{{ formatNumber(metrics.logCount) }}<small>条</small></div>
                <div class="kpi-foot"><span class="trend-dot"></span>13 张业务表<span class="sep">·</span>39 个触发器自动记录</div>
                <div class="kpi-bubbles amber" aria-hidden="true"><i></i><i></i><i></i></div>
            </article>
        </section>

        <section class="dashboard-main-grid">
            <article class="surface distribution-card">
                <header class="surface-head">
                    <div>
                        <h2>库存分布</h2>
                        <p>按三地成品仓、零部件仓拆分当前余额</p>
                    </div>
                    <span class="live-pill"><i></i>实时余额</span>
                </header>
                <div class="donut-pair">
                    <div class="donut-block">
                        <div class="donut-title">
                            <span class="legend-mark blue"></span>
                            <div><strong>成品库存</strong><small>单位：件</small></div>
                        </div>
                        <div class="donut-layout">
                            <div class="donut" :style="{ background: productGradient }">
                                <div class="donut-hole">
                                    <strong>{{ formatNumber(metrics.productQuantity) }}</strong>
                                    <span>总库存</span>
                                </div>
                            </div>
                            <div class="donut-legend">
                                <div v-for="(item, i) in productWarehouses" :key="item.factory_id" class="legend-row">
                                    <i :style="{ background: bluePalette[Number(i)] }"></i>
                                    <span>{{ item.factory_name.replace('工厂', '') }}成品仓</span>
                                    <b>{{ formatNumber(item.quantity) }}</b>
                                    <em>{{ percent(item.quantity, metrics.productQuantity) }}%</em>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="donut-divider"></div>
                    <div class="donut-block">
                        <div class="donut-title">
                            <span class="legend-mark teal"></span>
                            <div><strong>零件库存</strong><small>单位：件</small></div>
                        </div>
                        <div class="donut-layout">
                            <div class="donut" :style="{ background: partGradient }">
                                <div class="donut-hole">
                                    <strong>{{ formatNumber(metrics.partQuantity) }}</strong>
                                    <span>总库存</span>
                                </div>
                            </div>
                            <div class="donut-legend">
                                <div v-for="(item, i) in partWarehouses" :key="item.factory_id" class="legend-row">
                                    <i :style="{ background: tealPalette[Number(i)] }"></i>
                                    <span>{{ item.factory_name.replace('工厂', '') }}零部件仓</span>
                                    <b>{{ formatNumber(item.quantity) }}</b>
                                    <em>{{ percent(item.quantity, metrics.partQuantity) }}%</em>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </article>

            <article class="surface factory-card">
                <header class="surface-head">
                    <div>
                        <h2>三地工厂</h2>
                        <p>整机定点 · 零件配套 · 在岗人员</p>
                    </div>
                    <span class="tiny-chip">3 座</span>
                </header>
                <div class="factory-list">
                    <button v-for="(f, i) in factories" :key="f.factory_id" class="factory-item" type="button" @click="go('/admin/drone/production')">
                        <span class="factory-badge" :class="'fb-' + i">{{ factoryCode(f.factory_name) }}</span>
                        <span class="factory-info">
                            <span class="factory-name">{{ f.factory_name }}<small>厂长 {{ f.manager_name }}</small></span>
                            <span class="factory-tags">
                                <em>整机 {{ f.product_models }} 款</em>
                                <em>零件 {{ f.part_kinds }} 种</em>
                                <em>{{ f.worker_count }} 名在职</em>
                            </span>
                        </span>
                        <span class="factory-stock"><b>{{ formatNumber(f.product_qty) }}</b><small>成品 · 零件 {{ formatNumber(f.part_qty) }}</small></span>
                        <span class="factory-arrow">›</span>
                    </button>
                </div>
            </article>
        </section>

        <section class="dashboard-bottom-grid">
            <article class="surface ranking-card">
                <header class="surface-head">
                    <div>
                        <h2>整机库存排行</h2>
                        <p>全集团三地成品仓合计 · 单位：件</p>
                    </div>
                    <button class="text-link" type="button" @click="go('/admin/drone/stockProduct')">全部库存 <span>→</span></button>
                </header>
                <div class="ranking-list">
                    <div v-for="(p, idx) in productRanking.slice(0, 8)" :key="p.product_id" class="ranking-row">
                        <span class="rank-index" :class="{ top: Number(idx) < 3 }">{{ rankLabel(idx) }}</span>
                        <span class="rank-name">{{ p.product_name }}<small>{{ p.category_name === '行业级无人机' ? '行业机' : '消费机' }}</small></span>
                        <span class="rank-bar"><i :style="{ width: barWidth(p.quantity, maxProductQty) + '%' }" :class="{ industry: p.category_name === '行业级无人机' }"></i></span>
                        <strong class="rank-value">{{ p.quantity }}</strong>
                    </div>
                </div>
            </article>

            <div class="side-stack">
                <article class="surface alert-card">
                    <header class="surface-head">
                        <div>
                            <h2>库存关注</h2>
                            <p>成品库存 ≤ 5 件的仓-款组合</p>
                        </div>
                        <span class="warn-count">{{ lowStock.length }}</span>
                    </header>
                    <div v-if="lowStock.length" class="alert-list">
                        <div v-for="item in lowStock.slice(0, 4)" :key="item.warehouse_id + item.product_id" class="alert-row">
                            <span class="alert-icon">!</span>
                            <span class="alert-name">{{ item.product_name }}<small>{{ item.warehouse_id }} · {{ item.factory_name }}</small></span>
                            <span class="alert-qty">{{ item.quantity }}<small>件</small></span>
                        </div>
                    </div>
                    <div v-else class="empty-mini">当前没有低于提示值的成品库存</div>
                    <button class="card-bottom-link" type="button" @click="go('/admin/drone/stockProduct')">前往库存管理 <span>→</span></button>
                </article>

                <article v-if="canViewLogs" class="surface activity-card">
                    <header class="surface-head">
                        <div>
                            <h2>最近变更</h2>
                            <p>审计触发器记录的动态</p>
                        </div>
                        <button class="icon-ghost" type="button" aria-label="查看全部审计日志" @click="go('/admin/drone/logs')">↗</button>
                    </header>
                    <div v-if="recentLogs.length" class="activity-list">
                        <div v-for="log in recentLogs.slice(0, 4)" :key="log.log_id" class="activity-row">
                            <span class="op-dot" :class="'op-' + log.operation_type.toLowerCase()"></span>
                            <span class="activity-text"><b>{{ log.operator_name }}</b> {{ operationText(log.operation_type) }}了 <em>{{ tableLabel(log.table_name) }}</em><small>记录 {{ log.record_key }} · {{ timeOnly(log.operation_time) }}</small></span>
                        </div>
                    </div>
                    <div v-else class="empty-mini">暂无需要关注的业务变更</div>
                </article>
            </div>
        </section>

        <footer class="drone-footnote">
            <span>AeroStock 翼仓 · 无人机工厂库存管理系统</span>
            <span>BOM、重量、内部成本等为课程设计模拟数据</span>
        </footer>
    </div>
</template>

<script setup lang="ts">
import { computed, onActivated, onBeforeUnmount, onMounted, reactive } from 'vue'
import router from '/@/router'
import { useAdminInfo } from '/@/stores/adminInfo'
import { getDashboardSummary } from '/@/api/drone'

const adminInfo = useAdminInfo()
const bluePalette = ['#2563EB', '#60A5FA', '#BAE6FD']
const tealPalette = ['#0D9488', '#2DD4BF', '#99F6E4']

const state = reactive({
    loading: true,
    data: null as any,
})

const profile = computed(() => state.data?.profile)
const canViewLogs = computed(() => profile.value?.canViewAuditLogs === true)
const metrics = computed(() => state.data?.metrics || {})
const factories = computed(() => state.data?.factories || [])
const productWarehouses = computed(() => state.data?.productWarehouses || [])
const partWarehouses = computed(() => state.data?.partWarehouses || [])
const productRanking = computed(() => state.data?.productRanking || [])
const lowStock = computed(() => state.data?.lowStock || [])
const recentLogs = computed(() => state.data?.recentLogs || [])
const maxProductQty = computed(() => Math.max(1, ...productRanking.value.map((p: any) => Number(p.quantity))))

const greeting = computed(() => {
    const hour = new Date().getHours()
    if (hour < 6) return '夜深了'
    if (hour < 9) return '早上好'
    if (hour < 12) return '上午好'
    if (hour < 14) return '中午好'
    if (hour < 19) return '下午好'
    return '晚上好'
})

function donut(items: any[], colors: string[]) {
    const total = items.reduce((sum, item) => sum + Number(item.quantity || 0), 0) || 1
    let cursor = 0
    const stops: string[] = []
    items.forEach((item, index) => {
        const start = (cursor / total) * 100
        cursor += Number(item.quantity || 0)
        const end = (cursor / total) * 100
        stops.push(`${colors[index] || '#94A3B8'} ${start.toFixed(2)}% ${end.toFixed(2)}%`)
    })
    return `conic-gradient(${stops.join(', ')})`
}
const productGradient = computed(() => donut(productWarehouses.value, bluePalette))
const partGradient = computed(() => donut(partWarehouses.value, tealPalette))

function formatNumber(value: any): string {
    return Number(value || 0).toLocaleString('en-US')
}
function percent(value: any, total: any): string {
    const t = Number(total || 0)
    return t ? ((Number(value || 0) / t) * 100).toFixed(1) : '0.0'
}
function barWidth(value: any, max: number): number {
    return Math.max(4, Math.round((Number(value) / max) * 100))
}
function rankLabel(index: any): string {
    return String(Number(index) + 1).padStart(2, '0')
}
function factoryCode(name: string): string {
    const map: Record<string, string> = { 深圳工厂: 'SZ', 鄂州工厂: 'EZ', 西安工厂: 'XA' }
    return map[name] || name.slice(0, 2)
}
function operationText(op: string): string {
    return ({ INSERT: '新增', UPDATE: '修改', DELETE: '删除' } as Record<string, string>)[op] || op
}
function tableLabel(name: string): string {
    const map: Record<string, string> = {
        factory: '工厂', workshop: '车间', warehouse: '仓库', worker: '工人信息', product_category: '产品类别',
        part_category: '零件类别', product: '整机', workshop_product: '整机定点', part: '零件',
        workshop_part: '零件制造', product_part: 'BOM', product_stock: '成品库存', part_stock: '零件库存',
    }
    return map[name] || name
}
function timeOnly(value: string): string {
    return value ? value.slice(11, 16) : ''
}
function go(path: string) {
    router.push(path)
}

async function load() {
    state.loading = true
    try {
        const res = await getDashboardSummary()
        state.data = res.data
    } finally {
        setTimeout(() => (state.loading = false), 180)
    }
}

let timer: number | undefined
onMounted(() => {
    load()
    timer = window.setInterval(() => {
        if (!document.hidden) load()
    }, 60000)
})
onActivated(() => {
    if (state.data) load()
})
onBeforeUnmount(() => {
    if (timer) window.clearInterval(timer)
})
</script>

<style scoped lang="scss">
.drone-dashboard {
    --ink: #0f172a;
    --muted: #64748b;
    --line: #e8eef7;
    --surface: #ffffff;
    min-height: 100%;
    padding-bottom: 8px;
    color: var(--ink);
}
.hero-card {
    position: relative;
    overflow: hidden;
    min-height: 194px;
    padding: 30px 34px;
    border-radius: 22px;
    color: #fff;
    background:
        radial-gradient(circle at 78% 14%, rgba(56, 189, 248, 0.36), transparent 29%),
        radial-gradient(circle at 93% 98%, rgba(99, 102, 241, 0.38), transparent 34%),
        linear-gradient(112deg, #0a1a32 0%, #0d2a4f 48%, #123f73 100%);
    box-shadow: 0 18px 38px rgba(15, 39, 76, 0.14);
}
.hero-grid {
    position: absolute;
    inset: 0;
    opacity: 0.3;
    background-image: linear-gradient(rgba(125, 211, 252, 0.12) 1px, transparent 1px), linear-gradient(90deg, rgba(125, 211, 252, 0.12) 1px, transparent 1px);
    background-size: 38px 38px;
    mask-image: linear-gradient(90deg, transparent 0%, #000 55%, #000 100%);
}
.hero-orb { position: absolute; border-radius: 50%; filter: blur(2px); pointer-events: none; }
.hero-orb-a { width: 280px; height: 280px; right: 15%; top: -190px; background: rgba(56, 189, 248, 0.10); }
.hero-orb-b { width: 420px; height: 420px; right: -220px; bottom: -310px; background: rgba(129, 140, 248, 0.10); }
.hero-copy { position: relative; z-index: 2; max-width: 610px; }
.eyebrow { display: inline-flex; align-items: center; gap: 8px; font-family: var(--aero-font-numeric); font-size: 11px; letter-spacing: 1.7px; color: #7dd3fc; font-weight: 600; }
.eyebrow-dot { width: 6px; height: 6px; border-radius: 50%; background: #34d399; box-shadow: 0 0 0 4px rgba(52, 211, 153, 0.12); }
.hero-copy h1 { margin: 12px 0 8px; font-size: 29px; line-height: 1.25; font-weight: 650; letter-spacing: 0.2px; }
.hero-copy p { margin: 0; color: rgba(224, 242, 254, 0.72); font-size: 14px; line-height: 1.8; letter-spacing: 0.2px; }
.hero-actions { display: flex; gap: 10px; margin-top: 20px; }
.hero-btn { display: inline-flex; align-items: center; justify-content: center; gap: 12px; height: 38px; padding: 0 18px; border-radius: 10px; border: 1px solid transparent; cursor: pointer; font-family: inherit; font-size: 13px; font-weight: 600; transition: all 0.2s ease; }
.hero-btn.primary { color: #0b2545; background: #e0f2fe; box-shadow: 0 6px 16px rgba(2, 132, 199, 0.22); }
.hero-btn.primary:hover { background: #fff; transform: translateY(-1px); }
.hero-btn.ghost { color: #dbeafe; background: rgba(255,255,255,0.06); border-color: rgba(147,197,253,0.24); }
.hero-btn.ghost:hover { background: rgba(255,255,255,0.12); }
.btn-arrow { font-size: 16px; line-height: 1; }
.hero-visual { position: absolute; right: 1%; bottom: 0; width: 470px; height: 100%; pointer-events: none; }
.drone-art { position: absolute; right: 6px; bottom: -12px; width: 420px; filter: drop-shadow(0 14px 12px rgba(2, 8, 23, 0.3)); }
.radar { position: absolute; border: 1px solid rgba(125, 211, 252, 0.16); border-radius: 50%; left: 50%; top: 52%; transform: translate(-50%, -50%); }
.radar-1 { width: 270px; height: 270px; }
.radar-2 { width: 390px; height: 390px; border-color: rgba(125, 211, 252, 0.10); }
.radar-3 { width: 520px; height: 520px; border-color: rgba(125, 211, 252, 0.07); }
.radar-line { position: absolute; background: rgba(125, 211, 252, 0.11); }
.radar-line-a { width: 440px; height: 1px; right: -40px; top: 54%; }
.radar-line-b { width: 1px; height: 250px; right: 52%; top: 0; }
.orbit-tag { position: absolute; z-index: 2; display: flex; align-items: center; gap: 6px; padding: 5px 10px; border-radius: 20px; background: rgba(8, 28, 54, 0.56); border: 1px solid rgba(125, 211, 252, 0.2); backdrop-filter: blur(8px); color: #bae6fd; font-size: 11px; white-space: nowrap; }
.orbit-tag span { width: 5px; height: 5px; border-radius: 50%; background: #38bdf8; }
.tag-a { right: 390px; top: 31px; }
.tag-b { right: 35px; top: 46px; }
.hero-role { position: absolute; right: 24px; top: 20px; z-index: 3; display: inline-flex; align-items: center; gap: 7px; padding: 5px 11px; border-radius: 20px; background: rgba(8, 28, 54, 0.48); border: 1px solid rgba(125, 211, 252, 0.24); color: #e0f2fe; font-size: 11px; backdrop-filter: blur(8px); }
.role-dot { width: 6px; height: 6px; border-radius: 50%; background: #34d399; }
.role-viewer .role-dot { background: #94a3b8; }
.role-manager .role-dot { background: #fbbf24; }

.kpi-grid { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 16px; margin-top: 16px; }
.kpi-grid.without-audit { grid-template-columns: repeat(3, minmax(0, 1fr)); }
.kpi-card { position: relative; overflow: hidden; min-height: 132px; padding: 18px 20px 15px; border-radius: 17px; background: #fff; border: 1px solid var(--line); box-shadow: 0 5px 18px rgba(15, 23, 42, 0.035); transition: transform .2s ease, box-shadow .2s ease; }
.kpi-card:hover { transform: translateY(-2px); box-shadow: 0 12px 26px rgba(15, 23, 42, 0.07); }
.kpi-top { display: flex; align-items: center; justify-content: space-between; position: relative; z-index: 1; }
.kpi-label { color: #64748b; font-size: 13px; font-weight: 500; letter-spacing: .2px; }
.kpi-icon { display: inline-flex; align-items: center; justify-content: center; width: 36px; height: 36px; border-radius: 11px; }
.kpi-icon svg { width: 21px; height: 21px; }
.kpi-blue .kpi-icon { color: #2563eb; background: #eff6ff; }
.kpi-teal .kpi-icon { color: #0d9488; background: #ecfdf5; }
.kpi-violet .kpi-icon { color: #7c3aed; background: #f5f3ff; }
.kpi-amber .kpi-icon { color: #d97706; background: #fffbeb; }
.kpi-value { margin-top: 3px; font-family: var(--aero-font-numeric); font-size: 34px; line-height: 1.18; font-weight: 650; letter-spacing: -0.3px; font-variant-numeric: tabular-nums; color: #0f172a; }
.kpi-value small { margin-left: 6px; font-family: var(--aero-font-sans); font-size: 12px; font-weight: 400; color: #94a3b8; }
.kpi-foot { display: flex; align-items: center; flex-wrap: wrap; gap: 3px; margin-top: 6px; color: #94a3b8; font-size: 11px; position: relative; z-index: 1; }
.trend-dot { display: inline-block; width: 5px; height: 5px; border-radius: 50%; margin-right: 4px; background: #22c55e; }
.kpi-blue .trend-dot { background: #3b82f6; } .kpi-teal .trend-dot { background: #14b8a6; } .kpi-violet .trend-dot { background: #8b5cf6; } .kpi-amber .trend-dot { background: #f59e0b; }
.sep { margin: 0 4px; color: #cbd5e1; }
.kpi-wave { position: absolute; right: 0; bottom: 0; width: 52%; height: 54px; opacity: .9; pointer-events: none; }
.kpi-blue .kpi-wave { color: #60a5fa; } .kpi-teal .kpi-wave { color: #2dd4bf; }
.kpi-bubbles { position: absolute; right: 16px; bottom: 12px; width: 62px; height: 42px; opacity: .75; }
.kpi-bubbles i { position: absolute; display: block; border-radius: 50%; background: #ddd6fe; }
.kpi-bubbles i:nth-child(1) { width: 30px; height: 30px; right: 3px; bottom: -4px; background: #ede9fe; }
.kpi-bubbles i:nth-child(2) { width: 14px; height: 14px; right: 31px; top: 4px; background: #ddd6fe; }
.kpi-bubbles i:nth-child(3) { width: 8px; height: 8px; right: 2px; top: 0; background: #c4b5fd; }
.kpi-bubbles.amber i:nth-child(1) { background: #fef3c7; } .kpi-bubbles.amber i:nth-child(2) { background: #fde68a; } .kpi-bubbles.amber i:nth-child(3) { background: #fcd34d; }

.surface { background: var(--surface); border: 1px solid var(--line); border-radius: 18px; box-shadow: 0 5px 18px rgba(15, 23, 42, 0.035); }
.surface-head { display: flex; align-items: flex-start; justify-content: space-between; gap: 12px; padding: 19px 22px 0; }
.surface-head h2 { margin: 0; font-size: 16px; line-height: 1.4; font-weight: 650; color: #172033; letter-spacing: .2px; }
.surface-head p { margin: 4px 0 0; color: #94a3b8; font-size: 11.5px; }
.dashboard-main-grid { display: grid; grid-template-columns: minmax(0, 1.63fr) minmax(310px, 0.9fr); gap: 16px; margin-top: 16px; }
.distribution-card { min-height: 314px; }
.live-pill { display: inline-flex; align-items: center; gap: 6px; padding: 4px 9px; border-radius: 20px; color: #0f766e; background: #ecfdf5; font-size: 11px; white-space: nowrap; }
.live-pill i { display: inline-block; width: 5px; height: 5px; border-radius: 50%; background: #14b8a6; box-shadow: 0 0 0 3px rgba(20, 184, 166, .12); }
.tiny-chip { display: inline-flex; align-items: center; padding: 4px 10px; border-radius: 20px; background: #f1f5f9; color: #64748b; font-size: 11px; white-space: nowrap; }
.donut-pair { display: flex; align-items: stretch; gap: 0; padding: 18px 22px 20px; }
.donut-block { flex: 1; min-width: 0; }
.donut-divider { width: 1px; background: linear-gradient(180deg, transparent, #e8eef7 20%, #e8eef7 80%, transparent); margin: 5px 22px 0 0; }
.donut-title { display: flex; align-items: center; gap: 8px; margin-bottom: 12px; }
.legend-mark { width: 4px; height: 26px; border-radius: 3px; background: #2563eb; }
.legend-mark.teal { background: #0d9488; }
.donut-title strong { display: block; font-size: 13px; font-weight: 600; color: #1e293b; line-height: 1.4; }
.donut-title small { display: block; font-size: 10px; color: #94a3b8; line-height: 1.4; }
.donut-layout { display: flex; align-items: center; gap: 18px; }
.donut { position: relative; flex: 0 0 150px; width: 150px; height: 150px; border-radius: 50%; transform: rotate(-90deg); }
.donut::after { content: ''; position: absolute; inset: 0; border-radius: 50%; box-shadow: inset 0 0 0 1px rgba(15,23,42,.03); }
.donut-hole { position: absolute; inset: 21px; border-radius: 50%; background: #fff; transform: rotate(90deg); display: flex; align-items: center; justify-content: center; flex-direction: column; box-shadow: 0 2px 12px rgba(15,23,42,.05); }
.donut-hole strong { font-family: var(--aero-font-numeric); font-weight: 600; font-size: 25px; line-height: 1.2; color: #0f172a; letter-spacing: -.3px; }
.donut-hole span { margin-top: 2px; font-size: 10px; color: #94a3b8; }
.donut-legend { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 15px; }
.legend-row { display: grid; grid-template-columns: 8px minmax(0,1fr) auto; align-items: center; column-gap: 7px; row-gap: 2px; font-size: 12px; }
.legend-row i { width: 7px; height: 7px; border-radius: 50%; grid-row: span 2; }
.legend-row span { color: #64748b; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.legend-row b { font-family: var(--aero-font-numeric); color: #1e293b; font-weight: 600; text-align: right; grid-column: 3; grid-row: 1; }
.legend-row em { grid-column: 3; grid-row: 2; font-style: normal; font-size: 10px; color: #94a3b8; text-align: right; }
.factory-card { min-height: 314px; }
.factory-list { padding: 10px 14px 12px; display: flex; flex-direction: column; gap: 1px; }
.factory-item { display: flex; align-items: center; gap: 11px; width: 100%; padding: 12px 8px; border: none; border-left: 1px solid transparent; border-radius: 10px; background: transparent; text-align: left; cursor: pointer; font-family: inherit; transition: background .18s ease; }
.factory-item:hover { background: #f8fafc; }
.factory-badge { flex: 0 0 39px; width: 39px; height: 39px; display: inline-flex; align-items: center; justify-content: center; border-radius: 12px; font-family: var(--aero-font-numeric); font-weight: 600; font-size: 13px; letter-spacing: .3px; color: #1d4ed8; background: #eff6ff; }
.factory-badge.fb-1 { color: #0f766e; background: #ecfdf5; }
.factory-badge.fb-2 { color: #7c3aed; background: #f5f3ff; }
.factory-info { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 6px; }
.factory-name { color: #1e293b; font-size: 13px; font-weight: 600; display: flex; align-items: baseline; gap: 7px; }
.factory-name small { color: #94a3b8; font-size: 10px; font-weight: 400; }
.factory-tags { display: flex; flex-wrap: wrap; gap: 4px; }
.factory-tags em { font-style: normal; font-size: 10px; color: #64748b; background: #f1f5f9; border-radius: 5px; padding: 2px 5px; }
.factory-stock { flex: 0 0 auto; display: flex; flex-direction: column; text-align: right; gap: 2px; }
.factory-stock b { font-family: var(--aero-font-numeric); font-size: 16px; font-weight: 600; color: #1e293b; line-height: 1.2; }
.factory-stock small { color: #94a3b8; font-size: 9.5px; white-space: nowrap; }
.factory-arrow { color: #cbd5e1; font-size: 21px; line-height: 1; font-weight: 300; margin-left: -3px; }

.dashboard-bottom-grid { display: grid; grid-template-columns: minmax(0, 1.63fr) minmax(310px, 0.9fr); gap: 16px; margin-top: 16px; align-items: start; }
.ranking-list { padding: 11px 22px 20px; display: flex; flex-direction: column; gap: 2px; }
.ranking-row { display: flex; align-items: center; gap: 10px; min-height: 34px; }
.rank-index { width: 22px; color: #cbd5e1; font-family: var(--aero-font-numeric); font-size: 12px; font-weight: 500; }
.rank-index.top { color: #2563eb; font-weight: 700; }
.rank-name { flex: 0 0 126px; color: #334155; font-size: 12px; white-space: nowrap; }
.rank-name small { margin-left: 5px; padding: 1px 4px; border-radius: 4px; font-size: 9px; background: #f1f5f9; color: #94a3b8; }
.rank-bar { flex: 1; height: 6px; border-radius: 6px; background: #f1f5f9; overflow: hidden; }
.rank-bar i { display: block; height: 100%; border-radius: inherit; background: linear-gradient(90deg, #93c5fd, #3b82f6); transition: width .5s ease; }
.rank-bar i.industry { background: linear-gradient(90deg, #5eead4, #0d9488); }
.rank-value { flex: 0 0 32px; text-align: right; font-family: var(--aero-font-numeric); font-size: 13px; font-weight: 600; color: #1e293b; }
.text-link { border: none; background: none; padding: 0; color: #2563eb; cursor: pointer; font-family: inherit; font-size: 12px; white-space: nowrap; }
.text-link span { margin-left: 3px; }
.side-stack { display: flex; flex-direction: column; gap: 16px; }
.alert-card { padding-bottom: 3px; }
.warn-count { display: inline-flex; align-items: center; justify-content: center; width: 25px; height: 25px; border-radius: 8px; background: #fff7ed; color: #ea580c; font-family: var(--aero-font-numeric); font-size: 13px; font-weight: 600; }
.alert-list { padding: 8px 22px 3px; }
.alert-row { display: flex; align-items: center; gap: 9px; padding: 9px 0; border-bottom: 1px solid #f1f5f9; }
.alert-row:last-child { border-bottom: 0; }
.alert-icon { flex: 0 0 22px; width: 22px; height: 22px; display: inline-flex; align-items: center; justify-content: center; border-radius: 7px; font-family: var(--aero-font-numeric); font-size: 12px; font-weight: 700; color: #d97706; background: #fef3c7; }
.alert-name { flex: 1; min-width: 0; color: #334155; font-size: 12px; display: flex; flex-direction: column; gap: 2px; overflow: hidden; white-space: nowrap; text-overflow: ellipsis; }
.alert-name small { color: #94a3b8; font-size: 10px; }
.alert-qty { color: #d97706; font-family: var(--aero-font-numeric); font-size: 16px; font-weight: 600; }
.alert-qty small { margin-left: 2px; font-family: inherit; font-size: 10px; font-weight: 400; color: #94a3b8; }
.card-bottom-link { width: calc(100% - 44px); margin: 4px 22px 14px; border: none; border-top: 1px solid #f1f5f9; padding: 13px 0 0; background: transparent; color: #64748b; font-family: inherit; font-size: 11px; text-align: left; cursor: pointer; }
.card-bottom-link:hover { color: #2563eb; }
.card-bottom-link span { color: #94a3b8; margin-left: 5px; }
.activity-card { padding-bottom: 11px; }
.icon-ghost { width: 26px; height: 26px; border-radius: 8px; border: 1px solid #eef2f7; background: #fff; color: #64748b; cursor: pointer; font-size: 15px; line-height: 1; }
.icon-ghost:hover { color: #2563eb; border-color: #bfdbfe; background: #eff6ff; }
.activity-list { padding: 11px 22px 5px; display: flex; flex-direction: column; gap: 0; }
.activity-row { display: flex; gap: 9px; padding: 8px 0; }
.op-dot { flex: 0 0 6px; width: 6px; height: 6px; margin-top: 5px; border-radius: 50%; background: #22c55e; }
.op-update { background: #f59e0b; } .op-delete { background: #ef4444; }
.activity-text { color: #64748b; font-size: 11px; line-height: 1.5; }
.activity-text b { color: #334155; font-weight: 600; }
.activity-text em { font-style: normal; color: #334155; }
.activity-text small { display: block; margin-top: 2px; color: #94a3b8; font-size: 10px; }
.empty-mini { padding: 24px 22px; color: #94a3b8; font-size: 12px; text-align: center; }
.drone-footnote { display: flex; justify-content: space-between; gap: 12px; padding: 17px 4px 0; color: #a1b1c6; font-size: 10.5px; letter-spacing: .2px; }

/* v1.0 字体层级：较原文案提高1–2px，增强中文与关键数字在浅底上的可读性 */
.kpi-label { font-size: 13.5px; font-weight: 600; color: #5b6d82; }
.kpi-value { font-size: 36px; }
.kpi-value small { font-size: 12.5px; color: #7b8798; }
.kpi-foot { font-size: 12px; color: #7b8798; }
.surface-head h2 { font-size: 17px; font-weight: 700; }
.surface-head p { font-size: 12.5px; color: #7b8798; }
.donut-title strong { font-size: 14px; }
.donut-title small { font-size: 11.5px; color: #7b8798; }
.donut-hole strong { font-size: 27px; }
.donut-hole span { font-size: 11.5px; color: #7b8798; }
.legend-row { font-size: 13px; }
.legend-row em { font-size: 11.5px; color: #7b8798; }
.factory-name { font-size: 14px; }
.factory-name small { font-size: 11.5px; color: #7b8798; }
.factory-tags em { font-size: 11px; padding: 2px 6px; }
.factory-stock b { font-size: 17px; }
.factory-stock small { font-size: 11px; color: #7b8798; }
.rank-name { flex-basis: 136px; font-size: 13px; }
.rank-name small { font-size: 10.5px; }
.alert-name { font-size: 13px; }
.alert-name small { font-size: 11.5px; color: #7b8798; }
.activity-text { font-size: 12px; }
.activity-text small { font-size: 11px; color: #7b8798; }
.card-bottom-link { font-size: 12px; }

@media (max-width: 1180px) {
    .hero-visual { opacity: .35; right: -60px; }
    .kpi-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
    .kpi-grid.without-audit { grid-template-columns: repeat(2, minmax(0, 1fr)); }
    .dashboard-main-grid, .dashboard-bottom-grid { grid-template-columns: 1fr; }
    .side-stack { display: grid; grid-template-columns: 1fr 1fr; }
}
@media (max-width: 760px) {
    .hero-card { padding: 24px 22px; }
    .hero-copy h1 { font-size: 24px; }
    .hero-visual { display: none; }
    .donut-pair { flex-direction: column; gap: 22px; }
    .donut-divider { width: auto; height: 1px; margin: 0; background: #e8eef7; }
    .side-stack { grid-template-columns: 1fr; }
    .drone-footnote { flex-direction: column; gap: 4px; }
}
@media (max-width: 520px) {
    .kpi-grid { grid-template-columns: 1fr; }
    .kpi-grid.without-audit { grid-template-columns: 1fr; }
    .donut-layout { flex-direction: column; align-items: flex-start; }
    .donut-legend { width: 100%; }
}
</style>
