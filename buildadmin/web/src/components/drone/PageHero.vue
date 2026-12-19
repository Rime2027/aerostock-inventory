<template>
    <section class="drone-hero-strip">
        <div class="hero-main">
            <div class="hero-kicker">{{ kicker }}</div>
            <h1>{{ title }}</h1>
            <p>{{ subtitle }}</p>
        </div>
        <div v-if="$slots.default" class="hero-side">
            <slot />
        </div>
    </section>
</template>

<script setup lang="ts">
defineProps<{
    kicker: string
    title: string
    subtitle: string
}>()
</script>
