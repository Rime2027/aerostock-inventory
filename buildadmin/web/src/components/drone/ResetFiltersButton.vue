<template>
    <button type="button" class="filter-reset-btn" :disabled="disabled" @click="$emit('click')">
        <svg viewBox="0 0 20 20" fill="none" aria-hidden="true">
            <path d="M4 6.5h8.4a3.1 3.1 0 0 1 0 6.2H8.3" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" />
            <path d="M6.3 3.7 3.6 6.5l2.7 2.8M6 10.8l2.2 1.9L6 14.6" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" />
        </svg>
        <span>清除筛选</span>
        <em v-if="count">{{ count }}</em>
    </button>
</template>

<script setup lang="ts">
defineProps<{ disabled?: boolean; count?: number }>()
defineEmits<{ click: [] }>()
</script>
