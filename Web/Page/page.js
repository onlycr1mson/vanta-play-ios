(() => {
  if (!/(^|\.)youtube\.com$/.test(location.hostname) || /^accounts\./.test(location.hostname)) return;

  const ROLE = '__ROLE__';
  const root = document.documentElement;
  const post = (message) => window.webkit.messageHandlers.vanta.postMessage(message);
  const S = { accent: 'red', noShorts: false, focus: false, quality: 'auto', speed: '1', sound: 'normal', boost: '100', keepGoing: false };
  const APP_LINKS = ['intent:', 'vnd.youtube', 'youtube:', 'apps.apple.com', 'itunes.apple.com'].map((x) => `dialog a[href*="${x}"]`).join(',');
  const CHIPS = '.ytChipShapeButtonReset[role=tab], ytm-chip-cloud-chip-renderer';
  const room = { top: 0, home: 0, bottom: 110 };
  const V = { S, ROLE, root, post, onSet: [] };
  let chipsNow = '';

  const pref = (document.cookie.match(/(?:^|; )PREF=([^;]*)/) || [])[1] || '';
  if (!/(^|&)f6=/.test(pref)) {
    document.cookie = 'PREF=' + (pref ? pref + '&f6=400' : 'f6=400') + '; domain=.youtube.com; path=/; max-age=31536000; secure';
    if (!sessionStorage.getItem('vanta-dark')) {
      sessionStorage.setItem('vanta-dark', '1');
      location.reload();
      return;
    }
  }

  const styleTag = (id, text) => {
    let tag = document.getElementById(id);
    if (!tag) {
      tag = document.createElement('style');
      tag.id = id;
      (document.head || root).appendChild(tag);
    }
    if (tag.textContent !== text) tag.textContent = text;
  };
  const addStyle = () => styleTag('vanta-style', atob('__CSS__'));

  const darker = (value) => {
    const v = value.replace(/\s/g, '').toLowerCase();
    if (/^(#0f0f0f|rgb\(15,15,15\))$/.test(v)) return '#050505';
    if (/^#(1f1f1f|212121|272727|282828|303030|3e3e3e|3f3f3f)$/.test(v)) return '#111111';
    if (/^rgba\(15,15,15,/.test(v)) return v.replace('15,15,15', '5,5,5');
    if (/^rgba\(255,255,255,0?\.1\)$/.test(v)) return 'rgba(255,255,255,0.06)';
    if (/^rgba\(255,255,255,0?\.15\)$/.test(v)) return 'rgba(255,255,255,0.08)';
    if (/^rgba\(255,255,255,0?\.2\)$/.test(v)) return 'rgba(255,255,255,0.1)';
    return '';
  };
  let sheetsSeen = -1;
  const darken = () => {
    if (document.styleSheets.length === sheetsSeen) return;
    sheetsSeen = document.styleSheets.length;
    const old = document.getElementById('vanta-dark');
    if (old) old.textContent = '';
    const names = new Set();
    for (const sheet of document.styleSheets) {
      let rules;
      try { rules = sheet.cssRules; } catch { continue; }
      for (const rule of rules) if (rule.style) for (const name of rule.style) if (name.startsWith('--')) names.add(name);
    }
    const now = getComputedStyle(root);
    let text = '';
    for (const name of names) {
      const next = darker(now.getPropertyValue(name));
      if (next) text += `${name}:${next}!important;`;
    }
    styleTag('vanta-dark', `:root,html[darker-dark-theme],html[dark]{${text}}`);
    sheetsSeen = document.styleSheets.length;
  };

  const layout = () => {
    const shorts = location.pathname.startsWith('/shorts');
    const top = shorts ? 0 : room.top + (location.pathname === '/' ? room.home : 0);
    root.style.setProperty('--vanta-top', top + 'px');
    root.style.setProperty('--vanta-room', room.top + 'px');
    root.style.setProperty('--vanta-bottom', room.bottom + 'px');
  };

  const chipName = (chip) => chip.textContent.replace(/\s+/g, ' ').trim();
  const chipOn = (chip) => chip.getAttribute('aria-selected') === 'true' || chip.getAttribute('selected') === 'true' || /\bselected\b/.test(chip.className);
  const findChips = () => location.pathname === '/' ? [...document.querySelectorAll(CHIPS)].filter((chip) => chipName(chip)) : [];
  const sendChips = () => {
    if (ROLE !== 'page' || location.pathname !== '/') {
      root.classList.remove('vanta-chips');
      return;
    }
    const list = findChips().map((chip) => ({ n: chipName(chip), on: chipOn(chip) }));
    root.classList.toggle('vanta-chips', list.length > 0);
    const now = JSON.stringify(list);
    if (now === chipsNow) return;
    chipsNow = now;
    post({ t: 'chips', list });
  };

  const tidy = () => {
    const link = document.querySelector(APP_LINKS);
    const close = link && link.closest('dialog').querySelector('button');
    if (close) close.click();
    if (!S.keepGoing) return;
    for (const box of document.querySelectorAll('dialog, .dialog')) {
      if (!box.offsetHeight || !/continue watching/i.test(box.textContent)) continue;
      const buttons = box.querySelectorAll('button');
      if (buttons.length) buttons[buttons.length - 1].click();
    }
  };

  const MODAL = ['bottom-sheet-open', 'engagement-panel-open', 'modal-open-body'];
  const watchModal = () => {
    let was = false;
    const check = () => {
      const on = MODAL.some((name) => document.body.hasAttribute(name));
      if (on !== was) post({ t: 'modal', on });
      was = on;
    };
    new MutationObserver(check).observe(document.body, { attributes: true });
  };

  window.vanta = Object.assign(V, {
    set(next) {
      Object.assign(S, next);
      root.dataset.vantaAccent = S.accent;
      root.classList.toggle('vanta-noshorts', S.noShorts);
      root.classList.toggle('vanta-focus', S.focus);
      for (const run of V.onSet) run();
    },
    room(top, home, bottom) {
      Object.assign(room, { top, home, bottom });
      layout();
    },
    chip(name) {
      const chip = findChips().find((x) => chipName(x) === name);
      if (!chip) return;
      (chip.matches('button') ? chip : chip.querySelector('button, .chip-container') || chip).click();
      setTimeout(sendChips, 150);
    },
    top() {
      window.scrollTo({ top: 0, behavior: 'smooth' });
    },
    pause() {
      for (const video of document.querySelectorAll('video')) video.pause();
    },
    stop() {
      for (const video of document.querySelectorAll('video')) video.pause();
    }
  });

  root.classList.add('vanta-' + ROLE);
  addStyle();
  document.addEventListener('DOMContentLoaded', () => {
    addStyle();
    watchModal();
  });

  window.addEventListener('click', (event) => {
    const link = event.target.closest && event.target.closest('a[href]');
    const button = event.target.closest && event.target.closest('button');
    if (!link || (button && link.contains(button)) || link.getAttribute('href').startsWith('#')) return;
    const url = new URL(link.href, location.href);
    if (url.hostname !== location.hostname || ['/redirect', '/signin'].includes(url.pathname)) return;
    const watch = url.pathname === '/watch';
    if (watch === (ROLE === 'player')) return;
    event.preventDefault();
    event.stopImmediatePropagation();
    post({ t: watch ? 'open' : 'browse', url: url.href });
  }, true);

  document.addEventListener('playing', (event) => {
    if (event.target.muted && ROLE === 'page' && !location.pathname.startsWith('/shorts')) return;
    post({ t: 'play' });
  }, true);
  document.addEventListener('pause', () => post({ t: 'pause' }), true);

  setInterval(() => {
    layout();
    darken();
    sendChips();
    tidy();
  }, 700);
  post({ t: 'ready' });
})();
