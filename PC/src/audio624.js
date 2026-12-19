const soundUrls624 = {
  portao_metal: ['music/sfx660/portao-metal.mp3'],
  madeira: [
    'music/sfx628/madeira0.mp3',
    'music/sfx628/madeira1.mp3',
    'music/sfx628/madeira2.mp3',
  ],
  azulejo: [
    'music/sfx628/azulejo0.mp3',
    'music/sfx628/azulejo1.mp3',
    'music/sfx628/azulejo2.mp3',
  ],
  grama: [
    'music/sfx628/grama0.mp3',
    'music/sfx628/grama1.mp3',
    'music/sfx628/grama2.mp3',
    'music/sfx628/grama3.mp3',
    'music/sfx628/grama4.mp3',
    'music/sfx628/grama5.mp3',
  ],
  terra: [
    'music/sfx628/terra0.mp3',
    'music/sfx628/terra1.mp3',
    'music/sfx628/terra2.mp3',
    'music/sfx628/terra3.mp3',
  ],
  asfalto: [
    'music/sfx628/asfalto0.mp3',
    'music/sfx628/asfalto1.mp3',
    'music/sfx628/asfalto2.mp3',
  ],
  calcada: [
    'music/sfx628/calcada0.mp3',
    'music/sfx628/calcada1.mp3',
    'music/sfx628/calcada2.mp3',
  ],
  soco_esforco: [
    'music/sfx628/player3.mp3',
    'music/sfx628/player4.mp3',
    'music/sfx628/player6.mp3',
  ],
  chute_esforco: [
    'music/sfx628/player2.mp3',
    'music/sfx628/player3.mp3',
    'music/sfx628/player4.mp3',
  ],
  soco_impacto: [
    'music/sfx628/soco_impacto0.mp3',
    'music/sfx628/soco_impacto1.mp3',
  ],
  chute_impacto: [
    'music/sfx628/chute_impacto2.mp3',
    'music/sfx628/chute_impacto0.mp3',
  ],
  personagem_dor: [
    'music/sfx628/player1.mp3',
    'music/sfx628/player2.mp3',
    'music/sfx628/player6.mp3',
  ],
  personagem_morte: ['music/sfx628/player5.mp3'],
  inimigo_presenca: [
    'music/sfx628/inimigo_presenca0.mp3',
    'music/sfx628/inimigo_presenca1.mp3',
    'music/sfx628/inimigo_presenca2.mp3',
  ],
  inimigo_ataque: [
    'music/sfx628/inimigo_ataque0.mp3',
    'music/sfx628/inimigo_ataque1.mp3',
  ],
  inimigo_dor: [
    'music/sfx628/inimigo_dor0.mp3',
    'music/sfx628/inimigo_dor1.mp3',
  ],
  inimigo_morte: [
    'music/sfx628/inimigo_morte0.mp3',
    'music/sfx628/inimigo_morte1.mp3',
  ],
  vidro: ['music/sfx624/vidro.mp3'],
  janela_presenca: ['music/sfx627/vomit.mp3'],
  janela_ataque: ['music/sfx627/gag.mp3'],
  janela_dor: ['music/sfx627/vomit.mp3'],
  janela_morte: ['music/sfx627/gag.mp3', 'music/sfx627/vomit.mp3'],
  mulher_presenca: ['music/sfx628/female0.mp3', 'music/sfx628/female1.mp3'],
  mulher_ataque: ['music/sfx628/female2.mp3', 'music/sfx628/female3.mp3'],
  mulher_dor: ['music/sfx628/female4.mp3', 'music/sfx628/female5.mp3'],
  mulher_morte: ['music/sfx628/female_scream.mp3'],
  porta_abrir: ['music/sfx628/PT01.mp3'],
  macaneta: ['music/sfx628/macaneta633.mp3'],
  menino_presenca: ['music/sfx661/menino_presenca.mp3'],
  menino_ataque: ['music/sfx661/menino_ataque.mp3'],
  menino_dor: ['music/sfx661/menino_dor.mp3'],
  menino_morte: ['music/sfx661/menino_morte.mp3'],
  menino_levantar: ['music/sfx661/menino_levantar.mp3'],
  telefone_toca: ['music/phone711/telefone_toca.wav'],
  telefone_desligado: ['music/phone711/telefone_desligado.wav'],
  telefone_save: ['music/phone734/telefone_save.mp3'],
  telefone_load: ['music/phone734/telefone_load.mp3'],
};

const steps48={madeira:'Wood',grama:'Grass',terra:'Dirt',calcada:'Stone',asfalto:'Concrete',cascalho:'Gravel',concreto:'Concrete',azulejo:'Stone',metal:'Metal',escada:'Stairs'};
for (const [name,material] of Object.entries(steps48))
  soundUrls624[name]=Array.from({length:material==='Stone'?4:material==='Grass'?6:5},(_,i)=>'music/steps48/'+material+i+'.ogg');

(() => {
  const state = (window.audio624 = {
    ready: false,
    errors: [],
    events: [],
    transitions: [],
  });
  let ctx,
    buffers = {},
    indices = {},
    voices = {},
    priorities = {},
    lastVoice = {},
    previous = window.step292Event;
  const veil = document.createElement('div');
  veil.id = 'fade624';
  Object.assign(veil.style, {
    position: 'fixed',
    inset: 0,
    background: '#000',
    opacity: '0',
    pointerEvents: 'none',
    zIndex: '9999',
    transition: 'opacity .75s ease-in-out',
  });
  document.body.appendChild(veil);
  async function load() {
    ctx = ctx || new (window.AudioContext || window.webkitAudioContext)();
    await ctx.resume();
    await Promise.all(
      Object.entries(soundUrls624).map(async ([name, files]) => {
        buffers[name] = await Promise.all(
          files.map(async (url) => {
            const r = await fetch(url);
            if (!r.ok) throw Error(url);
            return ctx.decodeAudioData(await r.arrayBuffer());
          }),
        );
      }),
    );
    state.ready = true;
  }
  document
    .getElementById('play')
    .addEventListener('click', () =>
      load().catch((e) => state.errors.push(String(e))),
    );
  function effect(name) {
    state.events.push(name);
    if (!state.ready || !buffers[name]) return;
    const array = buffers[name],
      i = indices[name] || 0;
    indices[name] = (i + (steps48[name] ? 1+Math.floor(Math.random()*(array.length-1)) : 1)) % array.length;
    const channel =
      name === 'porta_abrir' || name === 'portao_metal' || name === 'macaneta'
        ? 'door'
        : name.startsWith('janela_')
          ? 'window'
          : name.startsWith('mulher_')
            ? 'woman'
            : name.startsWith('menino_')
              ? 'fieldBoy'
              : name.startsWith('inimigo_')
                ? 'enemy'
                : name.endsWith('_esforco') || name.startsWith('personagem_')
                  ? 'player'
                  : null;
    const priority = name.endsWith('_morte')
      ? 3
      : name.endsWith('_dor')
        ? 2
        : name.endsWith('_presenca')
          ? 0
          : 1;
    if (channel && channel !== 'window') {
      if (
        name.endsWith('_ataque') &&
        lastVoice[channel] &&
        ctx.currentTime - lastVoice[channel] < 1.8
      )
        return;
      if (
        voices[channel] &&
        (name.endsWith('_presenca') || priority < (priorities[channel] || 0))
      )
        return;
    }
    if (channel && voices[channel]) {
      if (name.endsWith('_presenca')) return;
      try {
        voices[channel].stop();
      } catch (e) {}
    }
    if (channel) {
      priorities[channel] = priority;
      lastVoice[channel] = ctx.currentTime;
    }
    const source = ctx.createBufferSource(),
      gain = ctx.createGain();
    source.buffer = array[i];
    gain.gain.value =
      {
        cascalho: 0.21,metal: 0.17, escada: 0.19, concreto: 0.18, madeira: 0.22,
        azulejo: 0.18,
        grama: 0.21,
        terra: 0.2,
        asfalto: 0.18,
        calcada: 0.19,
        menino_presenca: 0.13,
        menino_levantar: 0.22,
        menino_ataque: 0.24,
        menino_dor: 0.26,
        menino_morte: 0.27,
        vidro: 0.8,
        portao_metal: 0.38,
        porta_abrir: 0.36,
        macaneta: 0.38,
        soco_esforco: 0.22,
        chute_esforco: 0.25,
        soco_impacto: 0.48,
        chute_impacto: 0.54,
        personagem_dor: 0.3,
        personagem_morte: 0.34,
        inimigo_presenca: 0.18,
        inimigo_ataque: 0.32,
        inimigo_dor: 0.36,
        inimigo_morte: 0.36,
        janela_presenca: 0.17,
        janela_ataque: 0.28,
        janela_dor: 0.28,
        janela_morte: 0.3,
        mulher_presenca: 0.13,
        mulher_ataque: 0.24,
        mulher_dor: 0.29,
        mulher_morte: 0.32,
      }[name] || 0.35;
    if (
      Object.keys(steps48).includes(
        name,
      )
    )
      source.playbackRate.value = 0.97 + Math.random() * 0.06;
    if (channel) voices[channel] = source;
    if (
      (channel === 'player' || channel === 'woman') &&
      window.ambient623Duck628
    )
      window.ambient623Duck628();
    if (
      Object.keys(steps48).includes(
        name,
      )
    ) {
      const high = ctx.createBiquadFilter(),
        low = ctx.createBiquadFilter(),
        harsh = ctx.createBiquadFilter();
      high.type = 'highpass';
      high.frequency.value = 95;
      low.type = 'lowpass';
      low.frequency.value = 4200;
      harsh.type = 'peaking';
      harsh.frequency.value = 2200;
      harsh.Q.value = 0.8;
      harsh.gain.value = -3;
      source.connect(high);
      high.connect(harsh);
      harsh.connect(low);
      low.connect(gain);
    } else source.connect(gain);
    gain.connect(window.pcGameBus?.(ctx) || ctx.destination);
    source.onended = () => {
      if (channel && voices[channel] === source) delete voices[channel];
      source.disconnect();
      gain.disconnect();
    };
    source.start();
  }
  window.step292Event = (text) => {
    if (!text.startsWith('STEP292|')) return previous && previous(text);
    const name = text.split('|')[1];
    if (!soundUrls624[name]) return previous && previous(text);
    effect(name);
  };
  window.gameAudio624Event = (text) => {
    if (text.startsWith('SFX624|')) effect(text.split('|')[1]);
    if (text.startsWith('TRANSITION624|')) {
      const phase = text.split('|')[1];
      state.transitions.push({ phase, time: performance.now() });
      if (phase === 'out') {
        veil.style.transition = 'opacity .75s ease-in-out';
        veil.style.opacity = '1';
        window.ambient623Event && window.ambient623Event('AMBIENT623|off');
      }
      if (phase === 'in') {
        veil.style.transition = 'opacity 1s ease-in-out';
        veil.style.opacity = '0';
      }
    }
  };
})();
