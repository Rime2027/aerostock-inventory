<template>
    <div class="aerostock-login">
        <div class="login-visual">
            <div class="visual-grid" aria-hidden="true"></div>
            <div class="visual-radar radar-a" aria-hidden="true"></div>
            <div class="visual-radar radar-b" aria-hidden="true"></div>
            <div class="visual-radar radar-c" aria-hidden="true"></div>
            <div class="visual-brand">
                <span class="brand-mark">
                    <svg viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
                        <defs><linearGradient id="login-brand-gradient" x1="3" y1="3" x2="29" y2="29" gradientUnits="userSpaceOnUse"><stop stop-color="#38BDF8" /><stop offset="1" stop-color="#4F6BFF" /></linearGradient></defs>
                        <rect width="32" height="32" rx="9" fill="url(#login-brand-gradient)" />
                        <path d="M6.7 16.9 23.8 8.2c.8-.4 1.5.4 1.2 1.2l-3.7 13.6c-.2.8-1.2 1-1.7.4l-3.8-4.6-3.2 2.2c-.6.4-1.4 0-1.4-.7l-.2-3.2 7.5-5.1-8.9 4.1c-.7.3-1.5-.4-1.1-1.1.1-.5.6-.8.1-1.1Z" fill="#fff" fill-opacity=".96" />
                    </svg>
                </span>
                <div><strong>翼仓 <em>AeroStock</em></strong><small>DRONE INVENTORY SYSTEM</small></div>
            </div>
            <div class="visual-copy">
                <h1>让每一颗零件，<br />都有迹可循。</h1>
            </div>
            <div class="visual-art" aria-hidden="true">
                <svg viewBox="0 0 700 350" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <defs>
                        <linearGradient id="login-orbit" x1="80" y1="130" x2="590" y2="260" gradientUnits="userSpaceOnUse"><stop stop-color="#38BDF8" stop-opacity=".4" /><stop offset="1" stop-color="#818CF8" stop-opacity=".06" /></linearGradient>
                        <linearGradient id="login-wing" x1="190" y1="128" x2="495" y2="212" gradientUnits="userSpaceOnUse"><stop stop-color="#E0F2FE" /><stop offset="1" stop-color="#7DD3FC" /></linearGradient>
                    </defs>
                    <g opacity=".55" stroke="url(#login-orbit)" stroke-width="1.2">
                        <ellipse cx="347" cy="190" rx="300" ry="97" />
                        <ellipse cx="347" cy="190" rx="230" ry="73" />
                        <path d="M47 190H647M347 80V305" stroke-dasharray="3 10" stroke-opacity=".38" />
                    </g>
                    <g opacity=".5" fill="#4F8FE0">
                        <circle cx="97" cy="178" r="3" /><circle cx="567" cy="243" r="4" /><circle cx="208" cy="256" r="2" /><circle cx="499" cy="107" r="2.5" />
                    </g>
                    <g transform="rotate(-9 347 190) translate(105 80)">
                        <ellipse cx="242" cy="110" rx="268" ry="72" fill="#0C3763" opacity=".48" />
                        <path d="M83 92c66-21 110-3 145 31l35-31 35 31c35-34 79-52 145-31l7 20c-66-12-108 10-148 44l-16 37h-46l-16-37c-40-34-82-56-148-44l6-20Z" fill="url(#login-wing)" />
                        <path d="m217 113 53-53 53 53-18 14-35-29-35 29-18-14Z" fill="#BAE6FD" />
                        <rect x="219" y="141" width="48" height="40" rx="19" fill="#0B1B33" stroke="#7DD3FC" stroke-width="3" />
                        <circle cx="243" cy="161" r="10" fill="#38BDF8" />
                        <path d="M137 105c-33 42-36 77 13 88M349 105c33 42 36 77-13 88" stroke="#7DD3FC" stroke-width="6" stroke-linecap="round" />
                        <g stroke="#E0F2FE" stroke-width="5" stroke-linecap="round"><path d="M12 74h118M356 74h122" /><path d="M10 91h45M68 91h65M357 91h63M419 91h64" /></g>
                        <g fill="#38BDF8"><circle cx="9" cy="82" r="8" /><circle cx="131" cy="82" r="8" /><circle cx="355" cy="82" r="8" /><circle cx="480" cy="82" r="8" /></g>
                        <circle cx="243" cy="158" r="55" stroke="#7DD3FC" stroke-opacity=".22" />
                    </g>
                </svg>
            </div>
            <div class="visual-foot"><a href="https://www.buildadmin.com/" target="_blank" rel="noopener noreferrer">基于 BuildAdmin 二次开发 <span>↗</span></a></div>
        </div>

        <div class="login-panel">
            <div class="switch-language">
                <el-dropdown size="large" :hide-timeout="50" placement="bottom-end" :hide-on-click="true">
                    <span class="language-trigger"><Icon name="fa fa-globe" size="18" /><span>{{ config.lang.langArray.find((x) => x.name === config.lang.defaultLang)?.value || '中文简体' }}</span></span>
                    <template #dropdown>
                        <el-dropdown-menu class="chang-lang"><el-dropdown-item v-for="item in config.lang.langArray" :key="item.name" @click="editDefaultLang(item.name)">{{ item.value }}</el-dropdown-item></el-dropdown-menu>
                    </template>
                </el-dropdown>
            </div>
            <div class="login-content">
                <div class="mobile-brand"><span class="brand-mark small"><svg viewBox="0 0 32 32" fill="none"><rect width="32" height="32" rx="9" fill="#2563eb" /><path d="M6.7 16.9 23.8 8.2c.8-.4 1.5.4 1.2 1.2l-3.7 13.6c-.2.8-1.2 1-1.7.4l-3.8-4.6-3.2 2.2c-.6.4-1.4 0-1.4-.7l-.2-3.2 7.5-5.1-8.9 4.1c-.7.3-1.5-.4-1.1-1.1.1-.5.6-.8.1-1.1Z" fill="#fff" /></svg></span><strong>翼仓 AeroStock</strong></div>
                <div class="login-heading">
                    <span class="heading-kicker">WELCOME BACK · 登录控制台</span>
                    <h2>欢迎回来</h2>
                    <p>登录无人机工厂库存管理系统。</p>
                </div>
                <el-form @keyup.enter="onSubmitPre()" ref="formRef" :rules="rules" size="large" :model="form" class="login-form">
                    <el-form-item prop="username">
                        <label class="field-label">账号</label>
                        <el-input ref="usernameRef" type="text" clearable v-model="form.username" :placeholder="t('login.Please enter an account')">
                            <template #prefix><svg class="field-icon" viewBox="0 0 24 24" fill="none"><circle cx="12" cy="8" r="4" stroke="currentColor" stroke-width="1.6" /><path d="M4.5 20c.5-4.2 3.5-6.4 7.5-6.4s7 2.2 7.5 6.4" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg></template>
                        </el-input>
                    </el-form-item>
                    <el-form-item prop="password">
                        <label class="field-label">密码</label>
                        <el-input ref="passwordRef" v-model="form.password" type="password" :placeholder="t('login.Please input a password')" show-password>
                            <template #prefix><svg class="field-icon" viewBox="0 0 24 24" fill="none"><rect x="5" y="10.5" width="14" height="10" rx="2.3" stroke="currentColor" stroke-width="1.6" /><path d="M8.2 10.5V7.7a3.8 3.8 0 0 1 7.6 0v2.8M12 14.6v2.2" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" /></svg></template>
                        </el-input>
                    </el-form-item>
                    <div class="form-options"><el-checkbox v-model="form.keep" :label="t('login.Hold session')" size="default"></el-checkbox><span class="security-hint"><i></i> 安全登录</span></div>
                    <el-form-item class="submit-item">
                        <el-button :loading="state.submitLoading" class="submit-button" type="primary" size="large" @click="onSubmitPre()">{{ t('login.Sign in') }}<span class="submit-arrow">→</span></el-button>
                    </el-form-item>
                </el-form>
                <div v-if="showDemoAccounts" class="demo-accounts">
                    <div class="demo-title"><span>课程演示账号</span><small>点击填充，体验不同角色的界面权限</small></div>
                    <div class="demo-options">
                        <button v-for="account in demoAccounts" :key="account.username" type="button" :class="['demo-option', 'demo-' + account.role]" @click="fillAccount(account)"><span class="demo-avatar">{{ account.initial }}</span><span><strong>{{ account.label }}</strong><small>{{ account.username }}</small></span></button>
                    </div>
                </div>
                <div class="login-copyright"><span>© 2026 翼仓 AeroStock · 无人机工厂库存管理系统</span><a href="https://www.buildadmin.com/" target="_blank" rel="noopener noreferrer">Based on BuildAdmin · Apache-2.0 <em>↗</em></a></div>
            </div>
        </div>
    </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, reactive, useTemplateRef } from 'vue'
import { useI18n } from 'vue-i18n'
import { editDefaultLang } from '/@/lang/index'
import { useConfig } from '/@/stores/config'
import { useAdminInfo } from '/@/stores/adminInfo'
import { login } from '/@/api/backend'
import { uuid } from '/@/utils/random'
import { buildValidatorData } from '/@/utils/validate'
import router from '/@/router'
import clickCaptcha from '/@/components/clickCaptcha'
import toggleDark from '/@/utils/useDark'
import { adminBaseRoutePath } from '/@/router/static/adminBase'

let timer: number
const config = useConfig()
const adminInfo = useAdminInfo()
toggleDark(config.layout.isDark)
const formRef = useTemplateRef('formRef')
const usernameRef = useTemplateRef('usernameRef')
const passwordRef = useTemplateRef('passwordRef')
const state = reactive({ showCaptcha: false, submitLoading: false })
const form = reactive({ username: '', password: '', keep: false, captchaId: uuid(), captchaInfo: '' })
const { t } = useI18n()
const rules = reactive({
    username: [buildValidatorData({ name: 'required', message: t('login.Please enter an account') }), buildValidatorData({ name: 'account' })],
    password: [buildValidatorData({ name: 'required', message: t('login.Please input a password') }), buildValidatorData({ name: 'password' })],
})
const showDemoAccounts = computed(() => import.meta.env.DEV && config.lang.defaultLang === 'zh-cn')
const demoAccounts = [
    { label: '超级管理员', username: 'superadmin', password: 'Admin@123456', initial: '超', role: 'super' },
    { label: '管理员', username: 'admin', password: 'admin@123', initial: '管', role: 'manager' },
    { label: '普通用户', username: 'liuyaowei', password: 'liuyaowei@123', initial: '普', role: 'viewer' },
]
function focusInput() {
    if (form.username === '') usernameRef.value?.focus()
    else if (form.password === '') passwordRef.value?.focus()
}
function fillAccount(account: any) {
    form.username = account.username
    form.password = account.password
    nextTick(() => focusInput())
}
onMounted(() => {
    timer = window.setTimeout(() => {
        pageReady()
    }, 100)
    login('get').then((res) => {
        state.showCaptcha = res.data.captcha
        nextTick(() => focusInput())
    }).catch((err) => console.log(err))
})
function pageReady() {
    document.documentElement.classList.add('aerostock-login-ready')
}
onBeforeUnmount(() => {
    clearTimeout(timer)
    document.documentElement.classList.remove('aerostock-login-ready')
})
const onSubmitPre = () => {
    formRef.value?.validate((valid: boolean) => {
        if (valid) {
            if (state.showCaptcha) clickCaptcha(form.captchaId, (captchaInfo: string) => onSubmit(captchaInfo))
            else onSubmit()
        }
    })
}
const onSubmit = (captchaInfo = '') => {
    state.submitLoading = true
    form.captchaInfo = captchaInfo
    login('post', form).then((res) => {
        adminInfo.dataFill(res.data.userInfo, false)
        router.push({ path: adminBaseRoutePath })
    }).finally(() => { state.submitLoading = false })
}
</script>

<style scoped lang="scss">
.aerostock-login { --ink:#0f172a; display:flex; width:100vw; height:100vh; min-height:680px; overflow:hidden; background:#f4f7fc; color:var(--ink); }
.login-visual { position:relative; flex:1.12; min-width:0; overflow:hidden; padding:44px 50px; color:#fff; background:radial-gradient(circle at 78% 25%,rgba(56,189,248,.23),transparent 32%),radial-gradient(circle at 15% 95%,rgba(79,70,229,.30),transparent 43%),linear-gradient(128deg,#07172d 0%,#0b2443 47%,#103762 100%); }
.visual-grid { position:absolute; inset:0; opacity:.45; background-image:linear-gradient(rgba(125,211,252,.075) 1px,transparent 1px),linear-gradient(90deg,rgba(125,211,252,.075) 1px,transparent 1px); background-size:44px 44px; mask-image:linear-gradient(to bottom,#000 0%,#000 60%,transparent 100%); }
.visual-radar { position:absolute; border:1px solid rgba(125,211,252,.13); border-radius:50%; pointer-events:none; }
.radar-a { width:530px; height:530px; right:-180px; top:-190px; } .radar-b { width:820px; height:820px; right:-330px; top:-330px; border-color:rgba(125,211,252,.08); } .radar-c { width:290px; height:290px; right:-20px; top:16px; border-color:rgba(125,211,252,.10); }
.visual-brand { position:relative; z-index:2; display:flex; align-items:center; gap:11px; }
.brand-mark { display:inline-flex; width:36px; height:36px; filter:drop-shadow(0 6px 13px rgba(56,189,248,.24)); } .brand-mark svg { width:100%; height:100%; border-radius:10px; } .brand-mark.small { width:29px; height:29px; }
.visual-brand strong { display:block; color:#fff; font-size:19px; font-weight:650; letter-spacing:.3px; } .visual-brand strong em { font-family:Bahnschrift,'Segoe UI',sans-serif; font-size:16px; font-weight:500; color:#93d5ff; font-style:normal; letter-spacing:.2px; margin-left:2px; } .visual-brand small { display:block; margin-top:3px; color:#7398bd; font-family:Bahnschrift,sans-serif; font-size:8px; letter-spacing:1.7px; }
.visual-copy { position:relative; z-index:2; margin-top:16vh; max-width:540px; }
.visual-eyebrow { display:flex; align-items:center; gap:8px; color:#7dd3fc; font-family:Bahnschrift,sans-serif; font-size:11px; font-weight:600; letter-spacing:2px; } .visual-eyebrow span { width:6px; height:6px; border-radius:50%; background:#34d399; box-shadow:0 0 0 4px rgba(52,211,153,.11); }
.visual-copy h1 { margin:18px 0 0; font-size:clamp(38px,4.1vw,59px); line-height:1.24; font-weight:650; letter-spacing:1.2px; color:#f8fbff; text-shadow:0 7px 25px rgba(2,12,29,.25); }
.visual-copy p { max-width:440px; margin:0; color:#a8c2dc; font-size:13px; line-height:1.95; letter-spacing:.3px; }
.visual-tags { display:flex; gap:9px; margin-top:25px; } .visual-tags span { display:inline-flex; align-items:center; gap:6px; padding:6px 11px; border:1px solid rgba(125,211,252,.17); border-radius:7px; background:rgba(7,28,52,.37); color:#bfdbfe; font-size:11px; backdrop-filter:blur(8px); } .visual-tags i { width:4px; height:4px; border-radius:50%; background:#38bdf8; }
.visual-art { position:absolute; left:3%; bottom:54px; width:94%; max-width:760px; height:auto; opacity:.88; pointer-events:none; } .visual-art svg { width:100%; height:auto; display:block; filter:drop-shadow(0 20px 25px rgba(2,8,23,.25)); }
.visual-foot { position:absolute; left:50px; right:44px; bottom:26px; z-index:2; display:flex; justify-content:flex-end; gap:16px; font-size:10px; letter-spacing:.3px; }
.visual-foot a { display:inline-flex; align-items:center; gap:4px; color:#6687a9; text-decoration:none; transition:color .18s ease; }
.visual-foot a:hover { color:#a9cff1; text-decoration:underline; }
.visual-foot a span { font-family:Bahnschrift, sans-serif; font-size:11px; }
.login-panel { position:relative; flex:0 0 520px; width:520px; display:flex; align-items:center; justify-content:center; padding:44px 48px; background:linear-gradient(180deg,#f8fbff 0%,#f1f6fc 100%); }
.switch-language { position:absolute; top:26px; right:28px; z-index:2; } .language-trigger { display:inline-flex; align-items:center; gap:5px; padding:4px 6px; color:#64748b; cursor:pointer; font-size:11px; } .language-trigger:hover { color:#2563eb; }
.login-content { width:100%; max-width:388px; }
.mobile-brand { display:none; align-items:center; gap:8px; margin-bottom:34px; color:#0f172a; font-size:17px; font-weight:650; }
.login-heading .heading-kicker { display:block; color:#2563eb; font-family:Bahnschrift,'Segoe UI',sans-serif; font-size:10.5px; font-weight:600; letter-spacing:1.5px; }
.login-heading h2 { margin:11px 0 6px; font-size:31px; line-height:1.3; font-weight:650; letter-spacing:.5px; color:#0f172a; }
.login-heading p { margin:0 0 27px; color:#75869a; font-size:12.5px; line-height:1.7; }
.login-form :deep(.el-form-item) { display:block; margin-bottom:18px; } .login-form :deep(.el-form-item__content) { display:block; } .login-form :deep(.el-form-item__label) { display:none; }
.field-label { display:block; margin-bottom:7px; color:#334155; font-size:12px; font-weight:600; letter-spacing:.2px; }
.field-icon { width:18px; height:18px; color:#8ba0b8; display:flex; align-items:center; }
.login-form :deep(.el-input__wrapper) { min-height:49px; padding:1px 14px; border-radius:6px; background:#fff; box-shadow:0 0 0 1px #dbe6f2 inset; transition:box-shadow .18s ease; }
.login-form :deep(.el-input__wrapper.is-focus) { box-shadow:0 0 0 1px #3b82f6 inset,0 0 0 4px rgba(59,130,246,.09); }
.login-form :deep(.el-input__inner) { color:#1e293b; font-size:13px; } .login-form :deep(.el-input__inner::placeholder) { color:#9aabba; }
.login-form :deep(.el-input__prefix) { display:flex; align-items:center; margin-right:4px; }
.form-options { display:flex; align-items:center; justify-content:space-between; margin:-2px 0 20px; } .form-options :deep(.el-checkbox__label) { color:#64748b; font-size:11.5px; } .security-hint { display:inline-flex; align-items:center; gap:4px; color:#94a3b8; font-size:10px; } .security-hint i { width:5px; height:5px; border-radius:50%; background:#34d399; box-shadow:0 0 0 3px rgba(52,211,153,.1); }
.submit-item { margin-bottom:0 !important; } .submit-button { width:100%; min-height:48px; border-radius:6px; border:0; font-size:13.5px; font-weight:600; letter-spacing:1.5px; background:#2563eb; box-shadow:0 5px 12px rgba(37,99,235,.16); } .submit-button:hover { background:#1d4ed8; transform:none; } .submit-arrow { margin-left:12px; font-family:Bahnschrift,sans-serif; font-size:18px; font-weight:400; }
.demo-accounts { margin-top:30px; padding-top:20px; border-top:1px solid #e3ebf4; } .demo-title { display:flex; align-items:center; gap:8px; margin-bottom:10px; } .demo-title span { color:#64748b; font-size:11px; font-weight:500; } .demo-title small { color:#9aabba; font-size:10px; }
.demo-options { display:grid; grid-template-columns:repeat(3,1fr); gap:7px; }
.demo-option { display:flex; align-items:center; gap:6px; min-width:0; padding:7px 7px; border:1px solid #e1eaf4; border-radius:6px; background:#fff; cursor:pointer; text-align:left; transition:border-color .18s ease, background-color .18s ease; font-family:inherit; } .demo-option:hover { border-color:#8cbaf5; background:#f7fbff; }
.demo-avatar { flex:0 0 23px; width:23px; height:23px; display:inline-flex; align-items:center; justify-content:center; border-radius:5px; font-size:10px; font-weight:600; color:#2563eb; background:#eff6ff; } .demo-manager .demo-avatar { color:#0f766e; background:#ecfdf5; } .demo-viewer .demo-avatar { color:#d97706; background:#fff7ed; }
.demo-option strong { display:block; color:#475569; font-size:10px; font-weight:600; white-space:nowrap; } .demo-option small { display:block; margin-top:2px; color:#94a3b8; font-family:Bahnschrift,sans-serif; font-size:8.5px; letter-spacing:.1px; }
.login-copyright { margin-top:28px; color:#9aabba; font-size:9.5px; line-height:1.7; }
.login-copyright > span { display:block; }
.login-copyright a { display:inline-flex; align-items:center; gap:3px; margin-top:4px; color:#71859b; text-decoration:none; font-size:9.5px; transition:color .18s ease; }
.login-copyright a:hover { color:#2563eb; text-decoration:underline; }
.login-copyright a em { font-style:normal; font-family:Bahnschrift, sans-serif; font-size:10px; }
.chang-lang :deep(.el-dropdown-menu__item) { justify-content:center; }
@media (max-width: 980px) {
    .login-visual { display:none; }
    .login-panel { flex:1; width:100%; padding:40px 30px; background:radial-gradient(circle at 80% 0%,rgba(56,189,248,.13),transparent 30%),linear-gradient(160deg,#f8fbff,#eaf3fc); }
    .mobile-brand { display:flex; }
    .login-content { max-width:400px; }
}
@media (max-width: 450px) {
    .login-panel { padding:28px 22px; align-items:flex-start; } .login-content { margin-top:42px; } .visual-mobile { display:none; } .demo-options { gap:5px; }
}
</style>
