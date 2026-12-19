(() => {
  const actions = [
    ['forward', 'Avançar', 'KeyW', 87, 'axis1-'],
    ['backward', 'Recuar', 'KeyS', 83, 'axis1+'],
    ['left', 'Mover / girar à esquerda', 'KeyA', 65, 'axis0-'],
    ['right', 'Mover / girar à direita', 'KeyD', 68, 'axis0+'],
    ['action', 'Ação / selecionar', 'KeyJ', 74, 'b0'],
    ['back', 'Inventário / voltar', 'KeyK', 75, 'b1'],
    ['run', 'Correr / socar mirando', 'KeyL', 76, 'b2'],
    ['aim', 'Mirar / próxima aba', 'KeyH', 72, 'b5'],
    ['kick', 'Chutar mirando / aba anterior', 'KeyM', 77, 'b3'],
    ['pause', 'Pausar', 'KeyP', null, 'b9'],
  ];
  const defaults = Object.fromEntries(
    actions.map((a) => [a[0], { keyboard: a[2], gamepad: a[4] }]),
  );
  const storage = 'ultima-entrega-pc-controls729';
  let bindings = structuredClone(defaults);
  try {
    const saved = JSON.parse(localStorage.getItem(storage));
    for (const a of actions)
      if (
        saved?.[a[0]] &&
        typeof saved[a[0]].keyboard === 'string' &&
        typeof saved[a[0]].gamepad === 'string'
      )
        bindings[a[0]] = saved[a[0]];
  } catch {}
  // Preserve older custom layouts that already used Start or P.
  for (const device of ['keyboard', 'gamepad']) {
    if (
      actions.some(
        ([id]) =>
          id !== 'pause' && bindings[id][device] === bindings.pause[device],
      )
    ) {
      const options =
        device === 'keyboard'
          ? ['KeyP', 'Pause', 'KeyO']
          : ['b9', 'b8', 'b10', 'b11', 'b4', 'b7', 'b6'];
      bindings.pause[device] = options.find(
        (code) =>
          !actions.some(
            ([id]) => id !== 'pause' && bindings[id][device] === code,
          ),
      );
    }
  }
  let root,
    opened = false,
    pending = null,
    focus = 0,
    column = 'keyboard',
    previousRaw = {},
    previousPad = {};
  const keys = new Map(),
    virtual = new Set();
  let padHeld = new Set();
  const rawPads = navigator.getGamepads?.bind(navigator);
  // The adapter owns pad mapping, so the engine must not also use its fixed layout.
  if (rawPads)
    try {
      Object.defineProperty(navigator, 'getGamepads', { value: () => [] });
    } catch {}
  const api = (window.pcControls729 = {
    actions,
    defaults,
    bindings,
    get opened() {
      return opened;
    },
    get pending() {
      return pending;
    },
    open,
    close,
    assign,
    ensureStyle: create,
    release,
  });
  const keyName = (k) =>
    /^Key/.test(k)
      ? k.slice(3)
      : /^Digit/.test(k)
        ? k.slice(5)
        : {
            Space: 'Espaço',
            ArrowUp: '↑',
            ArrowDown: '↓',
            ArrowLeft: '←',
            ArrowRight: '→',
            ShiftLeft: 'Shift esq.',
            ShiftRight: 'Shift dir.',
            Escape: 'Esc',
            Backspace: 'Backspace',
          }[k] || k;
  const aliasLabels = {
    forward: ' / ↑',
    backward: ' / ↓',
    left: ' / ←',
    right: ' / →',
    action: ' / Enter',
    back: ' / Esc',
    run: ' / Shift',
    aim: ' / R',
  };
  const keyboardLabel = (id, k) =>
    keyName(k) + (k === defaults[id].keyboard ? aliasLabels[id] || '' : '');
  const padName = (k) =>
    ({
      b0: 'B (inferior)',
      b1: 'A (direito)',
      b2: 'X (esquerdo)',
      b3: 'Y (superior)',
      b4: 'LB / L1',
      b5: 'RB / R1',
      b6: 'LT / L2',
      b7: 'RT / R2',
      b8: 'Select',
      b9: 'Start',
      b10: 'L3',
      b11: 'R3',
      b12: 'Direcional ↑',
      b13: 'Direcional ↓',
      b14: 'Direcional ←',
      b15: 'Direcional →',
      'axis0-': 'Analógico ←',
      'axis0+': 'Analógico →',
      'axis1-': 'Analógico ↑',
      'axis1+': 'Analógico ↓',
    })[k] || k;
  const cross = { forward: 'b12', backward: 'b13', left: 'b14', right: 'b15' };
  function hasCrossAlias(id) {
    return (
      cross[id] &&
      bindings[id].gamepad === defaults[id].gamepad &&
      !actions.some(([a]) => bindings[a].gamepad === cross[id])
    );
  }
  function joystickLabel(id) {
    const name = padName(bindings[id].gamepad);
    return hasCrossAlias(id)
      ? name.replace('Analógico', 'Analógico / cruz')
      : name;
  }
  // The controls poller keeps running while the WebAssembly loop is paused.
  let playing = false,
    paused = false,
    pausePanel,
    selection = 0,
    confirming = false;
  let volume = 100,
    aim = true,
    blockedInputs = new Set();
  const buses = new Map();
  window.pcGameBus = (ctx) => {
    if (!buses.has(ctx)) {
      const gain = ctx.createGain();
      gain.gain.value = paused ? 0 : volume / 100;
      gain.connect(ctx.destination);
      buses.set(ctx, gain);
    }
    return buses.get(ctx);
  };
  function applyVolume() {
    for (const [ctx, bus] of buses)
      bus.gain.setTargetAtTime(
        paused ? 0 : volume / 100,
        ctx.currentTime,
        0.015,
      );
  }
  function updateLegend() {
    const el = document.querySelector('footer .legend');
    if (!el) return;
    const key = (id) => keyName(bindings[id].keyboard);
    el.textContent =
      key('forward') +
      key('left') +
      key('backward') +
      key('right') +
      ' Mover · ' +
      key('run') +
      ' Correr · ' +
      key('aim') +
      ' + ' +
      key('run') +
      ' Soco · ' +
      key('aim') +
      ' + ' +
      key('kick') +
      ' Chute · ' +
      key('action') +
      ' Ação · ' +
      key('back') +
      ' Inventário · ' +
      key('pause') +
      ' / ' +
      padName(bindings.pause.gamepad) +
      ' Pausa';
  }
  updateLegend();
  function pauseSignal(text) {
    const [, state, v, on] = text.split('|');
    playing = state === 'play';
    volume = Number(v);
    aim = on === '1';
    applyVolume();
  }
  function showPause() {
    if (
      !playing ||
      opened ||
      paused ||
      window.pcSlots733?.opened ||
      window.pcSettings732?.opened ||
      window.pcIntro739?.opened
    )
      return;
    release();
    axisReleaseRequired = true;
    menuDirection = null;
    Module.pauseMainLoop();
    paused = true;
    selection = 0;
    confirming = false;
    applyVolume();
    if (!pausePanel) {
      const style = document.createElement('style');
      style.textContent = `
 #pause876{position:fixed;inset:0;z-index:950;display:grid;place-items:center;background:#040605bb;color:#ede7d7;font:clamp(14px,1.4vw,20px) UltimaPixel,monospace}
 #pause876[hidden]{display:none}
 #pause876 article{box-sizing:border-box;width:min(92vw,540px);padding:clamp(18px,4vh,40px);border:1px solid #646458;background:#10120ff5;box-shadow:0 12px 64px #000;max-height:95vh;overflow:auto}
 #pause876 small{color:#b5b3a6;letter-spacing:.12em;font-size:.72em}
 #pause876 h1{font-weight:400;font-size:1.6em;border-bottom:1px solid #44463d;padding-bottom:.6em;margin:.4em 0}
 #pause876 p{font-size:.83em;line-height:1.6;color:#c7c1ae}
 #pause876 button{display:block;position:relative;width:100%;text-align:left;font:inherit;color:#bcb8ab;border:0;background:none;cursor:pointer;padding:.85em 1.5em}
 #pause876 button.current,#pause876 button:hover,#pause876 button:focus-visible{background:#262a24;color:#fffdf0}
 #pause876 button.current:before{content:'›';position:absolute;left:.45em;color:#ec5142}
 `;
      document.head.append(style);
      pausePanel = document.createElement('section');
      pausePanel.id = 'pause876';
      pausePanel.setAttribute('role', 'dialog');
      pausePanel.setAttribute('aria-modal', 'true');
      pausePanel.setAttribute('aria-labelledby', 'pauseHeading');
      pausePanel.innerHTML =
        '<article><small>A ÚLTIMA ENTREGA</small><h1 id="pauseHeading"></h1><p></p><div></div></article>';
      document.body.append(pausePanel);
    }
    renderPause();
  }
  function renderPause() {
    pausePanel.hidden = false;
    pausePanel.querySelector('h1').textContent = confirming
      ? 'VOLTAR AO MENU?'
      : 'JOGO PAUSADO';
    pausePanel.querySelector('p').textContent = confirming
      ? 'O progresso desde o último salvamento será perdido.'
      : 'Volume ' +
        volume +
        '%  ·  Mira automática ' +
        (aim ? 'ligada' : 'desligada');
    const list = pausePanel.querySelector('div');
    list.replaceChildren();
    const labels = confirming
      ? ['Cancelar', 'Sair sem salvar']
      : ['Continuar', 'Configurações', 'Voltar ao menu principal'];
    labels.forEach((label, i) => {
      const button = document.createElement('button');
      button.type = 'button';
      button.textContent = label;
      button.classList.toggle('current', selection === i);
      button.onclick = () => {
        selection = i;
        pauseNav('confirm');
      };
      list.append(button);
    });
    list.children[selection].focus({ preventScroll: true });
  }
  function finishPause(action) {
    FS.writeFile(
      '/loaded_game/pause876.cmd',
      action + '|' + volume + '|' + Number(aim),
    );
    if (action === 'title') playing = false;
    paused = false;
    pausePanel.hidden = true;
    blockedInputs = new Set(Object.keys(previousRaw));
    axisReleaseRequired = true;
    release();
    applyVolume();
    canvas.focus();
    Module.resumeMainLoop();
  }
  function pauseNav(k) {
    const count = confirming ? 2 : 3;
    if (k === 'back') {
      if (!confirming) return finishPause('resume');
      confirming = false;
      selection = 2;
    } else if (k === 'up' || k === 'down')
      selection = (selection + (k === 'up' ? count - 1 : 1)) % count;
    else if (k === 'confirm') {
      if (confirming) {
        if (selection === 1) return finishPause('title');
        confirming = false;
        selection = 2;
      } else if (selection === 0) return finishPause('resume');
      else if (selection === 1) {
        pausePanel.hidden = true;
        window.pcSettings732Event(
          'SETTINGS732|' + volume + '|' + Number(aim) + '|1',
        );
        return;
      } else {
        confirming = true;
        selection = 0;
      }
    } else return;
    renderPause();
  }
  api.pauseSetting = (value) => {
    if (!paused) return false;
    if (value === 'back') {
      window.pcSettings732Event('SETTINGS732|close');
      renderPause();
    } else if (value === 'controls') {
      window.pcSettings732Event('SETTINGS732|close');
      open();
    } else if (value.startsWith('volume=')) volume = Number(value.slice(7));
    else if (value.startsWith('aim=')) aim = value === 'aim=1';
    return true;
  };
  function menuButton(active, previous) {
    const map = { b12: 'up', b13: 'down', b14: 'left', b15: 'right' };
    for (const [id, key] of Object.entries({
      forward: 'up',
      backward: 'down',
      left: 'left',
      right: 'right',
      action: 'confirm',
      back: 'back',
    }))
      map[bindings[id].gamepad] = key;
    const code = Object.keys(active).find((k) => map[k] && !previous[k]);
    return map[code];
  }

  function message(t) {
    if (root) root.querySelector('.status').textContent = t;
  }
  let lastPadMask=-1;
  function publishPad(){
    if(typeof FS==='undefined')return;
    let mask=0;
    if(!paused && !opened && !window.pcSettings732?.opened && !window.pcSlots733?.opened){
      actions.forEach(([id],i)=>{ if(i<9 && padHeld.has(id))mask|=1<<i });
    }
    if(mask===lastPadMask)return;
    try{
      FS.writeFile('/loaded_game/pad39.txt',String(mask));
      lastPadMask=mask;
    }catch{} // The virtual filesystem is created after the preview starts.
  }
  function sync() {
    publishPad();
    if (typeof GLFW === 'undefined') return;
    const wanted = new Set();
    if (
      !paused &&
      !opened &&
      !window.pcSettings732?.opened &&
      !window.pcSlots733?.opened
    )
      for (const id of [...keys.values(), ...padHeld]) {
        const a = actions.find((a) => a[0] === id);
        if (a && a[3] != null) wanted.add(a[3]);
      }
    for (const k of virtual)
      if (!wanted.has(k)) {
        GLFW.onKeyChanged(k, 0);
        virtual.delete(k);
      }
    for (const k of wanted)
      if (!virtual.has(k)) {
        GLFW.onKeyChanged(k, 1);
        virtual.add(k);
      }
  }
  function release() {
    keys.clear();
    padHeld.clear();
    sync();
  }
  function persist() {
    updateLegend();
    try {
      localStorage.setItem(storage, JSON.stringify(bindings));
    } catch {
      message('Não foi possível gravar os controles neste navegador.');
    }
  }
  function assign(id, device, code) {
    if (!defaults[id] || !['keyboard', 'gamepad'].includes(device))
      throw Error('Invalid binding');
    const other = actions.find(
      (a) => a[0] !== id && bindings[a[0]][device] === code,
    );
    if (other) bindings[other[0]][device] = bindings[id][device];
    bindings[id][device] = code;
    api.bindings = bindings;
    pending = null;
    blockedInputs = new Set(Object.keys(previousRaw));
    axisReleaseRequired = true;
    render();
    message(
      (device === 'gamepad' ? padName(code) + ' — ' : '') +
        (other
          ? 'Comando trocado com ' + other[1] + '.'
          : 'Controle atualizado.'),
    );
    persist();
    return true;
  }
  function begin(id, device) {
    pending = { id, device };
    blockedInputs.clear();
    release();
    render();
    message(
      device === 'keyboard'
        ? 'Pressione a nova tecla. Esc cancela.'
        : 'Pressione o novo comando do joystick. Esc cancela.',
    );
  }
  function render() {
    if (!root) return;
    const body = root.querySelector('tbody');
    body.replaceChildren();
    actions.forEach((a, i) => {
      const tr = document.createElement('tr'),
        th = document.createElement('th');
      th.scope = 'row';
      const label = document.createElement('button');
      label.type = 'button';
      label.textContent = a[1];
      label.title = 'Atribuir botão do joystick';
      label.onclick = () => {
        focus = i;
        column = 'gamepad';
        begin(a[0], column);
      };
      th.append(label);
      tr.append(th);
      for (const device of ['keyboard', 'gamepad']) {
        const td = document.createElement('td'),
          b = document.createElement('button');
        b.type = 'button';
        b.dataset.id = a[0];
        b.dataset.device = device;
        b.textContent =
          pending?.id === a[0] && pending.device === device
            ? 'Aguardando…'
            : device === 'keyboard'
              ? keyboardLabel(a[0], bindings[a[0]][device])
              : joystickLabel(a[0]);
        if (focus === i && column === device) b.className = 'selected';
        b.onclick = () => {
          focus = i;
          column = device;
          begin(a[0], device);
        };
        td.append(b);
        tr.append(td);
      }
      body.append(tr);
    });
    root
      .querySelector('.reset')
      .classList.toggle('selected', focus === actions.length);
  }
  function create() {
    if (root) return;
    const style = document.createElement('style');
    style.textContent = `@font-face{font-family:UltimaPixel;src:url('game-pixel731.ttf') format('truetype');font-display:block}#controls729{position:fixed;inset:0;display:none;z-index:1000;background:#000;color:#e7e4d6;font:clamp(13px,1.45vw,21px) UltimaPixel,monospace;padding:5vh 9vw;box-sizing:border-box;overflow:auto}#controls729 h1{color:#e7e4d6;font-size:clamp(22px,2vw,32px);font-weight:400;letter-spacing:.06em;border-bottom:1px solid #3d3e39;padding-bottom:2vh;margin:0 0 3vh}#controls729 table{width:100%;table-layout:fixed;border-collapse:collapse}#controls729 th,#controls729 td{text-align:left;font-weight:400;padding:.7vh 1vw;border-bottom:1px solid #252722}#controls729 th:first-child{width:39%;color:#aaa}#controls729 thead th{padding-bottom:2vh;letter-spacing:.06em}#controls729 button{background:none;border:0;color:#a9ab9f;font:inherit;cursor:pointer;padding:7px 10px;width:100%;text-align:left}#controls729 button:hover,#controls729 button:focus-visible,#controls729 button.selected{color:#fffdf0;outline:1px solid #626356}#controls729 .bottom{display:flex;justify-content:space-between;margin-top:3vh}#controls729 .bottom button{width:auto}#controls729 .status{font-size:.85em;color:#a3a69b;min-height:1.3em}#controls729 .pad{font-size:.7em;color:#92978e}#controls729 .hint{position:fixed;right:9vw;bottom:2vh;text-align:right;font-size:.7em;color:#b1b2a6}@media(max-height:600px){#controls729{padding:2vh 7vw}#controls729 h1{margin-bottom:1vh}#controls729 th,#controls729 td{padding:.1vh .6vw}#controls729 .bottom{margin-top:1vh}}`;
    document.head.append(style);
    api.styleText = style.textContent;
    style.textContent +=
      '#controls729 .status{position:sticky;bottom:0;padding:12px;background:#141611;color:#fffdf0}#controls729 .hint{position:static}#controls729 th button{padding-left:0}#controls729 button{overflow-wrap:anywhere}';
    root = document.createElement('section');
    root.id = 'controls729';
    root.setAttribute('role', 'dialog');
    root.setAttribute('aria-modal', 'true');
    root.setAttribute('aria-label', 'Personalizar controles');
    root.innerHTML =
      '<h1>CONTROLES</h1><table><thead><tr><th>Ação</th><th>TECLADO</th><th>JOYSTICK <span class="pad">Não conectado</span></th></tr></thead><tbody></tbody></table><div class="bottom"><button class="return">Voltar</button><button class="reset">Restaurar padrão</button></div><p class="status" role="status" aria-live="polite">Selecione um comando para alterar.</p><div class="hint">B Selecionar　 A Voltar</div>';
    document.body.append(root);
    root.querySelector('.return').onclick = () => nav('back');
    root.querySelector('.reset').onclick = () => {
      bindings = structuredClone(defaults);
      api.bindings = bindings;
      pending = null;
      persist();
      render();
      message('Controles padrão restaurados.');
    };
  }
  function open() {
    if (opened) return;
    create();
    opened = true;
    pending = null;
    focus = 0;
    column = 'gamepad';
    release();
    root.style.display = 'block';
    render();
    root.scrollTop = 0;
    message(
      'Clique na ação e pressione o botão do joystick. Para mudar uma tecla, clique na coluna Teclado.',
    );
    if (!paused)
      queueMicrotask(() => {
        if (opened && !paused) Module.pauseMainLoop();
      });
  }
  function close() {
    if (!opened) return;
    opened = false;
    pending = null;
    root.style.display = 'none';
    release();
    axisReleaseRequired = true;
    blockedInputs = new Set(Object.keys(previousRaw));
    if (paused) {
      window.pcSettings732Event(
        'SETTINGS732|' + volume + '|' + Number(aim) + '|3',
      );
      return;
    }
    FS.writeFile('/loaded_game/settings732.cmd', 'close-controls');
    Module.resumeMainLoop();
    canvas.focus();
  }
  function nav(k) {
    if (k === 'back') {
      if (pending) {
        pending = null;
        render();
        message('Alteração cancelada.');
      } else close();
      return;
    }
    if (pending) return;
    if (k === 'up') focus = (focus + actions.length) % (actions.length + 1);
    if (k === 'down') focus = (focus + 1) % (actions.length + 1);
    if (k === 'left') column = 'keyboard';
    if (k === 'right') column = 'gamepad';
    if (k === 'confirm') {
      if (focus === actions.length) root.querySelector('.reset').click();
      else begin(actions[focus][0], column);
      return;
    }
    render();
    root.querySelector('.selected')?.scrollIntoView?.({ block: 'nearest' });
  }
  const aliases = {
    ArrowUp: 'forward',
    ArrowDown: 'backward',
    ArrowLeft: 'left',
    ArrowRight: 'right',
    Enter: 'action',
    Escape: 'back',
    ShiftLeft: 'run',
    ShiftRight: 'run',
    KeyR: 'aim',
  };
  function lookup(code) {
    const a = actions.find((a) => bindings[a[0]].keyboard === code);
    if (a) return a[0];
    const alias = aliases[code];
    return alias && bindings[alias].keyboard === defaults[alias].keyboard
      ? alias
      : null;
  }
  window.addEventListener(
    'keydown',
    (e) => {
      if (window.pcSettings732?.opened || window.pcSlots733?.opened) return;
      if (e.ctrlKey || e.metaKey || e.code === 'F12') return;
      if (opened) {
        e.preventDefault();
        e.stopImmediatePropagation();
        if (e.repeat) return;
        if (pending?.device === 'keyboard') {
          if (e.code === 'Escape') {
            pending = null;
            render();
            message('Alteração cancelada.');
          } else assign(pending.id, 'keyboard', e.code);
          return;
        }
        nav(
          {
            forward: 'up',
            backward: 'down',
            left: 'left',
            right: 'right',
            action: 'confirm',
            back: 'back',
          }[lookup(e.code)] ||
            {
              ArrowUp: 'up',
              ArrowDown: 'down',
              ArrowLeft: 'left',
              ArrowRight: 'right',
              Enter: 'confirm',
              Escape: 'back',
            }[e.code],
        );
        return;
      }
      if (typeof play === 'undefined' || play.disabled) return;
      // M shares the default kick key. Keep aiming, inventory tabs and remaps intact.
      const shortcut = e.code === 'KeyM' && lookup(e.code) === 'kick' &&
        bindings.pause.keyboard === defaults.pause.keyboard &&
        (paused || (playing && engineMode === 'game' &&
          !padHeld.has('aim') && !Array.from(keys.values()).includes('aim')));
      const command = shortcut ? 'pause' : lookup(e.code);
      if (paused || command === 'pause') {
        e.preventDefault();
        e.stopImmediatePropagation();
        if (e.repeat) return;
        if (!paused) showPause();
        else
          pauseNav(
            {
              forward: 'up',
              backward: 'down',
              action: 'confirm',
              back: 'back',
              pause: 'back',
            }[command] ||
              {
                ArrowUp: 'up',
                ArrowDown: 'down',
                Enter: 'confirm',
                Escape: 'back',
              }[e.code],
          );
        return;
      }
      const id = lookup(e.code);
      if (!id && (/^Digit|^Numpad/.test(e.code) || e.code === 'Backspace'))
        return;
      e.preventDefault();
      e.stopImmediatePropagation();
      if (id) {
        if (typeof streetStart === 'function') streetStart();
        keys.set(e.code, id);
        sync();
      }
    },
    true,
  );
  window.addEventListener(
    'keyup',
    (e) => {
      if (window.pcSettings732?.opened || window.pcSlots733?.opened) return;
      if (opened || paused) {
        e.preventDefault();
        e.stopImmediatePropagation();
        return;
      }
      const id = lookup(e.code);
      if (id) {
        e.preventDefault();
        e.stopImmediatePropagation();
        keys.delete(e.code);
        sync();
      }
    },
    true,
  );
  window.addEventListener('blur', release);
  window.pcControls729Event = (text) => {
    if (text === 'CONTROLS729|open') open();
    else if (text === 'CONTROLS729|close' && opened) {
      opened = false;
      root.style.display = 'none';
      pending = null;
      release();
    }
  };
  let engineMode = 'menu',
    axisReleaseRequired = false,
    lastAxisFile = '',
    menuDirection = null,
    menuStart = 0;
  window.pcInput731Event = (text) => {
    if (text.startsWith('PAUSE876|')) return pauseSignal(text);
    if (!text.startsWith('INPUT731|')) return;
    const mode = text.slice(9);
    if (mode !== engineMode) {
      engineMode = mode;
      axisReleaseRequired = true;
      menuDirection = null;
    }
  };
  const movementIds = new Set(['forward', 'backward', 'left', 'right']);
  function actionValue(pad, id) {
    const code = bindings[id].gamepad,
      m = /^axis(\d+)([+-])$/.exec(code);
    return m
      ? Math.max(
          0,
          Math.min(1, (pad.axes[+m[1]] || 0) * (m[2] === '-' ? -1 : 1)),
        )
      : 0;
  }
  // Normalize the GameSir HID layout before applying existing user bindings.
  function normalizePad(p) {
    if (!p || p.mapping === 'standard' ||
        !/Tegenaria|3537.*1093/i.test(p.id) || p.axes.length < 8) return p;
    const a = p.axes, b = p.buttons;
    const buttons = [0,1,3,4,6,7,8,9,10,11,13,14].map(i=>b[i] || 0);
    buttons[6] = (a[5]+1)/2;
    buttons[7] = (a[4]+1)/2;
    buttons.push(+(a[7]<-.5),+(a[7]>.5),+(a[6]<-.5),+(a[6]>.5),b[12]||0);
    return {id:p.id,buttons,axes:a.slice(0,4)};
  }
  let linuxPad=null, stream=null, lastSeen=0, padStatus=null, reconnectAt=0;
  const preview=location.origin==='http://127.0.0.1:54931';
  function reconnect(){
    stopStream();
    reconnectAt=0;
    release();
    const c=document.querySelector('canvas');
    if(c){c.tabIndex=0;c.focus({preventScroll:true})}
  }
  function stopStream(){
    if(stream)stream.close();
    stream=null;linuxPad=null;
  }
  function readPad(){
    let pads=[];
    try { if(rawPads)pads=Array.from(rawPads()||[]).filter(p=>p && p.connected!==false) }
    catch {} // Embedded browsers can deny the Gamepad API.
    const native=pads.find(p=>p.mapping==='standard' && /GameSir|3537/i.test(p.id));
    const local=preview && typeof EventSource!=='undefined';
    if(local && (document.hidden || !document.hasFocus())){stopStream();return null}
    if(local && stream && performance.now()-lastSeen>3000)stopStream();
    if(local && !stream && performance.now()>=reconnectAt){
      lastSeen=performance.now();
      try {
      stream=new EventSource('/servico/gamesir');
      stream.onmessage=e=>{
        const data=JSON.parse(e.data);
        linuxPad=data && {id:'GameSir Tegenaria Lite',buttons:data[0],axes:data[1]};
        lastSeen=performance.now();
      };
      stream.onerror=()=>{stopStream();reconnectAt=performance.now()+900};
      }catch{stopStream();reconnectAt=performance.now()+2000}
    }

    const direct=performance.now()-lastSeen<1200 && linuxPad;
    const engaged=v=>v && (v.buttons.some(k=>k?.pressed || k===1) || Math.abs(v.axes[0])>.22 || Math.abs(v.axes[1])>.22);
    const p=(engaged(normalizePad(direct))&&direct) || (engaged(native)&&native) ||
      pads.find(v=>v.buttons.some(k=>k?.pressed || k===1) || Math.abs(v.axes[0])>.4 || Math.abs(v.axes[1])>.4) || native || direct || pads[0];
    return normalizePad(p);
  }
  window.addEventListener('pagehide',stopStream);
  window.addEventListener('blur',stopStream);

  function poll() {
    requestAnimationFrame(poll);
    const pad = readPad(), active = {};
    if(!padStatus){
      padStatus=document.getElementById('joystick38');
      if(padStatus){
        padStatus.onclick=reconnect;
        padStatus.title='Clique para reconectar o controle e focar o jogo';
        padStatus.style.cursor='pointer';
      }
    }
    if(padStatus){
      const label=pad ? (/GameSir|3537/i.test(pad.id)?'GameSir':'Controle')+(linuxPad ? ' · USB' : ' · navegador') : !document.hasFocus() ? 'Clique para jogar' : 'Reconectar controle';
      if((!pad || !padHeld.size) && padStatus.textContent!==label)padStatus.textContent=label;
    }

    if (pad) {
      pad.buttons.forEach((b, i) => {
        if (b.pressed || (typeof b === 'number' ? b : b.value) >= 0.5)
          active['b' + i] = true;
      });
      pad.axes.forEach((v, i) => {
        if (Math.abs(v) > 0.65) active['axis' + i + (v < 0 ? '-' : '+')] = true;
      });
    }
    let ax = pad ? actionValue(pad, 'right') - actionValue(pad, 'left') : 0,
      ay = pad ? actionValue(pad, 'backward') - actionValue(pad, 'forward') : 0;
    const magnitude = Math.hypot(ax, ay);
    if (magnitude < 0.22) axisReleaseRequired = false;
    // Use the same character-relative keys for stick and D-pad. Disable
    // the legacy camera-relative vector so a cut cannot redirect a held input.
    const axisText = '0,0,0';
    if (axisText !== lastAxisFile && typeof FS !== 'undefined')
      try {
        FS.writeFile('/loaded_game/pc-axis731.txt', axisText);
        lastAxisFile = axisText;
      } catch {}
    // Menus use one dominant direction with hysteresis, rather than diagonal key chords.
    const rawActive = { ...active };
    // Compare physical edges before menu navigation filters the sticks.
    // Some controllers keep an unused trigger axis at -1 even at rest.
    const pressed = Object.keys(rawActive).find((k) => !previousRaw[k]);
    previousRaw = rawActive;
    for (const code of blockedInputs) {
      if (!active[code]) blockedInputs.delete(code);
      else delete active[code];
    }
    if (
      !pending &&
      engineMode === 'game' &&
      !opened &&
      !paused &&
      !window.pcSettings732?.opened &&
      !window.pcSlots733?.opened
    ) {
      // Independent thresholds allow turning while walking, without stick drift.
      for (const id of movementIds) {
        const code = bindings[id].gamepad;
        if (!code.startsWith('axis')) continue;
        delete active[code];
        if (
          pad &&
          !axisReleaseRequired &&
          !blockedInputs.has(code) &&
          actionValue(pad, id) >= (previousPad[code] ? 0.32 : 0.5)
        )
          active[code] = true;
      }
    } else if (!pending) {
      let direction = null;
      const threshold = menuDirection ? 0.35 : 0.6;
      if (Math.max(Math.abs(ax), Math.abs(ay)) > threshold) {
        direction =
          Math.abs(ax) > Math.abs(ay)
            ? ax < 0
              ? 'left'
              : 'right'
            : ay < 0
              ? 'forward'
              : 'backward';
      }
      if (direction !== menuDirection) {
        menuDirection = direction;
        menuStart = performance.now();
      }
      for (const id of movementIds) {
        const code = bindings[id].gamepad;
        if (code.startsWith('axis')) delete active[code];
      }
      if (direction && !axisReleaseRequired) {
        const t = performance.now() - menuStart;
        if (t < 400 || (t - 400) % 150 < 75)
          active[bindings[direction].gamepad] = true;
      }
    }
    if (root)
      root.querySelector('.pad').textContent = pad
        ? pad.id.slice(0, 25)
        : 'Não conectado';
    if (window.pcSlots733?.opened) {
      window.pcSlots733.pad(active, previousPad);
      padHeld.clear();
      sync();
    } else if (window.pcSettings732?.opened) {
      window.pcSettings732.pad(active, previousPad);
      padHeld.clear();
      sync();
    } else if (opened) {
      if (pending?.device === 'gamepad') {
        if (pressed) assign(pending.id, 'gamepad', pressed);
      } else if (!pending) {
        const k = menuButton(active, previousPad);
        if (k) nav(k);
      }
    } else if (
      active[bindings.pause.gamepad] &&
      !previousPad[bindings.pause.gamepad]
    ) {
      if (paused) pauseNav('back');
      else showPause();
    } else if (paused) pauseNav(menuButton(active, previousPad));
    else {
      padHeld = new Set(
        actions.filter(([id]) => active[bindings[id].gamepad]).map((a) => a[0]),
      );
      for (const id of movementIds)
        if (active[cross[id]] && hasCrossAlias(id)) padHeld.add(id);
      sync();
    }
    if(padStatus && pad && padHeld.size){
      padStatus.textContent='Controle · '+actions.filter(([id])=>padHeld.has(id)).map(a=>a[1].split(' /')[0]).join(' + ');
    }
    previousPad = active;
  }
  requestAnimationFrame(poll);
})();
