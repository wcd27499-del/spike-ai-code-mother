<template>
  <a-layout-footer class="footer">
    <div class="footer-content">
      <p class="copyright">
        <span class="brand">SPIKE AI</span>
        <span class="divider">//</span>
        <span class="tagline">NETRUNNER CODE GEN · 2077</span>
      </p>
      <p class="sub">Powered by Spike · Wake the f*** up, Samurai</p>
    </div>
  </a-layout-footer>
</template>

<script setup lang="ts">
// 无需额外的响应式数据
</script>

<style scoped>
.footer {
  background: rgba(10, 10, 15, 0.92);
  backdrop-filter: blur(12px);
  text-align: center;
  padding: 24px;
  margin-top: 40px;
  border-top: 1px solid var(--cp-border);
  box-shadow: 0 -4px 20px rgba(255, 42, 109, 0.1);
}

.copyright {
  margin: 0 0 8px;
  font-family: var(--font-display);
  font-size: 14px;
  letter-spacing: 0.15em;
}

.brand {
  color: var(--cp-yellow);
  text-shadow: var(--cp-glow-yellow);
  font-weight: 700;
}

.divider {
  color: var(--cp-magenta);
  margin: 0 8px;
}

.tagline {
  color: var(--cp-cyan);
}

.sub {
  margin: 0;
  color: var(--cp-text-muted);
  font-size: 12px;
  letter-spacing: 0.08em;
}
</style>
