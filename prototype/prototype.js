/* Somnia REST 原型画板 · 交互脚本（无依赖，file:// 直接可用） */
(function () {
  'use strict';

  /* ── 1. 主题切换：切换 <html data-theme="…"> ───────────────── */
  var themeButtons = document.querySelectorAll('[data-set-theme]');
  function applyTheme(name) {
    document.documentElement.setAttribute('data-theme', name);
    themeButtons.forEach(function (b) {
      b.setAttribute('aria-pressed', String(b.dataset.setTheme === name));
    });
  }
  themeButtons.forEach(function (b) {
    b.addEventListener('click', function () { applyTheme(b.dataset.setTheme); });
  });
  applyTheme('moonlit');

  /* 键盘 1–4 快速切换主题 */
  var order = ['moonlit', 'dusk', 'lavender', 'paper'];
  document.addEventListener('keydown', function (e) {
    if (e.metaKey || e.ctrlKey || e.altKey) return;
    var i = order.indexOf(document.documentElement.getAttribute('data-theme'));
    if (e.key >= '1' && e.key <= '4') applyTheme(order[+e.key - 1]);
    else if (e.key === 'ArrowRight' && e.shiftKey) applyTheme(order[(i + 1) % 4]);
    else if (e.key === 'ArrowLeft' && e.shiftKey) applyTheme(order[(i + 3) % 4]);
  });

  /* ── 2. 滑块：拖动时更新数值标签与已填充轨道 ───────────────── */
  function fmt(mins, unit) {
    if (unit === 'm') return mins + ' min';
    var h = Math.floor(mins / 60), m = mins % 60;
    return h + 'h' + (m ? ' ' + m + 'm' : '');
  }
  document.querySelectorAll('[data-slider]').forEach(function (row) {
    var input = row.querySelector('input[type="range"]');
    var out = row.querySelector('.val');
    var unit = row.dataset.unit || 'm';
    function sync() {
      var min = +input.min, max = +input.max;
      input.style.setProperty('--fill', ((input.value - min) / (max - min) * 100) + '%');
      out.textContent = fmt(+input.value, unit);
    }
    input.addEventListener('input', sync);
    sync();
  });

  /* ── 3. 单选式分组：分段控件 / 语气卡 / 原因标签 / 时间 chip ── */
  document.querySelectorAll('[data-choice-group]').forEach(function (group) {
    var attr = group.dataset.attr || null;
    var items = Array.prototype.filter.call(group.children, function (el) {
      return el.tagName === 'BUTTON';
    });
    items.forEach(function (item) {
      var a = attr || (item.hasAttribute('aria-checked') ? 'aria-checked' : 'aria-pressed');
      item.addEventListener('click', function () {
        items.forEach(function (o) { o.setAttribute(a, 'false'); });
        item.setAttribute(a, 'true');
      });
    });
  });

  /* ── 4. 多选式：受限 App 方块、单个勾选项 ─────────────────── */
  document.querySelectorAll('[data-toggle-group] > button, [data-toggle]').forEach(function (el) {
    el.addEventListener('click', function () {
      el.setAttribute('aria-pressed', el.getAttribute('aria-pressed') === 'true' ? 'false' : 'true');
    });
  });

  /* ── 5. 缓冲屏 15 秒读秒（与 CSS 进度环同周期） ───────────── */
  document.querySelectorAll('[data-countdown]').forEach(function (el) {
    var total = +el.dataset.countdown || 15;
    var n = total;
    setInterval(function () {
      n = n > 0 ? n - 1 : total;
      el.textContent = n;
    }, 1000);
  });
})();
