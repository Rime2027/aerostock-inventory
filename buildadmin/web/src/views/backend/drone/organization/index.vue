<template>
    <div class="drone-page organization-page" v-loading="state.loading">
        <PageHero kicker="ORGANIZATION · FACTORIES & WORKSHOPS" title="工厂与车间" subtitle="三地制造网络 · 工厂、车间与团队实时联动">
            <span class="hero-chip"><i></i>{{ state.factories.length }} 座工厂</span>
            <span class="hero-chip">{{ state.workshops.length }} 个车间</span>
            <span class="hero-chip access-chip" :class="canEdit ? 'can-edit' : 'read-only'">
                <svg viewBox="0 0 20 20" fill="none" aria-hidden="true"><rect x="4.5" y="8.5" width="11" height="8" rx="2" stroke="currentColor" stroke-width="1.4" /><path d="M7 8.5V6.7a3 3 0 0 1 6 0v1.8" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" /></svg>
                {{ canEdit ? '超级管理员可编辑' : '只读视图' }}
            </span>
        </PageHero>

        <section class="network-band" aria-label="制造网络概览">
            <div class="network-art" aria-hidden="true">
                <svg viewBox="0 0 210 112" fill="none">
                    <defs>
                        <linearGradient id="orgNetLine" x1="21" y1="60" x2="181" y2="35" gradientUnits="userSpaceOnUse">
                            <stop stop-color="#38BDF8" /><stop offset=".55" stop-color="#60A5FA" /><stop offset="1" stop-color="#A78BFA" />
                        </linearGradient>
                        <radialGradient id="orgNetGlow"><stop stop-color="#38BDF8" stop-opacity=".35" /><stop offset="1" stop-color="#38BDF8" stop-opacity="0" /></radialGradient>
                    </defs>
                    <circle cx="104" cy="57" r="54" fill="url(#orgNetGlow)" />
                    <circle cx="104" cy="57" r="43" stroke="#93C5FD" stroke-opacity=".18" stroke-dasharray="2 5" />
                    <path d="M31 61 105 27 175 52M105 27v51M31 61l74 27 70-36" stroke="url(#orgNetLine)" stroke-width="1.4" stroke-opacity=".72" />
                    <circle cx="31" cy="61" r="5" fill="#38BDF8" /><circle cx="31" cy="61" r="10" stroke="#38BDF8" stroke-opacity=".28" />
                    <circle cx="105" cy="27" r="6" fill="#E0F2FE" /><circle cx="105" cy="27" r="12" stroke="#E0F2FE" stroke-opacity=".2" />
                    <circle cx="175" cy="52" r="5" fill="#C4B5FD" /><circle cx="175" cy="52" r="10" stroke="#C4B5FD" stroke-opacity=".25" />
                    <circle cx="105" cy="78" r="4" fill="#5EEAD4" /><circle cx="105" cy="88" r="2.2" fill="#93C5FD" stroke-opacity=".6" />
                    <circle cx="175" cy="88" r="2.2" fill="#A78BFA" /><circle cx="32" cy="88" r="2.2" fill="#60A5FA" />
                </svg>
            </div>
            <div class="network-copy">
                <span class="network-kicker">MANUFACTURING NETWORK</span>
                <h2>三地协同制造网络</h2>
                <p>每个站点都有独立的总装与零部件配套能力</p>
            </div>
            <div class="network-metrics">
                <div class="network-metric"><span>工厂</span><strong class="mono-number">{{ state.factories.length }}</strong></div>
                <div class="network-metric"><span>车间</span><strong class="mono-number">{{ state.workshops.length }}</strong></div>
                <div class="network-metric"><span>在职员工</span><strong class="mono-number">{{ totalActive }}</strong></div>
                <div class="network-metric"><span>整机定点</span><strong class="mono-number">{{ totalProductLinks }}</strong></div>
            </div>
        </section>

        <div v-if="state.factories.length" class="site-grid">
            <article v-for="factory in state.factories" :key="factory.factory_id" class="site-card" :class="siteClass(factory.factory_id)">
                <header class="site-head">
                    <div class="site-brand">
                        <span class="site-mark">{{ siteShort(factory.factory_id) }}</span>
                        <div class="site-code-wrap">
                            <span class="site-code mono-number">{{ factory.factory_id }}</span>
                            <span class="site-region">{{ regionLabel(factory.factory_id) }}</span>
                        </div>
                    </div>
                    <button v-if="canEdit" type="button" class="site-edit-btn" :aria-label="'编辑' + factory.factory_name + '信息'" @click="openFactory(factory)">
                        <svg viewBox="0 0 20 20" fill="none" aria-hidden="true"><path d="m4 15.8.9-4.1L13.6 3a1.5 1.5 0 0 1 2.1 0l1.3 1.3a1.5 1.5 0 0 1 0 2.1l-8.7 8.7-4.3.7Z" stroke="currentColor" stroke-width="1.4" stroke-linejoin="round" /><path d="m12 4.5 3.5 3.5" stroke="currentColor" stroke-width="1.4" /></svg>
                        <span>编辑</span>
                    </button>
                </header>
                <div class="site-title-row">
                    <div>
                        <h2>{{ factory.factory_name }}</h2>
                        <div class="site-manager"><span class="manager-label">厂长</span><strong>{{ factory.manager_name }}</strong></div>
                    </div>
                    <span class="site-pulse"><i></i>运行中</span>
                </div>
                <div class="site-metrics">
                    <div><span>在职员工</span><strong class="mono-number">{{ factory.active_count }}<small>人</small></strong></div>
                    <div><span>可产机型</span><strong class="mono-number">{{ factory.product_count }}<small>款</small></strong></div>
                    <div><span>可造零件</span><strong class="mono-number">{{ factory.part_count }}<small>种</small></strong></div>
                </div>
                <div class="workshop-heading">
                    <span>所属车间</span>
                    <em>{{ workshopsOf(factory.factory_id).length }} 个单元</em>
                </div>
                <div class="workshop-list">
                    <section v-for="ws in workshopsOf(factory.factory_id)" :key="ws.workshop_id" class="workshop-tile" :class="ws.is_assembly ? 'is-assembly' : 'is-parts'">
                        <div class="workshop-top">
                            <div class="workshop-identity">
                                <span class="workshop-icon">
                                    <svg v-if="ws.is_assembly" viewBox="0 0 24 24" fill="none" aria-hidden="true"><path d="M3.8 18.5V10l8.2-4.7L20.2 10v8.5M7.5 18.5v-5.2h9v5.2M2 18.5h20" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round" /><path d="M9.5 15h5" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" /></svg>
                                    <svg v-else viewBox="0 0 24 24" fill="none" aria-hidden="true"><path d="m12 2.8 8.1 4.6v9.2L12 21.2l-8.1-4.6V7.4L12 2.8Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round" /><circle cx="12" cy="12" r="3.1" stroke="currentColor" stroke-width="1.5" /><path d="M12 5.3v2M12 16.7v2M5.9 8.5l1.7 1M16.4 14.5l1.7 1M5.9 15.5l1.7-1M16.4 9.5l1.7-1" stroke="currentColor" stroke-width="1.3" stroke-linecap="round" /></svg>
                                </span>
                                <div>
                                    <span class="workshop-type">{{ ws.type_label }}</span>
                                    <strong class="workshop-id mono-number">{{ ws.workshop_id }}</strong>
                                </div>
                            </div>
                            <button v-if="canEdit" type="button" class="mini-edit" :aria-label="'编辑车间' + ws.workshop_id" :title="'编辑车间 ' + ws.workshop_id" @click="openWorkshop(ws, factory)">
                                <svg viewBox="0 0 20 20" fill="none" aria-hidden="true"><path d="m4 15.8.9-4.1L13.6 3a1.5 1.5 0 0 1 2.1 0l1.3 1.3a1.5 1.5 0 0 1 0 2.1l-8.7 8.7-4.3.7Z" stroke="currentColor" stroke-width="1.4" stroke-linejoin="round" /><path d="m12 4.5 3.5 3.5" stroke="currentColor" stroke-width="1.4" /></svg>
                            </button>
                        </div>
                        <div class="workshop-people">
                            <span class="people-avatar"><svg viewBox="0 0 20 20" fill="none" aria-hidden="true"><circle cx="10" cy="7" r="3" stroke="currentColor" stroke-width="1.4" /><path d="M4.5 16.5c.4-3 2.4-4.5 5.5-4.5s5.1 1.5 5.5 4.5" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" /></svg></span>
                            <div><span>车间主任</span><strong>{{ ws.director_name }}</strong></div>
                            <span class="phone-pill"><svg viewBox="0 0 20 20" fill="none" aria-hidden="true"><path d="M5 3.8h2.7l1 3.2-1.8 1.3a11 11 0 0 0 4.8 4.8l1.3-1.8 3.2 1v2.7c0 .9-.8 1.6-1.7 1.5C8.2 15.7 4.3 11.8 3.5 5.5 3.4 4.6 4.1 3.8 5 3.8Z" stroke="currentColor" stroke-width="1.4" stroke-linejoin="round" /></svg>{{ ws.phone }}</span>
                        </div>
                        <div class="workshop-address"><svg viewBox="0 0 20 20" fill="none" aria-hidden="true"><path d="M10 17.2s5.2-4 5.2-8.4A5.2 5.2 0 0 0 4.8 8.8c0 4.4 5.2 8.4 5.2 8.4Z" stroke="currentColor" stroke-width="1.4" /><circle cx="10" cy="8.8" r="1.8" stroke="currentColor" stroke-width="1.4" /></svg><span>{{ ws.address }}</span></div>
                        <div class="workshop-foot">
                            <span class="worker-pill"><i></i>在职 {{ ws.active_count }} 人</span>
                            <span v-if="ws.is_assembly" class="cap-pill">定点 {{ ws.product_count }} 款</span>
                            <span v-else class="cap-pill">制造 {{ ws.part_count }} 种</span>
                        </div>
                    </section>
                </div>
            </article>
        </div>

        <div class="org-boundary">
            <span class="boundary-icon"><svg viewBox="0 0 20 20" fill="none" aria-hidden="true"><path d="M10 2.8 16 5v4.6c0 3.5-2.4 6.2-6 7.7-3.6-1.5-6-4.2-6-7.7V5l6-2.2Z" stroke="currentColor" stroke-width="1.4" stroke-linejoin="round" /><path d="m7.2 10 1.9 1.9 3.7-3.8" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" /></svg></span>
            <span v-if="canEdit"><strong>组织主数据保护</strong>仅超级管理员可修改 · 保存前二次确认 · 每次变更自动写入审计日志</span>
            <span v-else><strong>当前为只读查看</strong>只有超级管理员可以修改工厂与车间信息</span>
        </div>

        <el-drawer v-model="edit.visible" direction="rtl" size="480px" :with-header="false" :close-on-click-modal="false" :close-on-press-escape="!saving">
            <div v-if="edit.type" class="org-editor" :class="editorTheme">
                <header class="editor-head">
                    <div class="editor-top">
                        <span class="editor-kicker">{{ edit.type === 'factory' ? 'EDIT FACTORY · 工厂档案' : 'EDIT WORKSHOP · 车间档案' }}</span>
                        <button type="button" class="editor-close" aria-label="关闭编辑" :disabled="saving" @click="edit.visible = false">×</button>
                    </div>
                    <div class="editor-identity">
                        <span class="editor-glyph">
                            <svg v-if="edit.type === 'factory'" viewBox="0 0 24 24" fill="none" aria-hidden="true"><path d="M3.8 20V8.8L12 4l8.2 4.2V20M2 20h20M8 11h1M15 11h1M8 14h1M15 14h1M10 20v-3h4v3" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round" stroke-linecap="round" /></svg>
                            <svg v-else viewBox="0 0 24 24" fill="none" aria-hidden="true"><path d="M4 20V9l8-4 8 4v11M2 20h20M8 20v-6h8v6M8 10h8M12 6v-3" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round" /></svg>
                        </span>
                        <div>
                            <h2>编辑{{ edit.type === 'factory' ? '工厂' : '车间' }}信息</h2>
                            <p><span class="mono-number">{{ form.factory_id || form.workshop_id }}</span> · {{ editorSubtitle }}</p>
                        </div>
                    </div>
                </header>
                <div class="editor-body">
                    <el-form ref="formRef" :model="form" :rules="rules" label-position="top" class="org-form" @submit.prevent="submitEdit">
                        <template v-if="edit.type === 'factory'">
                            <el-form-item label="工厂名称" prop="factory_name">
                                <el-input v-model="form.factory_name" maxlength="50" placeholder="请输入工厂名称" autocomplete="off" />
                            </el-form-item>
                            <el-form-item label="厂长" prop="manager_name">
                                <el-input v-model="form.manager_name" maxlength="30" placeholder="请输入厂长姓名" autocomplete="off" />
                            </el-form-item>
                        </template>
                        <template v-else>
                            <el-form-item label="车间主任" prop="director_name">
                                <el-input v-model="form.director_name" maxlength="30" placeholder="请输入车间主任姓名" autocomplete="off" />
                            </el-form-item>
                            <el-form-item label="联系电话" prop="phone">
                                <el-input v-model="form.phone" maxlength="20" placeholder="如 0755-88001001" autocomplete="off" />
                            </el-form-item>
                            <el-form-item label="车间地址" prop="address">
                                <el-input v-model="form.address" type="textarea" :rows="3" maxlength="100" show-word-limit resize="none" placeholder="请输入车间所在地址" />
                            </el-form-item>
                        </template>
                    </el-form>
                    <div class="editor-impact">
                        <span><svg viewBox="0 0 20 20" fill="none" aria-hidden="true"><circle cx="10" cy="10" r="7" stroke="currentColor" stroke-width="1.4" /><path d="M10 8.5v4.2M10 6.2v.1" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" /></svg></span>
                        <div><strong>保存后立即生效</strong><p>保存前会弹出变更确认，数据库将自动记录修改前后的值与实际操作账号。</p></div>
                    </div>
                </div>
                <footer class="editor-foot">
                    <span class="dirty-note" :class="{ active: hasChanges }"><i></i>{{ hasChanges ? '有未保存的修改' : '当前内容未改动' }}</span>
                    <div><el-button :disabled="saving" @click="edit.visible = false">取消</el-button><el-button type="primary" :disabled="!hasChanges" @click="submitEdit">保存修改 <span class="btn-arrow">→</span></el-button></div>
                </footer>
            </div>
        </el-drawer>

        <el-dialog v-model="warning.visible" width="480px" align-center append-to-body :show-close="false" :close-on-click-modal="false" :close-on-press-escape="!warning.saving" class="org-warning-dialog">
            <div class="warn-card">
                <div class="warn-hero">
                    <span class="warn-icon"><svg viewBox="0 0 24 24" fill="none" aria-hidden="true"><path d="M12 3.8 21 19H3L12 3.8Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" /><path d="M12 9v5M12 16.7v.1" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" /></svg></span>
                    <div><span class="warn-kicker">CONFIRM ORGANIZATION CHANGE</span><h2>{{ warning.type === 'factory' ? '确认修改工厂信息？' : '确认修改车间信息？' }}</h2><p>{{ warning.target }}</p></div>
                </div>
                <div class="warn-body">
                    <div class="change-preview">
                        <div class="change-title"><span>即将应用的变更</span><em>{{ warning.changes.length }} 项</em></div>
                        <div v-for="change in warning.changes" :key="change.key" class="change-line">
                            <span class="change-label">{{ change.label }}</span>
                            <div class="change-values"><del :title="change.old">{{ change.old }}</del><svg viewBox="0 0 20 20" fill="none" aria-hidden="true"><path d="M3.5 10h12M11.5 6l4 4-4 4" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" /></svg><ins :title="change.new">{{ change.new }}</ins></div>
                        </div>
                    </div>
                    <div class="warn-notice"><span><svg viewBox="0 0 20 20" fill="none" aria-hidden="true"><path d="M10 3.5 17 16H3L10 3.5Z" stroke="currentColor" stroke-width="1.4" stroke-linejoin="round" /><path d="M10 8v3.7M10 14v.1" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg></span><div><strong>此操作将立即生效并写入审计日志</strong><p>变更会记录修改前后的值及实际操作账号；页面不提供撤销，请确认无误后继续。</p></div></div>
                    <div class="warn-actions"><button type="button" class="warn-cancel" :disabled="warning.saving" @click="warning.visible = false">返回检查</button><button type="button" class="warn-confirm" :disabled="warning.saving" @click="confirmSave"><span>{{ warning.saving ? '正在保存…' : '确认修改' }}</span><svg v-if="!warning.saving" viewBox="0 0 20 20" fill="none" aria-hidden="true"><path d="m4.5 10.2 3.4 3.4 7.4-7.2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" /></svg></button></div>
                </div>
            </div>
        </el-dialog>
    </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, reactive, ref } from 'vue'
import { ElMessage, type FormInstance, type FormRules } from 'element-plus'
import PageHero from '/@/components/drone/PageHero.vue'
import { getOrganization, saveFactory, saveWorkshop } from '/@/api/drone'

const state = reactive<any>({ loading: true, profile: {}, factories: [], workshops: [] })
const edit = reactive<any>({ visible: false, type: 'factory', row: {} })
const warning = reactive<any>({ visible: false, type: 'factory', target: '', changes: [], saving: false })
const form = reactive<any>({})
const formRef = ref<FormInstance>()
const saving = computed(() => warning.saving)
const canEdit = computed(() => state.profile?.canEditOrganization === true)
const totalActive = computed(() => state.factories.reduce((sum: number, item: any) => sum + Number(item.active_count || 0), 0))
const totalProductLinks = computed(() => state.factories.reduce((sum: number, item: any) => sum + Number(item.product_count || 0), 0))

const rules: FormRules = {
    factory_name: [{ required: true, whitespace: true, message: '请填写工厂名称', trigger: 'blur' }, { max: 50, message: '工厂名称不能超过50个字符', trigger: 'blur' }],
    manager_name: [{ required: true, whitespace: true, message: '请填写厂长姓名', trigger: 'blur' }, { max: 30, message: '厂长姓名不能超过30个字符', trigger: 'blur' }],
    director_name: [{ required: true, whitespace: true, message: '请填写车间主任姓名', trigger: 'blur' }, { max: 30, message: '姓名不能超过30个字符', trigger: 'blur' }],
    address: [{ required: true, whitespace: true, message: '请填写车间地址', trigger: 'blur' }, { max: 100, message: '地址不能超过100个字符', trigger: 'blur' }],
    phone: [{ required: true, message: '请填写联系电话', trigger: 'blur' }, { pattern: /^[0-9+\- ]{6,20}$/, message: '请输入6～20位有效电话号码', trigger: 'blur' }],
}

const fieldDefs: Record<string, { key: string; label: string }[]> = {
    factory: [{ key: 'factory_name', label: '工厂名称' }, { key: 'manager_name', label: '厂长' }],
    workshop: [{ key: 'director_name', label: '车间主任' }, { key: 'address', label: '车间地址' }, { key: 'phone', label: '联系电话' }],
}
const editorTheme = computed(() => edit.type === 'factory' ? 'theme-factory' : 'theme-workshop')
const editorSubtitle = computed(() => {
    if (!edit.row) return ''
    return edit.type === 'factory' ? `${edit.row.manager_name} 负责` : `${edit.row.type_label} · ${edit.row.director_name} 负责`
})
const hasChanges = computed(() => fieldDefs[edit.type].some((field) => String(form[field.key] ?? '').trim() !== String(edit.row?.[field.key] ?? '')))

function siteShort(id: string) { return String(id).slice(0, 2) }
function siteClass(id: string) { return id === 'SZ-F01' ? 'site-sz' : id === 'EZ-F01' ? 'site-ez' : 'site-xa' }
function regionLabel(id: string) { return id === 'SZ-F01' ? '深圳' : id === 'EZ-F01' ? '鄂州' : '西安' }
function workshopsOf(factoryId: string) { return state.workshops.filter((item: any) => item.factory_id === factoryId) }

async function load() {
    state.loading = true
    try {
        const res = await getOrganization()
        state.profile = res.data.profile
        state.factories = res.data.factories
        state.workshops = res.data.workshops
    } finally {
        state.loading = false
    }
}
function resetForm() {
    for (const key of Object.keys(form)) delete form[key]
}
function openFactory(row: any) {
    if (!canEdit.value) return
    resetForm()
    edit.type = 'factory'
    edit.row = { ...row }
    Object.assign(form, { factory_id: row.factory_id, factory_name: row.factory_name, manager_name: row.manager_name })
    edit.visible = true
    nextTick(() => formRef.value?.clearValidate())
}
function openWorkshop(row: any, factory: any) {
    if (!canEdit.value) return
    resetForm()
    edit.type = 'workshop'
    edit.row = { ...row, factory_name: factory.factory_name }
    Object.assign(form, { workshop_id: row.workshop_id, factory_id: row.factory_id, director_name: row.director_name, address: row.address, phone: row.phone })
    edit.visible = true
    nextTick(() => formRef.value?.clearValidate())
}
function collectChanges() {
    return fieldDefs[edit.type]
        .map((field) => ({ ...field, old: String(edit.row?.[field.key] ?? ''), new: String(form[field.key] ?? '').trim() }))
        .filter((field) => field.old !== field.new)
}
async function submitEdit() {
    if (!canEdit.value) return ElMessage.warning('仅超级管理员可以修改组织信息。')
    if (!formRef.value) return
    const valid = await formRef.value.validate().catch(() => false)
    if (!valid) return
    const changes = collectChanges()
    if (!changes.length) return ElMessage.info('没有修改任何信息。')
    warning.type = edit.type
    warning.target = edit.type === 'factory' ? `${form.factory_id} · ${edit.row.factory_name}` : `${form.workshop_id} · ${edit.row.type_label}`
    warning.changes = changes
    warning.visible = true
}
async function confirmSave() {
    if (warning.saving) return
    warning.saving = true
    try {
        if (warning.type === 'factory') {
            await saveFactory({ factory_id: form.factory_id, factory_name: form.factory_name.trim(), manager_name: form.manager_name.trim() })
        } else {
            await saveWorkshop({ workshop_id: form.workshop_id, director_name: form.director_name.trim(), address: form.address.trim(), phone: form.phone.trim() })
        }
        warning.visible = false
        edit.visible = false
        await load()
    } catch (e) {
        // 全局 axios 拦截器显示服务器返回的中文原因；保留弹窗允许用户检查后重试。
    } finally {
        warning.saving = false
    }
}

onMounted(load)
</script>

<style scoped lang="scss">
.organization-page { color:#172033; }
.access-chip { display:inline-flex; align-items:center; gap:5px; }
.access-chip svg { width:13px; height:13px; }
.access-chip.can-edit { color:#0f766e; background:#ecfdf5; border-color:#ccfbf1; }
.access-chip.read-only { color:#64748b; background:#f8fafc; }

.network-band { position:relative; display:flex; align-items:center; gap:20px; margin-top:18px; padding:18px 28px; min-height:132px; border-radius:16px; overflow:hidden; color:#eaf4ff; background:radial-gradient(circle at 84% 0%,rgba(96,165,250,.27),transparent 34%),radial-gradient(circle at 18% 130%,rgba(45,212,191,.2),transparent 36%),linear-gradient(112deg,#0c1e35 0%,#113a5c 56%,#18365a 100%); box-shadow:0 14px 34px rgba(13,37,64,.16); }
.network-band::after { content:''; position:absolute; right:23%; top:-70px; width:230px; height:230px; border:1px solid rgba(147,197,253,.09); border-radius:50%; pointer-events:none; }
.network-art { width:190px; flex:0 0 190px; height:100px; margin-left:-8px; }
.network-art svg { width:100%; height:100%; overflow:visible; }
.network-copy { position:relative; z-index:1; flex:1; min-width:230px; }
.network-kicker { display:block; color:#7dd3fc; font:600 10px/1.4 var(--aero-font-numeric); letter-spacing:1.75px; }
.network-copy h2 { margin:7px 0 5px; color:#fff; font-size:23px; line-height:1.35; letter-spacing:.3px; }
.network-copy p { margin:0; color:#a9c5dd; font-size:12.5px; }
.network-metrics { position:relative; z-index:1; display:flex; align-items:stretch; gap:0; }
.network-metric { min-width:92px; padding:2px 20px; border-left:1px solid rgba(186,220,255,.15); }
.network-metric span { display:block; color:#9ab9d3; font-size:11.5px; white-space:nowrap; }
.network-metric strong { display:block; margin-top:3px; color:#fff; font:600 30px/1.25 var(--aero-font-numeric); }

.site-grid { display:grid; grid-template-columns:repeat(3,minmax(0,1fr)); gap:16px; margin-top:16px; align-items:stretch; }
.site-card { --site:#2563eb; --site-second:#4f46e5; --site-soft:#eff6ff; --site-border:#dbeafe; position:relative; display:flex; flex-direction:column; min-width:0; padding:20px 18px 18px; border:1px solid #e2eaf4; border-radius:16px; background:#fff; overflow:hidden; box-shadow:0 6px 22px rgba(15,35,60,.04); }
.site-card::before { content:''; position:absolute; top:0; left:0; right:0; height:3px; background:linear-gradient(90deg,var(--site),var(--site-second),transparent); }
.site-card::after { content:''; position:absolute; top:-56px; right:-40px; width:150px; height:150px; border-radius:50%; background:radial-gradient(circle,var(--site-soft) 0,transparent 68%); opacity:.9; pointer-events:none; }
.site-sz { --site:#2563eb; --site-second:#38bdf8; --site-soft:#eff6ff; --site-border:#dbeafe; }
.site-ez { --site:#0d9488; --site-second:#2dd4bf; --site-soft:#ecfdf5; --site-border:#ccfbf1; }
.site-xa { --site:#7c3aed; --site-second:#818cf8; --site-soft:#f5f3ff; --site-border:#ede9fe; }
.site-head { position:relative; z-index:1; display:flex; align-items:center; justify-content:space-between; gap:8px; }
.site-brand { display:flex; align-items:center; gap:9px; }
.site-mark { display:inline-flex; align-items:center; justify-content:center; width:42px; height:36px; border-radius:10px; color:#fff; background:linear-gradient(135deg,var(--site),var(--site-second)); box-shadow:0 6px 13px color-mix(in srgb,var(--site) 25%,transparent); font:700 13px/1 var(--aero-font-numeric); letter-spacing:.8px; }
.site-code-wrap { display:flex; flex-direction:column; gap:1px; }
.site-code { color:#64748b; font-size:11px; font-weight:600; }
.site-region { color:#1e293b; font-size:13px; font-weight:700; }
.site-edit-btn { display:inline-flex; align-items:center; gap:4px; height:28px; padding:0 9px; border:1px solid var(--site-border); border-radius:7px; background:var(--site-soft); color:var(--site); font:inherit; font-size:11.5px; cursor:pointer; transition:transform .16s ease, box-shadow .16s ease, background .16s ease; }
.site-edit-btn:hover { background:#fff; box-shadow:0 4px 10px color-mix(in srgb,var(--site) 17%,transparent); transform:translateY(-1px); }
.site-edit-btn svg { width:13px; height:13px; }
.site-title-row { position:relative; z-index:1; display:flex; align-items:flex-start; justify-content:space-between; gap:8px; margin-top:14px; }
.site-title-row h2 { margin:0; color:#14243a; font-size:23px; font-weight:700; line-height:1.35; letter-spacing:.2px; }
.site-manager { display:flex; align-items:center; gap:7px; margin-top:6px; color:#64748b; font-size:12px; }
.manager-label { padding:2px 6px; border-radius:4px; background:#f1f5f9; color:#64748b; font-size:10.5px; }
.site-manager strong { color:#334155; font-size:12.5px; font-weight:600; }
.site-pulse { display:inline-flex; align-items:center; gap:5px; flex:0 0 auto; padding:4px 7px; margin-top:3px; border-radius:999px; background:var(--site-soft); color:var(--site); font-size:10.5px; white-space:nowrap; }
.site-pulse i { width:5px; height:5px; border-radius:50%; background:var(--site); box-shadow:0 0 0 3px color-mix(in srgb,var(--site) 13%,transparent); }
.site-metrics { display:grid; grid-template-columns:repeat(3,1fr); margin-top:14px; border:1px solid #eaf0f6; border-radius:10px; background:#f8fbfe; overflow:hidden; }
.site-metrics > div { padding:10px 10px 9px; border-right:1px solid #eaf0f6; }
.site-metrics > div:last-child { border-right:0; }
.site-metrics span { display:block; color:#7b899b; font-size:10.5px; }
.site-metrics strong { display:block; margin-top:2px; color:#18293f; font-size:22px; font-weight:600; line-height:1.25; }
.site-metrics small { margin-left:3px; color:#6b7a8f; font:400 11px/1 var(--aero-font-sans); }
.workshop-heading { display:flex; align-items:center; justify-content:space-between; margin:15px 1px 8px; color:#475569; font-size:12px; font-weight:600; }
.workshop-heading em { color:#8a98aa; font-style:normal; font-size:11px; font-weight:400; }
.workshop-list { display:flex; flex-direction:column; gap:9px; flex:1; }
.workshop-tile { --unit:#2563eb; --unit-soft:#eff6ff; display:flex; flex-direction:column; flex:1; padding:12px 12px 11px; border:1px solid #e6edf5; border-left:3px solid var(--unit); border-radius:10px; background:linear-gradient(135deg,#fff 0%,#fbfdff 100%); transition:transform .18s ease, border-color .18s ease, box-shadow .18s ease; }
.workshop-tile:hover { transform:translateY(-1px); border-color:color-mix(in srgb,var(--unit) 28%,#e6edf5); box-shadow:0 5px 13px rgba(25,55,87,.065); }
.workshop-tile.is-assembly { --unit:#2563eb; --unit-soft:#eff6ff; }
.workshop-tile.is-parts { --unit:#0d9488; --unit-soft:#ecfdf5; }
.workshop-top { display:flex; align-items:center; justify-content:space-between; }
.workshop-identity { display:flex; align-items:center; gap:8px; min-width:0; }
.workshop-icon { display:inline-flex; align-items:center; justify-content:center; width:30px; height:30px; flex:0 0 30px; border-radius:8px; background:var(--unit-soft); color:var(--unit); }
.workshop-icon svg { width:19px; height:19px; }
.workshop-type { display:block; color:#6b7a8f; font-size:10.5px; line-height:1.35; }
.workshop-id { display:block; color:#1e2f46; font-size:14px; line-height:1.35; letter-spacing:.1px; }
.mini-edit { display:inline-flex; align-items:center; justify-content:center; width:26px; height:26px; border:1px solid transparent; border-radius:6px; color:#8a99ac; background:transparent; cursor:pointer; transition:all .16s ease; }
.mini-edit:hover { border-color:var(--site-border); background:var(--site-soft); color:var(--site); }
.mini-edit svg { width:13px; height:13px; }
.workshop-people { display:flex; align-items:center; gap:6px; margin-top:10px; flex-wrap:wrap; }
.people-avatar { display:inline-flex; align-items:center; justify-content:center; width:22px; height:22px; border-radius:7px; background:#f1f5f9; color:#64748b; }
.people-avatar svg { width:15px; height:15px; }
.workshop-people > div { display:flex; align-items:baseline; gap:5px; min-width:0; }
.workshop-people > div span { color:#8a99ac; font-size:10.5px; white-space:nowrap; }
.workshop-people > div strong { color:#334155; font-size:12px; font-weight:600; }
.phone-pill { display:inline-flex; align-items:center; gap:4px; margin-left:auto; padding:3px 6px; border-radius:5px; background:#f8fafc; color:#66758a; font:500 10.5px/1.25 var(--aero-font-numeric); white-space:nowrap; }
.phone-pill svg { width:12px; height:12px; }
.workshop-address { display:flex; align-items:flex-start; gap:5px; margin-top:8px; color:#6b7a8f; font-size:11.5px; line-height:1.55; }
.workshop-address svg { width:14px; height:14px; flex:0 0 14px; margin-top:1px; color:#8a99ac; }
.workshop-foot { display:flex; align-items:center; flex-wrap:wrap; gap:6px; margin-top:9px; padding-top:8px; border-top:1px dashed #e8eef6; }
.worker-pill,.cap-pill { display:inline-flex; align-items:center; padding:3px 6px; border-radius:5px; font-size:10.5px; line-height:1.35; white-space:nowrap; }
.worker-pill { gap:4px; background:var(--site-soft); color:var(--site); }
.worker-pill i { width:4px; height:4px; border-radius:50%; background:currentColor; }
.cap-pill { background:#f8fafc; color:#64748b; }
.org-boundary { display:flex; align-items:center; gap:8px; margin-top:14px; padding:0 4px; color:#7c8da2; font-size:11.5px; line-height:1.6; }
.org-boundary strong { margin-right:5px; color:#52647b; font-weight:600; }
.boundary-icon { display:inline-flex; align-items:center; justify-content:center; width:23px; height:23px; flex:0 0 23px; border-radius:7px; background:#edf4fb; color:#5e85ae; }
.boundary-icon svg { width:15px; height:15px; }

.editor-head { margin:-24px -20px 0; padding:21px 24px 19px; color:#fff; background:linear-gradient(125deg,#0c1e35,#184671); }
.theme-workshop .editor-head { background:linear-gradient(125deg,#0b2233,#0f514d); }
.editor-top { display:flex; align-items:center; justify-content:space-between; gap:10px; }
.editor-kicker { color:#7dd3fc; font:600 10px/1.4 var(--aero-font-numeric); letter-spacing:1.45px; }
.editor-close { width:28px; height:28px; border:0; border-radius:8px; background:rgba(255,255,255,.1); color:#e0f2fe; font-size:21px; line-height:1; cursor:pointer; }
.editor-close:hover { background:rgba(255,255,255,.18); }
.editor-close:disabled { opacity:.45; cursor:not-allowed; }
.editor-identity { display:flex; align-items:center; gap:11px; margin-top:17px; }
.editor-glyph { display:inline-flex; align-items:center; justify-content:center; width:43px; height:43px; flex:0 0 43px; border-radius:11px; border:1px solid rgba(255,255,255,.16); background:rgba(255,255,255,.09); color:#bae6fd; }
.theme-workshop .editor-glyph { color:#99f6e4; }
.editor-glyph svg { width:25px; height:25px; }
.editor-identity h2 { margin:0; color:#fff; font-size:20px; line-height:1.4; font-weight:600; }
.editor-identity p { margin:4px 0 0; color:#b9d3e9; font-size:11.5px; }
.editor-body { padding:22px 4px 10px; }
.org-form :deep(.el-form-item) { margin-bottom:19px; }
.org-form :deep(.el-form-item__label) { height:auto; margin-bottom:7px; padding:0; color:#46566c; font-size:12.5px; font-weight:600; line-height:1.4; }
.org-form :deep(.el-input__wrapper),.org-form :deep(.el-textarea__inner) { border-radius:8px; box-shadow:0 0 0 1px #dce5ef inset; background:#fbfdff; }
.org-form :deep(.el-input__wrapper) { min-height:38px; padding:0 11px; }
.org-form :deep(.el-input__inner) { color:#1e2f46; font-size:13px; }
.org-form :deep(.el-textarea__inner) { padding:9px 11px; color:#1e2f46; font:inherit; font-size:13px; line-height:1.6; }
.org-form :deep(.el-input__wrapper.is-focus),.org-form :deep(.el-textarea__inner:focus) { box-shadow:0 0 0 1px #60a5fa inset,0 0 0 3px rgba(96,165,250,.1); background:#fff; }
.editor-impact { display:flex; align-items:flex-start; gap:9px; margin-top:5px; padding:11px 12px; border:1px solid #dcebf7; border-radius:9px; background:#f3f9ff; }
.editor-impact > span { display:inline-flex; align-items:center; justify-content:center; width:20px; height:20px; flex:0 0 20px; border-radius:6px; background:#dbeeff; color:#2874b8; }
.editor-impact svg { width:15px; height:15px; }
.editor-impact strong { display:block; color:#375a7d; font-size:11.5px; line-height:1.5; }
.editor-impact p { margin:2px 0 0; color:#65809a; font-size:11.5px; line-height:1.65; }
.editor-foot { display:flex; align-items:center; justify-content:space-between; gap:12px; margin-top:18px; padding-top:16px; border-top:1px solid #eaf0f6; }
.dirty-note { display:inline-flex; align-items:center; gap:5px; color:#8b99aa; font-size:11px; white-space:nowrap; }
.dirty-note i { width:5px; height:5px; border-radius:50%; background:#b9c4d2; }
.dirty-note.active { color:#b56f12; }
.dirty-note.active i { background:#f59e0b; box-shadow:0 0 0 3px rgba(245,158,11,.12); }
.editor-foot > div { display:flex; gap:6px; }
.editor-foot :deep(.el-button) { height:34px; border-radius:7px; font-size:12.5px; }
.btn-arrow { margin-left:4px; }

:global(.org-warning-dialog) { padding:0; border-radius:17px; overflow:hidden; background:#fff; box-shadow:0 25px 70px rgba(15,23,42,.24); }
:global(.org-warning-dialog .el-dialog__header) { display:none; }
:global(.org-warning-dialog .el-dialog__body) { padding:0; }
.warn-hero { display:flex; align-items:center; gap:14px; padding:24px 26px 22px; background:radial-gradient(circle at 92% -15%,rgba(251,191,36,.25),transparent 46%),linear-gradient(122deg,#fffaf1,#fffdf8); border-bottom:1px solid #f4e8d5; }
.warn-icon { display:inline-flex; align-items:center; justify-content:center; width:48px; height:48px; flex:0 0 48px; border-radius:14px; background:#fff0d3; color:#d88717; box-shadow:0 0 0 5px rgba(253,230,138,.22); }
.warn-icon svg { width:27px; height:27px; }
.warn-kicker { color:#b48b52; font:600 9.5px/1.4 var(--aero-font-numeric); letter-spacing:1.55px; }
.warn-hero h2 { margin:4px 0 2px; color:#342514; font-size:19px; line-height:1.4; }
.warn-hero p { margin:0; color:#887256; font-size:11.5px; }
.warn-body { padding:20px 26px 24px; }
.change-preview { border:1px solid #e7edf4; border-radius:11px; overflow:hidden; background:#fbfdff; }
.change-title { display:flex; align-items:center; justify-content:space-between; padding:9px 12px; background:#f4f8fc; color:#57697e; font-size:11.5px; font-weight:600; }
.change-title em { display:inline-flex; align-items:center; height:19px; padding:0 6px; border-radius:4px; background:#e5effa; color:#3a6b9e; font-style:normal; font-size:10.5px; }
.change-line { display:flex; align-items:flex-start; gap:11px; padding:11px 12px; border-top:1px solid #e9f0f6; }
.change-label { width:62px; flex:0 0 62px; padding-top:3px; color:#75869b; font-size:11.5px; }
.change-values { display:flex; align-items:center; flex:1; flex-wrap:wrap; gap:6px; min-width:0; }
.change-values del { max-width:100%; padding:2px 6px; border-radius:4px; background:#fff0ee; color:#c5544a; text-decoration:line-through; font-size:12px; line-height:1.55; overflow-wrap:anywhere; }
.change-values svg { width:15px; height:15px; flex:0 0 15px; color:#99a9ba; }
.change-values ins { max-width:100%; padding:2px 6px; border-radius:4px; background:#e9f9f1; color:#087f66; text-decoration:none; font-size:12px; line-height:1.55; overflow-wrap:anywhere; }
.warn-notice { display:flex; align-items:flex-start; gap:9px; margin-top:14px; padding:11px 12px; border:1px solid #f9e2bd; border-radius:9px; background:#fff9ee; }
.warn-notice > span { display:inline-flex; align-items:center; justify-content:center; width:22px; height:22px; flex:0 0 22px; border-radius:6px; background:#ffe9c2; color:#c67d12; }
.warn-notice svg { width:16px; height:16px; }
.warn-notice strong { display:block; color:#855b1f; font-size:11.5px; line-height:1.5; }
.warn-notice p { margin:2px 0 0; color:#9d7f50; font-size:11.5px; line-height:1.65; }
.warn-actions { display:flex; justify-content:flex-end; gap:8px; margin-top:20px; }
.warn-cancel,.warn-confirm { display:inline-flex; align-items:center; justify-content:center; gap:6px; height:36px; padding:0 16px; border-radius:8px; font:inherit; font-size:12.5px; font-weight:500; cursor:pointer; transition:all .16s ease; }
.warn-cancel { border:1px solid #dce6f0; background:#fff; color:#52647b; }
.warn-cancel:hover:not(:disabled) { background:#f8fafc; border-color:#c9d6e5; }
.warn-confirm { min-width:113px; border:1px solid #d99524; background:linear-gradient(135deg,#f0aa36,#df8b1a); color:#fff; box-shadow:0 5px 13px rgba(217,139,26,.24); }
.warn-confirm:hover:not(:disabled) { box-shadow:0 7px 17px rgba(217,139,26,.32); transform:translateY(-1px); }
.warn-confirm:disabled,.warn-cancel:disabled { opacity:.6; cursor:not-allowed; }
.warn-confirm svg { width:16px; height:16px; }

@media(max-width:1180px){ .network-band{flex-wrap:wrap;gap:12px 20px;} .network-metrics{flex:1 1 100%;justify-content:space-between;padding-top:11px;border-top:1px solid rgba(186,220,255,.12);} .network-metric{flex:1;min-width:0;padding:0 12px;} .site-grid{grid-template-columns:1fr;} .site-card{padding:20px 22px;} .workshop-list{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));} }
@media(max-width:760px){ .network-band{padding:17px 18px;}.network-art{width:140px;flex-basis:140px;}.network-copy{min-width:150px;}.network-copy h2{font-size:19px;} .network-metric{padding:0 9px;} .network-metric strong{font-size:25px;} .site-grid{gap:12px;} .site-card{padding:17px 14px;} .workshop-list{grid-template-columns:1fr;} .site-title-row h2{font-size:21px;} .editor-foot{align-items:flex-start;flex-direction:column;} .editor-foot>div{width:100%;justify-content:flex-end;} .warn-hero{padding:20px 19px 18px;} .warn-body{padding:17px 19px 20px;} }
@media(prefers-reduced-motion:reduce){ .site-edit-btn,.workshop-tile,.warn-confirm{transition:none!important;} }
</style>
