(() => {
  const V = window.vanta;
  if (!V || V.ROLE !== 'player' || V.at) return;

  const { S, root, post } = V;
  const LEVELS = ['hd2160', 'hd1440', 'hd1080', 'hd720', 'large', 'medium', 'small', 'tiny'];
  const TONE = { normal: [0, 0, 0, 1], bass: [9, 0, 0, 0.9], voice: [-6, 5, -2, 1], night: [-3, 2, -3, 1.15] };
  const part = { a: null, b: null };
  let holding = false;
  let tuned = '';
  let caption = '';
  let loudFor = '';
  let ownLevel = '';
  let ownSpeed = '';
  let ear = null;

  const player = () => document.querySelector('#movie_player');
  const video = () => document.querySelector('#movie_player video');
  const inAd = () => !!document.querySelector('#movie_player.ad-showing');
  const videoId = () => location.pathname === '/watch' ? new URLSearchParams(location.search).get('v') || '' : '';

  const setLevel = (level) => {
    const p = player();
    if (level === 'auto') return p.setPlaybackQualityRange('auto', 'auto');
    const levels = p.getAvailableQualityLevels();
    const best = LEVELS.slice(LEVELS.indexOf(level)).find((x) => levels.includes(x));
    if (best) p.setPlaybackQualityRange(best, best);
  };

  const tune = () => {
    const p = player();
    const id = videoId();
    if (!p || !id || !p.setPlaybackRate || inAd() || !video() || video().readyState < 1) return;
    const want = [id, S.quality, S.speed].join('|');
    if (tuned === want) return;
    const first = !tuned;
    tuned = want;
    ownLevel = '';
    ownSpeed = '';
    caption = '';
    if (!first || S.speed !== '1') p.setPlaybackRate(Number(S.speed));
    if (!first || S.quality !== 'auto') setLevel(S.quality);
  };

  const unmute = () => {
    const p = player();
    const id = videoId();
    if (!p || !p.isMuted || loudFor === id) return;
    loudFor = id;
    if (p.isMuted()) p.unMute();
  };

  const sound = () => {
    const v = video();
    const plain = S.sound === 'normal' && S.boost === '100';
    if (!v || (!ear && plain)) return;
    if (!ear) ear = { context: new AudioContext({ latencyHint: 'playback' }), made: new WeakMap() };
    const c = ear.context;
    let n = ear.made.get(v);
    if (!n) {
      const source = c.createMediaElementSource(v);
      const [low, mid, high] = [c.createBiquadFilter(), c.createBiquadFilter(), c.createBiquadFilter()];
      const [gain, soft, stop] = [c.createGain(), c.createDynamicsCompressor(), c.createDynamicsCompressor()];
      low.type = 'lowshelf';
      low.frequency.value = 110;
      mid.type = 'peaking';
      mid.frequency.value = 2400;
      mid.Q.value = 0.8;
      high.type = 'highshelf';
      high.frequency.value = 7000;
      stop.threshold.value = -3;
      stop.knee.value = 0;
      stop.ratio.value = 20;
      stop.attack.value = 0.002;
      stop.release.value = 0.12;
      source.connect(low).connect(mid).connect(high).connect(soft).connect(gain).connect(stop).connect(c.destination);
      n = { low, mid, high, gain, soft };
      ear.made.set(v, n);
    }
    const [low, mid, high, level] = TONE[S.sound] || TONE.normal;
    const night = S.sound === 'night';
    const glide = (target, value) => target.setTargetAtTime(value, c.currentTime, 0.05);
    glide(n.low.gain, low);
    glide(n.mid.gain, mid);
    glide(n.high.gain, high);
    glide(n.gain.gain, level * Math.max(1, Math.min(3, Number(S.boost) / 100)));
    n.soft.threshold.value = night ? -34 : 0;
    n.soft.ratio.value = night ? 8 : 1;
    n.soft.knee.value = night ? 12 : 0;
    if (c.state === 'suspended') c.resume();
  };

  const tracks = (p) => {
    const response = p.getPlayerResponse && p.getPlayerResponse();
    const list = response && response.captions && response.captions.playerCaptionsTracklistRenderer;
    return ((list && list.captionTracks) || []).map((track) => [
      track.languageCode,
      (track.name.simpleText || (track.name.runs || []).map((run) => run.text).join('') || track.languageCode)
    ]);
  };

  const send = () => {
    const p = player();
    const v = video();
    const id = videoId();
    if (!p || !v || !p.getVideoData || !id) return;
    const data = p.getVideoData() || {};
    const ready = data.video_id === id && v.readyState > 0;
    const ad = inAd();
    const live = !!data.isLive || v.duration === Infinity;
    const box = document.querySelector('#player-container-id');
    const height = root.classList.contains('vanta-full') ? 0 : box ? box.getBoundingClientRect().height : 0;
    const active = ready && !ad && (live || v.duration > 0);
    root.classList.toggle('vanta-ctl', active);
    if (height) root.style.setProperty('--vanta-ph', height + 'px');
    const quality = p.getPlaybackQualityLabel ? p.getPlaybackQualityLabel() : '';
    post({
      t: 'state', id, title: data.title || '', by: data.author || '', at: v.currentTime || 0,
      length: ready && isFinite(v.duration) ? v.duration : 0, paused: v.paused, ad, live, height,
      tall: v.videoHeight > v.videoWidth, quality: ownLevel || (S.quality === 'auto' ? 'auto' : quality),
      levels: [['auto', 'Auto' + (quality ? ' (' + quality + ')' : '')]].concat(
        (p.getAvailableQualityData ? p.getAvailableQualityData() : []).filter((x) => x.isPlayable).map((x) => [x.quality, x.qualityLabel])
      ),
      caption, captions: tracks(p), speed: ownSpeed || S.speed
    });
  };

  Object.assign(V, {
    at: true,
    play() {
      const p = player();
      if (!p) return;
      const v = video();
      if (v && v.ended) p.seekTo(0, true);
      p.playVideo();
    },
    seek(time) {
      const p = player();
      if (p) p.seekTo(time, true);
    },
    next() {
      const p = player();
      if (p) p.nextVideo();
    },
    level(level) {
      ownLevel = level;
      setLevel(level);
      send();
    },
    speed(value) {
      ownSpeed = value;
      player().setPlaybackRate(Number(value));
      send();
    },
    caption(code) {
      const p = player();
      caption = code;
      if (code) p.loadModule('captions');
      setTimeout(() => p.setOption('captions', 'track', code ? { languageCode: code } : {}), code ? 400 : 0);
      send();
    },
    loop(a, b) {
      Object.assign(part, { a, b });
    },
    hold(on) {
      holding = on;
    },
    full(on) {
      root.classList.toggle('vanta-full', on);
      window.dispatchEvent(new Event('resize'));
    },
    pip(on) {
      const v = video();
      if (!v || !v.webkitSetPresentationMode) return;
      const now = v.webkitPresentationMode === 'picture-in-picture';
      if (now !== on) v.webkitSetPresentationMode(on ? 'picture-in-picture' : 'inline');
    }
  });
  V.onSet.push(tune, sound);

  window.addEventListener('ended', (event) => {
    if (!holding || inAd() || event.target !== video()) return;
    event.stopImmediatePropagation();
    send();
    post({ t: 'ended' });
  }, true);

  window.addEventListener('click', (event) => {
    if (!event.target.closest || !event.target.closest('.fullscreen-icon')) return;
    event.preventDefault();
    event.stopImmediatePropagation();
    post({ t: 'full' });
  }, true);

  document.addEventListener('playing', () => {
    unmute();
    tune();
    sound();
    send();
  }, true);
  document.addEventListener('pause', send, true);
  document.addEventListener('seeked', send, true);

  setInterval(send, 400);
  setInterval(() => {
    const v = video();
    if (part.b !== null && v && !v.paused && v.currentTime >= part.b) v.currentTime = part.a || 0;
  }, 100);
})();
