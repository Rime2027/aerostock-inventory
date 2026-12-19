<template>
    <div class="layout-title-bar" :class="config.layout.menuTopBarCenter ? 'layout-title-bar-center' : ''">
        <span class="brand-mark" :class="{ collapse: config.layout.menuCollapse }" aria-hidden="true">
            <svg viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
                <defs>
                    <linearGradient id="brand-gradient" x1="3" y1="3" x2="29" y2="29" gradientUnits="userSpaceOnUse">
                        <stop stop-color="#38BDF8" />
                        <stop offset="1" stop-color="#4F6BFF" />
                    </linearGradient>
                </defs>
                <rect width="32" height="32" rx="7" fill="url(#brand-gradient)" />
                <path d="M6.7 16.9 23.8 8.2c.8-.4 1.5.4 1.2 1.2l-3.7 13.6c-.2.8-1.2 1-1.7.4l-3.8-4.6-3.2 2.2c-.6.4-1.4 0-1.4-.7l-.2-3.2 7.5-5.1-8.9 4.1c-.7.3-1.5-.4-1.1-1.1.1-.5.6-.8.1-1.1Z" fill="#fff" fill-opacity=".96" />
                <circle cx="24.1" cy="24.2" r="1.6" fill="#7DD3FC" />
            </svg>
        </span>
        <div v-if="!config.layout.menuCollapse" class="brand-copy">
            <div class="website-name">{{ siteConfig.siteName }}</div>
            <div class="brand-subtitle">DRONE INVENTORY SYSTEM</div>
        </div>
    </div>
</template>

<script setup lang="ts">
import { useConfig } from '/@/stores/config'
import { useSiteConfig } from '/@/stores/siteConfig'

const config = useConfig()
const siteConfig = useSiteConfig()
</script>

<style scoped lang="scss">
.layout-title-bar {
    width: 100%;
    display: flex;
    align-items: center;
    box-sizing: border-box;
    padding: 0 18px;
    gap: 10px;
    height: v-bind('config.layout.layoutMode == "Double" ?  "56px":"56px"');
    background: transparent;
}
.layout-title-bar-center {
    justify-content: center;
}
.brand-mark {
    display: inline-flex;
    flex: 0 0 32px;
    width: 32px;
    height: 32px;
    border-radius: 7px;
    box-shadow: 0 3px 10px rgba(56, 189, 248, 0.18);
    &.collapse {
        margin: 0 auto;
    }
    svg {
        width: 100%;
        height: 100%;
        display: block;
    }
}
.brand-copy {
    min-width: 0;
    line-height: 1.2;
}
.website-name {
    display: block;
    font-size: 17px;
    font-weight: 650;
    letter-spacing: 0.2px;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    color: #ffffff;
}
.brand-subtitle {
    margin-top: 4px;
    color: #6f8eb3;
    font-family: Bahnschrift, 'Segoe UI', sans-serif;
    font-size: 8px;
    font-weight: 500;
    letter-spacing: 1.15px;
    white-space: nowrap;
}
</style>
