(() => {
  if (!/(^|\.)youtube\.com$/.test(location.hostname) || /^accounts\./.test(location.hostname)) return;

  const root = document.documentElement;
  const post = (message) => window.webkit.messageHandlers.vanta.postMessage(message);
  const S = { accent: 'red', noShorts: false, quality: 'auto', speed: '1', keepGoing: false };
  const LEVELS = ['hd2160', 'hd1440', 'hd1080', 'hd720', 'large', 'medium', 'small', 'tiny'];
  const APP_LINKS = ['intent:', 'vnd.youtube', 'youtube:', 'apps.apple.com', 'itunes.apple.com'].map((x) => `dialog a[href*="${x}"]`).join(',');
  let tuned = '';

  const pref = (document.cookie.match(/(?:^|; )PREF=([^;]*)/) || [])[1] || '';
  if (!/(^|&)f6=/.test(pref)) {
    document.cookie = 'PREF=' + (pref ? pref + '&f6=400' : 'f6=400') + '; domain=.youtube.com; path=/; max-age=31536000; secure';
    if (!sessionStorage.getItem('vanta-dark')) {
      sessionStorage.setItem('vanta-dark', '1');
      location.reload();
      return;
    }
  }

  const addStyle = () => {
    if (document.getElementById('vanta-style')) return;
    const style = document.createElement('style');
    style.id = 'vanta-style';
    style.textContent = atob('__CSS__');
    (document.head || root).appendChild(style);
  };

  const mainVideo = () => document.querySelector('#movie_player video') || document.querySelector('video');
  const inPip = (video) => video.webkitPresentationMode === 'picture-in-picture';

  const tune = () => {
    const player = document.querySelector('#movie_player');
    const id = new URLSearchParams(location.search).get('v');
    if (!player || !id || location.pathname !== '/watch' || player.classList.contains('ad-showing')) return;
    const want = [id, S.quality, S.speed].join('|');
    if (tuned === want || !player.setPlaybackRate) return;
    const first = !tuned;
    tuned = want;
    if (!first || S.speed !== '1') player.setPlaybackRate(Number(S.speed));
    if (S.quality === 'auto') {
      if (!first) player.setPlaybackQualityRange('auto', 'auto');
      return;
    }
    const levels = player.getAvailableQualityLevels();
    const best = LEVELS.slice(LEVELS.indexOf(S.quality)).find((level) => levels.includes(level));
    if (best) player.setPlaybackQualityRange(best, best);
  };

  const tidy = () => {
    const link = document.querySelector(APP_LINKS);
    const close = link && link.closest('dialog').querySelector('button');
    if (close) close.click();
    const open = document.querySelector('.mobile-topbar-header-sign-in-button');
    if (open && /open app/i.test(open.textContent)) open.style.display = 'none';
    if (!S.keepGoing) return;
    for (const box of document.querySelectorAll('dialog, .dialog')) {
      if (!box.offsetHeight || !/continue watching/i.test(box.textContent)) continue;
      const buttons = box.querySelectorAll('button');
      if (buttons.length) buttons[buttons.length - 1].click();
    }
  };

  window.vanta = {
    set(next) {
      Object.assign(S, next);
      root.dataset.vantaAccent = S.accent;
      root.classList.toggle('vanta-noshorts', S.noShorts);
      tune();
    },
    full(on) {
      root.classList.toggle('vanta-full', on);
      window.dispatchEvent(new Event('resize'));
    },
    pip() {
      const video = mainVideo();
      if (video && video.webkitSetPresentationMode) video.webkitSetPresentationMode(inPip(video) ? 'inline' : 'picture-in-picture');
    },
    top() {
      window.scrollTo({ top: 0, behavior: 'smooth' });
    },
    pause() {
      for (const video of document.querySelectorAll('video')) if (!inPip(video)) video.pause();
    },
    stop() {
      for (const video of document.querySelectorAll('video')) video.pause();
    }
  };

  if (root) addStyle();
  document.addEventListener('DOMContentLoaded', addStyle);

  document.addEventListener('playing', (event) => {
    if (event.target.muted && location.pathname !== '/watch') return;
    post({ t: 'play' });
    tune();
  }, true);
  document.addEventListener('pause', () => post({ t: 'pause' }), true);

  window.addEventListener('click', (event) => {
    if (!event.target.closest || !event.target.closest('.fullscreen-icon')) return;
    event.preventDefault();
    event.stopImmediatePropagation();
    const video = mainVideo();
    post({ t: 'full', tall: !!video && video.videoHeight > video.videoWidth });
  }, true);

  setInterval(tidy, 800);
  post({ t: 'ready' });
})();
