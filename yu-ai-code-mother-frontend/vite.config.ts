import { fileURLToPath, URL } from 'node:url'

import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import vueDevTools from 'vite-plugin-vue-devtools'

// https://vite.dev/config/
export default defineConfig({
  plugins: [vue(), vueDevTools()],
  resolve: {
    alias: {
      '@': fileURLToPath(new URL('./src', import.meta.url)),
    },
  },
  server: {
    proxy: {
      '/api': {
        target: 'http://localhost:8555',
        changeOrigin: true,
        secure: false,
      },
    },
  },
  build: {
    // 将常用依赖拆分为独立 chunk，降低首屏主包体积并改善缓存命中率。
    rollupOptions: {
      output: {
        manualChunks: {
          vue: ['vue', 'vue-router', 'pinia'],
          antd: ['ant-design-vue', '@ant-design/icons-vue'],
          markdown: ['markdown-it', 'highlight.js'],
        },
      },
    },
    chunkSizeWarningLimit: 700,
  },
})
