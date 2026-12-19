<template>
    <div class="drone-page workers-page" v-loading="state.loading">
        <PageHero :kicker="isResignedView ? 'PEOPLE & ORGANIZATION · OFFBOARDED' : 'PEOPLE & ORGANIZATION · WORKFORCE'" :title="isResignedView ? '离职员工' : '工人信息'" :subtitle="isResignedView ? '已办理离职的员工档案 · 可按条件进一步筛选' : '员工档案统一管理 · 入职日期、离职日期与在职状态可筛选'">
            <span class="hero-chip"><i></i>{{ activeCount }} 名在职</span>
            <span class="hero-chip">{{ resignedCount }} 名离职</span>
            <span class="hero-chip">{{ state.list.length }} 份档案</span>
        </PageHero>

        <div v-if="!state.profile.canWrite" class="readonly-tip"><span class="readonly-icon">i</span>当前登录身份为「{{ state.profile.username }}」，仅可查看员工档案；新增、编辑、离职入口已隐藏。</div>

        <section class="worker-overview">
            <article v-for="(f, i) in state.factorySummary" :key="f.factory_id" class="worker-stat" :class="'ws-' + i">
                <span class="worker-stat-icon"><svg viewBox="0 0 24 24" fill="none"><circle cx="12" cy="8.2" r="3.4" stroke="currentColor" stroke-width="1.6" /><path d="M4.8 20c.3-4 3.1-6.2 7.2-6.2s6.9 2.2 7.2 6.2" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg></span>
                <div><small>{{ f.factory_name }} · 在职员工</small><strong class="mono-number">{{ f.active_count }}<em>名</em></strong></div>
                <span class="worker-stat-note"><i></i>另有 {{ f.resigned_count }} 名离职 · 档案保留</span>
            </article>
        </section>

        <section class="drone-surface workers-table-card">
            <header class="table-top">
                <div>
                    <div class="heading-line"><h2>{{ isResignedView ? '离职员工档案' : '员工档案' }}</h2><span class="result-badge">筛选 <b>{{ filtered.length }}</b> 名<em>在职 {{ filteredActiveCount }} · 离职 {{ filteredResignedCount }}</em></span></div>
                    <p>在职状态、入职日期与离职日期均由数据库保存；离职只变更状态，不删除档案</p>
                </div>
                <div class="table-actions">
                    <button type="button" class="icon-button" aria-label="刷新员工列表" @click="load"><svg viewBox="0 0 20 20" fill="none"><path d="M16 7.5A6.5 6.5 0 1 0 16.2 12" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /><path d="M16 4v3.8h-3.8" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" /></svg></button>
                    <el-button v-if="isResignedView" @click="goWorkers">工人信息<span class="action-count">{{ state.list.length }}</span></el-button>
                    <el-button v-else @click="goResigned">离职员工<span class="action-count">{{ resignedCount }}</span></el-button>
                    <el-button v-if="state.profile.canWrite && !isResignedView" type="primary" @click="openCreate"><span class="plus">+</span> 新增工人</el-button>
                </div>
            </header>

            <div class="worker-filters filter-toolbar-surface">
                <div class="worker-filter-row">
                    <div class="worker-filter-grid">
                        <el-input v-model="state.keyword" clearable placeholder="姓名 / 工种">
                            <template #prefix><svg class="input-icon" viewBox="0 0 20 20" fill="none"><circle cx="8.8" cy="8.8" r="5.3" stroke="currentColor" stroke-width="1.5" /><path d="m13 13 3.3 3.3" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg></template>
                        </el-input>
                        <el-input v-model="state.workerId" clearable placeholder="职工号" />
                        <el-select v-model="state.gender" placeholder="性别"><el-option label="全部性别" value="" /><el-option label="男" value="男" /><el-option label="女" value="女" /></el-select>
                        <el-select v-model="state.status" placeholder="在职状态"><el-option label="全部状态" value="" /><el-option label="在职" value="在职" /><el-option label="离职" value="离职" /></el-select>
                        <el-select v-model="state.factory" placeholder="所属工厂"><el-option label="全部工厂" value="" /><el-option label="深圳工厂" value="SZ-F01" /><el-option label="鄂州工厂" value="EZ-F01" /><el-option label="西安工厂" value="XA-F01" /></el-select>
                        <el-select v-model="state.workshop" placeholder="所属车间"><el-option label="全部车间" value="" /><el-option v-for="w in workshopOptions" :key="w.workshop_id" :label="`${w.workshop_id} · ${w.factory_name}`" :value="w.workshop_id" /></el-select>
                        <el-date-picker v-model="state.hireRange" class="filter-date" type="daterange" value-format="YYYY-MM-DD" start-placeholder="入职日期起" end-placeholder="入职日期止" range-separator="→" :unlink-panels="true" clearable />
                        <el-date-picker v-model="state.leaveRange" class="filter-date" type="daterange" value-format="YYYY-MM-DD" start-placeholder="离职日期起" end-placeholder="离职日期止" range-separator="→" :unlink-panels="true" clearable />
                    </div>
                    <ResetFiltersButton :disabled="activeFilterCount === 0" :count="activeFilterCount" @click="clearFilters" />
                </div>
            </div>

            <el-table :data="paged" class="worker-table" :empty-text="'没有符合条件的员工'">
                <template #empty><div class="filter-empty"><strong>没有匹配的员工</strong><span>试试调整状态、入职日期范围或其他筛选条件。</span><br /><button type="button" @click="clearFilters">清除筛选</button></div></template>
                <el-table-column label="职工号" width="93"><template #default="{ row }"><span class="worker-id mono-number">{{ row.worker_id }}</span></template></el-table-column>
                <el-table-column label="姓名" min-width="122">
                    <template #default="{ row }"><span class="name-cell"><span class="person-name">{{ row.worker_name }}</span><button type="button" class="copy-name-btn" :aria-label="'复制姓名：' + row.worker_name" :title="'复制姓名：' + row.worker_name" @click.stop="copyName(row.worker_name)"><svg viewBox="0 0 20 20" fill="none" aria-hidden="true"><rect x="7" y="7" width="8.5" height="8.5" rx="1.5" stroke="currentColor" stroke-width="1.4" /><path d="M12.5 7V5.6A1.6 1.6 0 0 0 10.9 4H5.6A1.6 1.6 0 0 0 4 5.6v5.3A1.6 1.6 0 0 0 5.6 12.5H7" stroke="currentColor" stroke-width="1.4" /></svg></button></span></template>
                </el-table-column>
                <el-table-column label="性别" width="64" align="center"><template #default="{ row }"><span class="gender-pill" :class="row.gender === '女' ? 'female' : 'male'">{{ row.gender }}</span></template></el-table-column>
                <el-table-column label="年龄" width="67" align="center"><template #default="{ row }"><span class="age-text mono-number">{{ row.age }}<small>岁</small></span></template></el-table-column>
                <el-table-column label="工种" min-width="116"><template #default="{ row }"><span class="job-tag" :class="jobClass(row.job_type)">{{ row.job_type }}</span></template></el-table-column>
                <el-table-column label="所属车间" min-width="180">
                    <template #default="{ row }"><div class="workshop-cell"><span><b class="mono-number">{{ row.workshop_id }}</b> · {{ workshopType(row.workshop_id) }}</span><small>{{ row.factory_name }} · 主任 {{ row.director_name }}</small></div></template>
                </el-table-column>
                <el-table-column label="在职状态" width="86"><template #default="{ row }"><span class="status-tag" :class="row.employment_status === '在职' ? 'active' : 'resigned'"><i></i>{{ row.employment_status }}</span></template></el-table-column>
                <el-table-column label="入职日期" width="106"><template #default="{ row }"><span class="date-text mono-number">{{ row.hire_date }}</span></template></el-table-column>
                <el-table-column label="离职日期" width="106"><template #default="{ row }"><span class="date-text mono-number leave-date" :class="{ empty: !row.leave_date, 'is-left': !!row.leave_date }">{{ row.leave_date || '—' }}</span></template></el-table-column>
                <el-table-column v-if="showActionColumn" label="操作" width="112" fixed="right" align="right">
                    <template #default="{ row }">
                        <template v-if="state.profile.canEditWorkers">
                            <button type="button" class="row-link" @click="openEdit(row)">编辑</button>
                            <span v-if="state.profile.canResignWorkers && row.employment_status === '在职'" class="row-sep">|</span>
                        </template>
                        <button v-if="state.profile.canResignWorkers && row.employment_status === '在职'" type="button" class="row-link resign-link" @click="openResign(row)">离职</button>
                        <span v-if="!state.profile.canEditWorkers && !(state.profile.canResignWorkers && row.employment_status === '在职')" class="row-link locked">—</span>
                    </template>
                </el-table-column>
            </el-table>
            <footer class="table-footer"><span>共 {{ filtered.length }} 条 · 每页 {{ pagination.size }} 条{{ state.profile.canWrite ? ' · 新增、编辑、离职均自动写入审计日志' : '' }}</span><el-pagination v-model:current-page="pagination.page" v-model:page-size="pagination.size" background layout="sizes, prev, pager, next" :page-sizes="[10, 20, 50, 100]" :total="filtered.length" /></footer>
        </section>

        <!-- 新增/编辑：标准两列表单，字段级校验 -->
        <el-dialog v-model="dialog.visible" width="580px" align-center destroy-on-close :close-on-click-modal="false" class="worker-edit-dialog" @opened="focusNameInput">
            <template #header>
                <div class="worker-dialog-title">
                    <span class="dialog-mark" :class="{ editing: !dialog.isNew }">
                        <svg v-if="dialog.isNew" viewBox="0 0 24 24" fill="none"><circle cx="12" cy="8" r="3.3" stroke="currentColor" stroke-width="1.6" /><path d="M5.2 19c.5-3.6 3.1-5.5 6.8-5.5s6.3 1.9 6.8 5.5M19 7v6M16 10h6" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg>
                        <svg v-else viewBox="0 0 24 24" fill="none"><path d="M4 16.8 15.6 5.2a1.8 1.8 0 0 1 2.6 2.6L6.6 19.4 4 20l.4-2.5-.4-.7Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round" /><path d="m13.4 7.4 3.2 3.2M4 20h16" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg>
                    </span>
                    <div>
                        <h3>{{ dialog.isNew ? '新增工人' : '编辑工人信息' }}<span v-if="!dialog.isNew" class="dialog-status" :class="dialog.form.employment_status === '在职' ? 'active' : 'resigned'">{{ dialog.form.employment_status }}</span></h3>
                        <p>{{ dialog.isNew ? '填写基本资料，保存后默认状态为在职' : '职工号为主键不可修改；离职请使用列表中的“离职”操作' }}</p>
                    </div>
                </div>
            </template>
            <el-form ref="workerFormRef" :model="dialog.form" :rules="workerRules" label-position="top" class="worker-form" size="large" @submit.prevent>
                <div class="form-section-title"><span>基本资料</span><em>* 为必填项</em></div>
                <div class="form-grid">
                    <el-form-item label="职工号" prop="worker_id">
                        <el-input v-model="dialog.form.worker_id" :disabled="!dialog.isNew" maxlength="6" placeholder="例如 261022" />
                        <div class="field-hint">{{ dialog.isNew ? '6位数字，保存后不可修改' : '职工号是主键，不可修改' }}</div>
                    </el-form-item>
                    <el-form-item label="姓名" prop="worker_name"><el-input ref="nameInputRef" v-model="dialog.form.worker_name" maxlength="30" placeholder="请输入工人姓名" /></el-form-item>
                    <el-form-item label="性别" prop="gender"><el-radio-group v-model="dialog.form.gender" class="gender-radio"><el-radio-button value="男">男</el-radio-button><el-radio-button value="女">女</el-radio-button></el-radio-group></el-form-item>
                    <el-form-item label="年龄" prop="age"><el-input v-model.number="dialog.form.age" class="age-input" type="number" min="18" max="65" inputmode="numeric" placeholder="请输入年龄"><template #suffix>岁</template></el-input></el-form-item>
                    <el-form-item label="所属车间" prop="workshop_id"><el-select v-model="dialog.form.workshop_id" placeholder="请选择车间" style="width:100%"><el-option v-for="w in state.workshops" :key="w.workshop_id" :label="`${w.workshop_id} · ${w.factory_name}`" :value="w.workshop_id" /></el-select></el-form-item>
                    <el-form-item label="工种" prop="job_type"><el-select v-model="dialog.form.job_type" filterable allow-create default-first-option style="width:100%" placeholder="请选择工种"><el-option v-for="job in state.jobTypes" :key="job" :label="job" :value="job" /></el-select><div class="field-hint">可直接输入新的工种名称</div></el-form-item>
                    <el-form-item label="入职日期" prop="hire_date"><el-date-picker v-model="dialog.form.hire_date" type="date" value-format="YYYY-MM-DD" format="YYYY-MM-DD" placeholder="选择入职日期" :disabled-date="disableHireDate" style="width:100%" /><div class="field-hint">不能晚于今天{{ dialog.form.leave_date ? '或离职日期' : '' }}</div></el-form-item>
                    <el-form-item v-if="!dialog.isNew && dialog.form.employment_status === '离职'" label="离职日期"><el-input v-model="dialog.form.leave_date" disabled /><div class="field-hint">离职日期由离职办理生成</div></el-form-item>
                </div>
            </el-form>
            <template #footer>
                <div class="worker-dialog-footer">
                    <span class="save-tip"><i>✓</i>保存后自动写入审计日志</span>
                    <div class="footer-actions"><el-button @click="dialog.visible = false">取消</el-button><el-button type="primary" :loading="dialog.saving" @click="save">{{ dialog.isNew ? '确认新增' : '保存修改' }}</el-button></div>
                </div>
            </template>
        </el-dialog>

        <!-- 办理离职：保留档案，只更新状态和离职日期 -->
        <el-dialog v-model="resign.visible" width="480px" align-center destroy-on-close :close-on-click-modal="false" class="worker-edit-dialog resign-dialog">
            <template #header>
                <div class="worker-dialog-title">
                    <span class="dialog-mark resigning"><svg viewBox="0 0 24 24" fill="none"><circle cx="10" cy="8" r="3.3" stroke="currentColor" stroke-width="1.6" /><path d="M3.2 19c.5-3.6 3.1-5.5 6.8-5.5 2 0 3.7.4 5 1.2M16 11h6M19 8v6" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg></span>
                    <div><h3>办理离职</h3><p>档案不会被删除，办理后可在“离职员工”中查看</p></div>
                </div>
            </template>
            <div v-if="resign.row" class="resign-body">
                <div class="resign-person">
                    <div><strong>{{ resign.row.worker_name }} <small class="mono-number">{{ resign.row.worker_id }}</small></strong><span>{{ resign.row.factory_name }} · {{ resign.row.workshop_id }} · {{ resign.row.job_type }}</span></div>
                    <span class="status-tag active"><i></i>在职</span>
                </div>
                <div class="resign-time-row">
                    <div><small>入职日期</small><strong class="mono-number">{{ resign.row.hire_date }}</strong></div>
                    <span class="time-arrow">→</span>
                    <div class="resign-date-field"><label>离职日期 <em>*</em></label><el-date-picker v-model="resign.date" type="date" value-format="YYYY-MM-DD" format="YYYY-MM-DD" placeholder="选择离职日期" :disabled-date="disableResignDate" :clearable="false" style="width:100%" /></div>
                </div>
                <div class="resign-impact">
                    <div><span>1</span>员工状态更新为“离职”</div>
                    <div><span>2</span>记入离职日期，不计入在职人数</div>
                    <div><span>3</span>档案与历史操作记录继续保留</div>
                </div>
                <div v-if="resign.date && !resignValid" class="resign-error">离职日期需在入职日期与今天之间。</div>
            </div>
            <template #footer>
                <div class="worker-dialog-footer">
                    <span class="save-tip warning"><i>!</i>此操作将写入审计日志</span>
                    <div class="footer-actions"><el-button @click="resign.visible = false">取消</el-button><el-button type="warning" :loading="resign.saving" :disabled="!resignValid" @click="confirmResign">确认办理离职</el-button></div>
                </div>
            </template>
        </el-dialog>
    </div>
</template>

<script setup lang="ts">
import { computed, onActivated, onMounted, reactive, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { ElMessage, type FormInstance, type FormRules } from 'element-plus'
import router from '/@/router'
import PageHero from '/@/components/drone/PageHero.vue'
import ResetFiltersButton from '/@/components/drone/ResetFiltersButton.vue'
import { getWorkers, resignWorker, saveWorker } from '/@/api/drone'

const route = useRoute()
const isResignedView = computed(() => route.path.endsWith('/resignedWorkers'))
const defaultStatus = computed(() => (isResignedView.value ? '离职' : ''))

const state = reactive<any>({
    loading: true, profile: {}, list: [], workshops: [], factorySummary: [], jobTypes: [],
    keyword: '', workerId: '', gender: '', status: '', factory: '', workshop: '', hireRange: null, leaveRange: null,
})
const pagination = reactive({ page: 1, size: 10 })
const dialog = reactive<any>({ visible: false, saving: false, isNew: true, form: {} })
const resign = reactive<any>({ visible: false, saving: false, row: null, date: '' })
const workerFormRef = ref<FormInstance>()
const nameInputRef = ref<any>()

function localToday(): string {
    const d = new Date()
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`
}
function dateString(d: Date): string {
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`
}
function clearFilters() {
    state.keyword = ''
    state.workerId = ''
    state.gender = ''
    state.factory = ''
    state.workshop = ''
    state.hireRange = null
    state.leaveRange = null
    state.status = defaultStatus.value
    pagination.page = 1
}
let appliedPath = ''
function applyRoutePreset() {
    if (appliedPath === route.path) return
    appliedPath = route.path
    clearFilters()
}
applyRoutePreset()
watch(() => route.path, applyRoutePreset)

const workshopOptions = computed(() => state.workshops.filter((w: any) => !state.factory || w.factory_id === state.factory))
const activeFilterCount = computed(() => [
    state.keyword.trim(), state.workerId.trim(), state.gender,
    state.status !== defaultStatus.value ? state.status : '',
    state.factory, state.workshop,
    state.hireRange?.length ? 'hire' : '', state.leaveRange?.length ? 'leave' : '',
].filter(Boolean).length)
const activeCount = computed(() => state.list.filter((r: any) => r.employment_status === '在职').length)
const resignedCount = computed(() => state.list.filter((r: any) => r.employment_status === '离职').length)
const showActionColumn = computed(() => !!state.profile.canEditWorkers || (!!state.profile.canResignWorkers && !isResignedView.value))
const filtered = computed(() => {
    const kw = state.keyword.trim().toLowerCase()
    const idKw = state.workerId.trim()
    const hire = state.hireRange
    const leave = state.leaveRange
    return state.list.filter((row: any) => {
        if (kw && ![row.worker_name, row.job_type].join(' ').toLowerCase().includes(kw)) return false
        if (idKw && !String(row.worker_id).includes(idKw)) return false
        if (state.gender && row.gender !== state.gender) return false
        if (state.status && row.employment_status !== state.status) return false
        if (state.factory && row.factory_id !== state.factory) return false
        if (state.workshop && row.workshop_id !== state.workshop) return false
        if (hire?.length === 2 && !(row.hire_date >= hire[0] && row.hire_date <= hire[1])) return false
        if (leave?.length === 2 && (!row.leave_date || row.leave_date < leave[0] || row.leave_date > leave[1])) return false
        return true
    })
})
const filteredActiveCount = computed(() => filtered.value.filter((r: any) => r.employment_status === '在职').length)
const filteredResignedCount = computed(() => filtered.value.filter((r: any) => r.employment_status === '离职').length)
const paged = computed(() => filtered.value.slice((pagination.page - 1) * pagination.size, pagination.page * pagination.size))
watch(() => [state.keyword, state.workerId, state.gender, state.status, state.factory, state.workshop, state.hireRange?.join('|') || '', state.leaveRange?.join('|') || ''], () => (pagination.page = 1))
watch(() => pagination.size, () => (pagination.page = 1))
watch(() => state.factory, () => {
    if (state.workshop && !workshopOptions.value.some((w: any) => w.workshop_id === state.workshop)) state.workshop = ''
})

const workerRules: FormRules = {
    worker_id: [
        { required: true, message: '请输入职工号', trigger: 'blur' },
        { pattern: /^\d{6}$/, message: '职工号必须是6位数字', trigger: ['blur', 'change'] },
    ],
    worker_name: [
        { required: true, whitespace: true, message: '请输入姓名', trigger: 'blur' },
        { max: 30, message: '姓名不能超过30个字符', trigger: 'blur' },
    ],
    workshop_id: [{ required: true, message: '请选择所属车间', trigger: 'change' }],
    age: [{
        validator: (_rule: any, value: any, callback: any) => {
            const n = Number(value)
            if (value === '' || value === null || Number.isNaN(n)) callback(new Error('请输入年龄'))
            else if (!Number.isInteger(n) || n < 18 || n > 65) callback(new Error('年龄需为18～65岁的整数'))
            else callback()
        },
        trigger: ['blur', 'change'],
    }],
    gender: [{ required: true, message: '请选择性别', trigger: 'change' }],
    job_type: [{ required: true, whitespace: true, message: '请选择或填写工种', trigger: 'change' }],
    hire_date: [
        { required: true, message: '请选择入职日期', trigger: 'change' },
        {
            validator: (_rule: any, value: string, callback: any) => {
                if (!value) callback(new Error('请选择入职日期'))
                else if (value > localToday()) callback(new Error('入职日期不能晚于今天'))
                else if (dialog.form.leave_date && value > dialog.form.leave_date) callback(new Error('入职日期不能晚于离职日期'))
                else callback()
            },
            trigger: 'change',
        },
    ],
}

function workshopType(id: string) {
    return ['101', '201', '301'].includes(String(id).slice(-3)) ? '整机总装' : '综合零部件'
}
function jobClass(job: string) {
    if (job.includes('质检')) return 'qa'
    if (job.includes('测试') || job.includes('调试')) return 'test'
    if (job.includes('装配') || job.includes('焊')) return 'assemble'
    return 'other'
}
function goResigned() { router.push('/admin/drone/resignedWorkers') }
function goWorkers() { router.push('/admin/drone/workers') }
function focusNameInput() { nameInputRef.value?.focus() }
function disableHireDate(d: Date) {
    const s = dateString(d)
    return s > localToday() || !!(dialog.form.leave_date && s > dialog.form.leave_date)
}
function disableResignDate(d: Date) {
    const s = dateString(d)
    return s > localToday() || !!(resign.row?.hire_date && s < resign.row.hire_date)
}
async function load() {
    state.loading = true
    try {
        const res = await getWorkers()
        state.profile = res.data.profile
        state.list = res.data.list
        state.workshops = res.data.workshops
        state.factorySummary = res.data.factorySummary
        state.jobTypes = res.data.jobTypes
        if (paged.value.length === 0 && pagination.page > 1) pagination.page = 1
    } finally {
        state.loading = false
    }
}
function openCreate() {
    const maxId = Math.max(...state.list.map((r: any) => Number(r.worker_id)).filter((n: number) => n > 0), 261018)
    dialog.isNew = true
    dialog.form = { worker_id: String(maxId + 1), workshop_id: 'SZ-101', worker_name: '', age: 26, gender: '男', job_type: '', hire_date: localToday(), employment_status: '在职', leave_date: null }
    dialog.saving = false
    dialog.visible = true
}
function openEdit(row: any) {
    dialog.isNew = false
    dialog.form = { worker_id: row.worker_id, workshop_id: row.workshop_id, worker_name: row.worker_name, age: row.age, gender: row.gender, job_type: row.job_type, hire_date: row.hire_date, employment_status: row.employment_status, leave_date: row.leave_date }
    dialog.saving = false
    dialog.visible = true
}
async function save() {
    if (!workerFormRef.value) return
    const valid = await workerFormRef.value.validate().catch(() => false)
    if (!valid) return
    dialog.saving = true
    try {
        await saveWorker({ is_new: dialog.isNew, worker_id: dialog.form.worker_id, workshop_id: dialog.form.workshop_id, worker_name: dialog.form.worker_name, age: dialog.form.age, gender: dialog.form.gender, job_type: dialog.form.job_type, hire_date: dialog.form.hire_date })
        dialog.visible = false
        await load()
    } catch (e) {
        // 全局axios拦截器已显示服务端原因
    } finally {
        dialog.saving = false
    }
}
function openResign(row: any) {
    resign.row = row
    resign.date = localToday()
    resign.saving = false
    resign.visible = true
}
const resignValid = computed(() => {
    const value = resign.date
    return !!value && !!resign.row && value >= resign.row.hire_date && value <= localToday()
})
async function confirmResign() {
    if (!resignValid.value || !resign.row) return
    resign.saving = true
    try {
        await resignWorker({ worker_id: resign.row.worker_id, leave_date: resign.date })
        resign.visible = false
        await load()
    } catch (e) {
        // 全局axios拦截器已显示服务端原因
    } finally {
        resign.saving = false
    }
}
async function copyName(name: string) {
    try {
        if (navigator.clipboard?.writeText) {
            await navigator.clipboard.writeText(name)
        } else {
            const input = document.createElement('textarea')
            input.value = name
            input.style.position = 'fixed'
            input.style.opacity = '0'
            document.body.appendChild(input)
            input.select()
            const ok = document.execCommand('copy')
            input.remove()
            if (!ok) throw new Error('copy failed')
        }
        ElMessage({ type: 'success', message: `已复制姓名：${name}`, duration: 1400 })
    } catch (e) {
        ElMessage({ type: 'error', message: '复制失败，请手动选择姓名复制', duration: 1800 })
    }
}
onMounted(load)
onActivated(() => { if (state.list.length) load() })
</script>

<style scoped lang="scss">
.workers-page { color:#172033; }
.readonly-tip { display:flex; align-items:center; gap:8px; margin-top:14px; padding:10px 14px; border-radius:8px; color:#475569; background:#eef4fb; border:1px solid #deebf8; font-size:13px; line-height:1.6; }
.readonly-icon { display:inline-flex; align-items:center; justify-content:center; width:16px; height:16px; border-radius:50%; color:#fff; background:#64748b; font-family:Georgia,serif; font-size:11px; font-style:italic; flex:0 0 16px; }
.worker-overview { display:grid; grid-template-columns:repeat(3,1fr); gap:14px; margin-top:16px; }
.worker-stat { display:flex; align-items:center; gap:11px; flex-wrap:wrap; min-height:84px; padding:14px 18px; border-radius:10px; background:#fff; border:1px solid #e3e9f1; }
.worker-stat-icon { width:38px; height:38px; display:inline-flex; align-items:center; justify-content:center; border-radius:8px; color:#2563eb; background:#eff6ff; }
.worker-stat-icon svg { width:22px; height:22px; }
.ws-1 .worker-stat-icon { color:#0d9488; background:#ecfdf5; } .ws-2 .worker-stat-icon { color:#7c3aed; background:#f5f3ff; }
.worker-stat small { display:block; color:#64748b; font-size:12px; } .worker-stat strong { display:block; font-family:var(--aero-font-numeric); font-size:26px; line-height:1.3; font-weight:650; color:#1e293b; }
.worker-stat strong em { font-style:normal; font-family:var(--aero-font-sans); font-size:11.5px; font-weight:500; color:#7b8798; margin-left:3px; }
.worker-stat-note { flex:1 0 100%; margin-top:-4px; padding-left:49px; color:#7b8798; font-size:11.5px; } .worker-stat-note i { display:inline-block; width:4px; height:4px; border-radius:50%; background:#94a3b8; margin-right:4px; vertical-align:1px; }
.workers-table-card { margin-top:16px; overflow:hidden; }
.table-top { display:flex; justify-content:space-between; align-items:flex-start; gap:15px; padding:19px 20px 13px; } .table-top h2 { margin:0; font-size:17px; line-height:1.4; font-weight:700; } .table-top p { margin:4px 0 0; color:#7b8798; font-size:12.5px; } .table-actions { display:flex; align-items:center; gap:8px; flex-wrap:wrap; justify-content:flex-end; }
.heading-line { display:flex; align-items:center; gap:8px; flex-wrap:wrap; }
.result-badge { display:inline-flex; align-items:center; gap:4px; padding:2px 7px; border-radius:4px; background:#eff6ff; color:#64748b; font-size:11px; line-height:1.5; white-space:nowrap; } .result-badge b { font-family:var(--aero-font-numeric); font-size:12px; color:#2563eb; } .result-badge em { margin-left:3px; padding-left:6px; border-left:1px solid #dbe8f8; font-style:normal; color:#6b7a8f; }
.plus { font-size:17px; line-height:1; margin-right:3px; vertical-align:-1px; }
.action-count { display:inline-flex; align-items:center; justify-content:center; min-width:18px; height:17px; padding:0 5px; margin-left:5px; border-radius:4px; background:#edf2f8; color:#475569; font:600 9px/1 var(--aero-font-numeric); }
.icon-button { width:32px; height:32px; display:inline-flex; align-items:center; justify-content:center; border:1px solid #e2eaf3; border-radius:6px; background:#fff; color:#64748b; cursor:pointer; } .icon-button:hover { color:#2563eb; border-color:#bfdbfe; background:#eff6ff; } .icon-button svg { width:16px; height:16px; }
.worker-filters { margin:0 20px 14px; padding:8px 10px; border:1px solid #e7edf4; border-radius:8px; background:#f8fafc; }
.worker-filter-row { display:flex; align-items:center; gap:6px; overflow-x:auto; padding-bottom:1px; }
.worker-filter-grid { flex:1 0 1000px; display:grid; grid-template-columns:1.12fr .82fr .62fr .88fr .88fr 1.12fr 1.48fr 1.48fr; align-items:center; gap:6px; min-width:0; }
.worker-filter-row :deep(.filter-reset-btn) { flex:0 0 auto; height:30px; padding:0 8px; gap:4px; }
.worker-filter-grid :deep(.el-select), .worker-filter-grid :deep(.el-input), .worker-filter-grid :deep(.el-date-editor) { width:100%; }
.worker-filter-grid :deep(.el-input__wrapper), .worker-filter-grid :deep(.el-select__wrapper) { min-height:30px; padding:0 7px; border-radius:5px; }
.worker-filter-grid :deep(.el-select__placeholder), .worker-filter-grid :deep(.el-input__inner), .worker-filter-grid :deep(.el-range-input) { font-size:11.5px; }
.worker-filter-grid :deep(.el-date-editor.el-input__wrapper), .worker-filter-grid :deep(.filter-date) { width:100% !important; }
.worker-filter-grid :deep(.el-range-separator) { font-size:9px; padding:0 1px; }
.worker-filter-grid :deep(.el-range__icon) { margin-right:3px; font-size:12px; }
.worker-filter-grid :deep(.el-range__close-icon) { width:14px; }
.input-icon { width:15px; height:15px; color:#94a3b8; }
.worker-table { width:100%; }
.worker-id { display:inline-block; padding:3px 6px; border-radius:4px; color:#475569; background:#f1f5f9; font-size:12px; font-weight:600; letter-spacing:.1px; }
.name-cell { display:inline-flex; align-items:center; gap:4px; }
.person-name { color:#1e293b; font-size:14px; font-weight:600; }
.copy-name-btn { width:20px; height:20px; display:inline-flex; align-items:center; justify-content:center; flex:0 0 20px; padding:0; border:0; border-radius:4px; background:transparent; color:#9aa9bd; cursor:pointer; opacity:.72; transition:color .16s ease, background-color .16s ease, opacity .16s ease; }
.copy-name-btn svg { width:12px; height:12px; }
.copy-name-btn:hover { color:#2563eb; background:#eff6ff; opacity:1; }
.copy-name-btn:active { color:#1d4ed8; background:#dbeafe; }
.gender-pill { display:inline-block; min-width:28px; padding:2px 0; border-radius:4px; font-size:11.5px; line-height:1.5; } .gender-pill.male { color:#2563eb; background:#eff6ff; } .gender-pill.female { color:#db2777; background:#fdf2f8; }
.age-text { color:#475569; font-size:13.5px; } .age-text small { margin-left:1px; font-family:var(--aero-font-sans); font-size:11px; color:#7b8798; }
.job-tag { display:inline-block; padding:3px 6px; border-radius:4px; font-size:12px; white-space:nowrap; } .job-tag.qa { color:#0f766e; background:#ecfdf5; } .job-tag.test { color:#6d28d9; background:#f5f3ff; } .job-tag.assemble { color:#1d4ed8; background:#eff6ff; } .job-tag.other { color:#475569; background:#f1f5f9; }
.workshop-cell { display:flex; flex-direction:column; gap:2px; } .workshop-cell > span { color:#475569; font-size:12px; } .workshop-cell b { color:#334155; font-weight:600; } .workshop-cell small { color:#7b8798; font-size:11px; }
.status-tag { display:inline-flex; align-items:center; gap:4px; padding:3px 6px; border-radius:4px; font-size:11.5px; white-space:nowrap; } .status-tag i { display:inline-block; width:5px; height:5px; border-radius:50%; } .status-tag.active { color:#0f766e; background:#ecfdf5; } .status-tag.active i { background:#10b981; } .status-tag.resigned { color:#64748b; background:#f1f5f9; } .status-tag.resigned i { background:#94a3b8; }
.date-text { color:#475569; font-size:12.5px; } .date-text.empty { color:#a7b4c3; } .leave-date.is-left { color:#dc2626; font-weight:600; }
.row-link { border:0; background:none; padding:0; color:#2563eb; cursor:pointer; font-family:inherit; font-size:12.5px; } .row-link:hover { text-decoration:underline; } .row-link.resign-link { color:#c27412; } .row-link.locked { color:#a3afbf; font-size:11.5px; cursor:default; } .row-link.locked:hover { text-decoration:none; } .row-sep { color:#e2e8f0; margin:0 5px; font-size:10px; }
.table-footer { display:flex; align-items:center; justify-content:space-between; gap:10px; padding:14px 20px 16px; color:#7b8798; font-size:12px; }
.worker-dialog-title { display:flex; align-items:center; gap:11px; }
.dialog-mark { flex:0 0 38px; width:38px; height:38px; display:inline-flex; align-items:center; justify-content:center; border-radius:8px; color:#2563eb; background:#eaf3ff; }
.dialog-mark.editing { color:#0d9488; background:#e7f8f2; } .dialog-mark.resigning { color:#c27412; background:#fff7eb; }
.dialog-mark svg { width:21px; height:21px; }
.worker-dialog-title h3 { display:flex; align-items:center; gap:8px; margin:0; font-size:18px; line-height:1.4; font-weight:700; color:#172033; }
.worker-dialog-title p { margin:3px 0 0; font-size:12.5px; color:#6b7a8f; line-height:1.5; }
.dialog-status { display:inline-flex; align-items:center; padding:2px 6px; border-radius:4px; font-size:9.5px; font-weight:500; line-height:1.4; } .dialog-status.active { color:#0f766e; background:#ecfdf5; } .dialog-status.resigned { color:#64748b; background:#f1f5f9; }
.form-section-title { display:flex; align-items:center; gap:8px; margin-bottom:14px; padding-left:8px; border-left:3px solid #2563eb; line-height:1.2; }
.form-section-title span { font-size:13.5px; font-weight:600; color:#334155; } .form-section-title em { font-style:normal; font-size:11.5px; color:#7b8798; }
.worker-form :deep(.el-form-item) { margin-bottom:17px; } .worker-form :deep(.el-form-item__label) { padding-bottom:6px; color:#475569; font-size:13px; font-weight:600; height:auto; line-height:1.4; }
.worker-form :deep(.el-form-item__label::before) { margin-right:3px; }
.worker-form :deep(.el-input__wrapper), .worker-form :deep(.el-select__wrapper) { min-height:40px; border-radius:6px; box-shadow:0 0 0 1px #d6dfe9 inset; transition:box-shadow .16s ease; }
.worker-form :deep(.el-input__wrapper:hover:not(.is-focus)), .worker-form :deep(.el-select__wrapper:hover:not(.is-focused)) { box-shadow:0 0 0 1px #afc1d6 inset; }
.worker-form :deep(.el-input__wrapper.is-focus), .worker-form :deep(.el-select__wrapper.is-focused) { box-shadow:0 0 0 1px #86addc inset,0 0 0 3px rgba(59,130,246,.075) !important; }
.worker-form :deep(.el-form-item.is-error .el-input__wrapper), .worker-form :deep(.el-form-item.is-error .el-select__wrapper) { box-shadow:0 0 0 1px #e0a3a3 inset !important; }
.worker-form :deep(.el-form-item.is-error .el-input__wrapper.is-focus), .worker-form :deep(.el-form-item.is-error .el-select__wrapper.is-focused) { box-shadow:0 0 0 1px #dc8f8f inset,0 0 0 3px rgba(220,38,38,.07) !important; }
.worker-form :deep(.el-form-item__error) { position:static; padding-top:4px; font-size:11.5px; line-height:1.4; }
.worker-form :deep(.el-form-item.is-error .field-hint) { display:none; }
.worker-form :deep(.el-input-number), .worker-form :deep(.el-date-editor.el-input__wrapper) { width:100% !important; }
.age-input :deep(.el-input__suffix) { color:#7b8798; font-size:11px; }
.age-input :deep(input::-webkit-inner-spin-button), .age-input :deep(input::-webkit-outer-spin-button) { -webkit-appearance:none; margin:0; }
.age-input :deep(input[type='number']) { -moz-appearance:textfield; appearance:textfield; }
.form-grid { display:grid; grid-template-columns:1fr 1fr; column-gap:16px; }
.field-hint { margin-top:5px; color:#7b8798; font-size:11.5px; line-height:1.45; }
.gender-radio { display:flex; width:100%; } .gender-radio :deep(.el-radio-button) { flex:1; } .gender-radio :deep(.el-radio-button__inner) { width:100%; }
.worker-dialog-footer { display:flex; align-items:center; justify-content:space-between; gap:12px; }
.save-tip { display:inline-flex; align-items:center; gap:5px; color:#7b8798; font-size:11.5px; } .save-tip i { width:15px; height:15px; display:inline-flex; align-items:center; justify-content:center; border-radius:50%; background:#e7f8f2; color:#0d9488; font-style:normal; font-size:9px; font-weight:700; } .save-tip.warning i { background:#fff4df; color:#c27412; }
.footer-actions { display:flex; align-items:center; gap:8px; }
.resign-body { padding-bottom:1px; }
.resign-person { display:flex; align-items:center; gap:10px; padding:12px 13px; border:1px solid #e7edf4; border-radius:8px; background:#f8fafc; }
.resign-person > div { flex:1; min-width:0; display:flex; flex-direction:column; gap:3px; } .resign-person strong { color:#1e293b; font-size:13px; font-weight:600; } .resign-person strong small { margin-left:4px; color:#94a3b8; font-family:var(--aero-font-numeric); font-size:10px; font-weight:400; } .resign-person div > span { color:#7b8798; font-size:10.5px; }
.resign-time-row { display:flex; align-items:flex-end; gap:10px; margin-top:15px; } .resign-time-row > div:first-child { flex:0 0 114px; } .resign-time-row small { display:block; margin-bottom:7px; color:#7b8798; font-size:10.5px; font-weight:500; } .resign-time-row strong { display:flex; align-items:center; height:36px; padding:0 10px; border:1px solid #e2eaf3; border-radius:6px; background:#f8fafc; color:#64748b; font-size:12px; font-weight:500; }
.time-arrow { height:36px; display:flex; align-items:center; color:#a7b4c3; font-family:var(--aero-font-numeric); } .resign-date-field { flex:1; min-width:0; } .resign-date-field label { display:block; margin-bottom:7px; color:#475569; font-size:11px; font-weight:600; } .resign-date-field label em { color:#dc2626; font-style:normal; }
.resign-impact { display:flex; flex-direction:column; gap:6px; margin-top:15px; padding:11px 12px; border:1px solid #e7edf4; border-radius:8px; background:#fbfdff; color:#64748b; font-size:10.5px; line-height:1.5; } .resign-impact div { display:flex; align-items:center; gap:7px; } .resign-impact span { width:16px; height:16px; flex:0 0 16px; display:inline-flex; align-items:center; justify-content:center; border-radius:4px; background:#edf3fb; color:#4b72a8; font-family:var(--aero-font-numeric); font-size:9px; font-weight:600; }
.resign-error { margin-top:9px; padding:6px 9px; border-radius:5px; background:#fff7ed; color:#c27412; font-size:10.5px; }
@media(max-width:900px){ .worker-overview{grid-template-columns:1fr;} .form-grid{grid-template-columns:1fr;} }
@media(max-width:760px){ .table-top{flex-direction:column;} .table-footer{flex-direction:column;align-items:flex-start;} .worker-dialog-footer{align-items:flex-start;flex-direction:column;} }
</style>
