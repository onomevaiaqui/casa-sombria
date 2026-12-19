(() => {
  const urls = {
    H01: 'music/ambient631/house.ogg',
    B01: 'music/ambient631/battle-loop.ogg',
    BI: 'music/ambient631/battle-intro.ogg',
    L01: 'music/ambient623/L01.ogg',
    N02: 'music/ambient623/N02.ogg',
    D02: 'music/ambient623/D02.ogg',
  };
  const levels = { H01: 0.24, B01: 0.3, L01: 0.24, N02: 0.34, D02: 0.3 };
  const state = (window.audio623 = {
    wanted: 'off',
    active: 'off',
    events: [],
    ready: false,
    errors: [],
  });
  let context,
    buffers = {},
    playing = null,
    loading,
    spatialGain = 1;
  const menuBytes = fetch(urls.D02).then((r) => {
    if (!r.ok) throw Error('D02: ' + r.status);
    return r.arrayBuffer();
  });
  menuBytes.catch((e) => state.errors.push(String(e)));
  function select(code) {
    state.wanted = code;
    if (!state.ready || (state.active === code && playing)) return;
    if (code !== 'off' && !buffers[code]) return;
    const now = context.currentTime,
      battleEnding = state.active === 'B01' && code !== 'B01',
      fadeOut = battleEnding ? 4 : 1.1,
      startAt = now + (battleEnding && code === 'L01' ? 4 : 0),
      fadeIn = code === 'D02' ? 0.22 : code === 'B01' ? 0.7 : 1.1;
    state.fade = {
      from: state.active,
      to: code,
      inSeconds: fadeIn,
      outSeconds: fadeOut,
    };
    if (playing) {
      playing.gain.gain.cancelScheduledValues(now);
      playing.gain.gain.setValueAtTime(playing.gain.gain.value, now);
      playing.gain.gain.linearRampToValueAtTime(0, now + fadeOut);
      playing.source.stop(now + fadeOut + 0.05);
      if (playing.intro) playing.intro.stop(now + fadeOut + 0.05);
      playing = null;
    }
    state.active = code;
    if (!buffers[code]) return;
    const source = context.createBufferSource(),
      gain = context.createGain();
    source.buffer = buffers[code];
    source.loop = true;
    gain.gain.setValueAtTime(0, startAt);
    gain.gain.linearRampToValueAtTime(
      levels[code] * spatialGain,
      startAt + fadeIn,
    );
    source.connect(gain);
    gain.connect(window.pcGameBus?.(context) || context.destination);
    let intro = null;
    if (false && code === 'B01' && buffers.BI) {
      intro = context.createBufferSource();
      intro.buffer = buffers.BI;
      intro.connect(gain);
      intro.start(startAt);
      source.start(startAt + buffers.BI.duration);
    } else source.start(startAt);
    playing = { source, gain, intro, startAt };
    state.lastStart = { code, time: performance.now() };
  }
  window.ambient623Duck628 = () => {
    if (!playing || !state.ready || context.currentTime < playing.startAt)
      return;
    const current = playing;
    const now = context.currentTime,
      base = (levels[state.active] || 0) * spatialGain;
    current.gain.gain.cancelScheduledValues(now);
    current.gain.gain.setValueAtTime(current.gain.gain.value, now);
    current.gain.gain.linearRampToValueAtTime(base * 0.65, now + 0.06);
    current.gain.gain.linearRampToValueAtTime(base, now + 1.1);
  };
  window.ambient623Event = (text) => {
    if (text.startsWith('AMBIENTGAIN634|')) {
      spatialGain = Math.max(0, Math.min(1, Number(text.split('|')[1])));
      if (playing) {
        const now = context.currentTime;
        playing.gain.gain.cancelScheduledValues(now);
        playing.gain.gain.setTargetAtTime(
          (levels[state.active] || 0) * spatialGain,
          now,
          0.18,
        );
      }
      return;
    }
    if (!text.startsWith('AMBIENT623|')) return;
    const code = text.split('|')[1];
    state.events.push(code);
    select(code);
  };
  document.getElementById('play').addEventListener('click', () => {
    state.clickedAt = performance.now();
    context =
      context || new (window.AudioContext || window.webkitAudioContext)();
    context.resume();
    loading =
      loading ||
      menuBytes
        .then((bytes) => context.decodeAudioData(bytes))
        .then((buffer) => {
          buffers.D02 = buffer;
          state.ready = true;
          state.menuReadyAt = performance.now();
          select(state.wanted);
          return Promise.all(
            Object.entries(urls)
              .filter(([code]) => code !== 'D02')
              .map(async ([code, url]) => {
                try {
                  const r = await fetch(url);
                  if (!r.ok) throw Error(url + ': ' + r.status);
                  buffers[code] = await context.decodeAudioData(
                    await r.arrayBuffer(),
                  );
                  if (state.wanted === code) select(code);
                } catch (e) {
                  state.errors.push(String(e));
                }
              }),
          );
        })
        .catch((e) => {
          state.errors.push(String(e));
          console.warn('Ambiente:', e);
        });
  });
})();
