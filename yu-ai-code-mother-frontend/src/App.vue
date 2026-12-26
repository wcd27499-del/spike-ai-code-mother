<script setup lang="ts">
import { theme } from 'ant-design-vue'
import BasicLayout from '@/layouts/BasicLayout.vue'

const cyberpunkTheme = {
  algorithm: theme.darkAlgorithm,
  token: {
    colorPrimary: '#fcee0a',
    colorInfo: '#00f0ff',
    colorSuccess: '#05ffa1',
    colorError: '#ff003c',
    colorWarning: '#ff2a6d',
    colorBgBase: '#0a0a0f',
    colorBgContainer: '#12101a',
    colorBgElevated: '#1a1525',
    colorBorder: 'rgba(255, 42, 109, 0.35)',
    colorText: '#e8e8f0',
    colorTextSecondary: '#8b8ba8',
    borderRadius: 2,
    wireframe: false,
    fontFamily: "'Rajdhani', sans-serif",
  },
}
</script>

<template>
  <a-config-provider :theme="cyberpunkTheme">
    <BasicLayout />
  </a-config-provider>
</template>
