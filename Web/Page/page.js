(() => {
  if (!/(^|\.)youtube\.com$/.test(location.hostname)) return;

  const pref = (document.cookie.match(/(?:^|; )PREF=([^;]*)/) || [])[1] || '';
  if (!/(^|&)f6=/.test(pref)) {
    const value = pref ? pref + '&f6=400' : 'f6=400';
    document.cookie = 'PREF=' + value + '; domain=.youtube.com; path=/; max-age=31536000; secure';
  }

  const addStyle = () => {
    if (document.getElementById('vanta-style')) return;
    const style = document.createElement('style');
    style.id = 'vanta-style';
    style.textContent = atob('__CSS__');
    (document.head || document.documentElement).appendChild(style);
  };
  if (document.documentElement) addStyle();
  document.addEventListener('DOMContentLoaded', addStyle);

  const tell = (on) => window.webkit.messageHandlers.vanta.postMessage(on);
  document.addEventListener('webkitbeginfullscreen', () => tell(true), true);
  document.addEventListener('webkitendfullscreen', () => tell(false), true);
  window.addEventListener('pagehide', () => tell(false));

  const names = { home: 'pivot-w2w', shorts: 'pivot-shorts', subs: 'pivot-subs', you: 'pivot-library' };

  window.vantaOpen = (name, path) => {
    const button = document.querySelector('ytm-pivot-bar-renderer .' + names[name]);
    if (button) button.click();
    else location.href = path;
  };

  window.vantaMini = () => {
    const video = [...document.querySelectorAll('video')].find((v) => v.readyState > 0);
    if (!video || !video.webkitSetPresentationMode) return;
    const open = video.webkitPresentationMode === 'picture-in-picture';
    video.webkitSetPresentationMode(open ? 'inline' : 'picture-in-picture');
  };
})();
