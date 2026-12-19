(() => {
  let root,
    opened = false,
    state = { volume: 100, aim: true, choice: 1 };
  const api = (window.pcSettings732 = {
    get opened() {
      return opened;
    },
    get state() {
      return { ...state };
    },
    pad,
  });
  function command(value) {
    if (window.pcControls729.pauseSetting(value)) return;
    FS.writeFile('/loaded_game/settings732.cmd', value);
  }
  function select(choice) {
    state.choice = choice;
    command('choice=' + choice);
    render();
  }
  function change(delta) {
    if (state.choice === 1) {
      state.volume = Math.max(0, Math.min(100, state.volume + delta * 10));
      command('volume=' + state.volume);
    } else if (state.choice === 2) {
      state.aim = !state.aim;
      command('aim=' + (state.aim ? 1 : 0));
    }
    render();
  }
  function activate() {
    if (state.choice === 2) change(1);
    else if (state.choice === 3) command('controls');
  }
  function nav(key) {
    if (key === 'back') {
      command('back');
      return;
    }
    if (key === 'up') select(((state.choice + 1) % 3) + 1);
    if (key === 'down') select((state.choice % 3) + 1);
    if (key === 'left') change(-1);
    if (key === 'right') change(1);
    if (key === 'confirm') activate();
  }
  function create() {
    if (root) return;
    window.pcControls729.ensureStyle();
    const style = document.createElement('style');
    style.textContent =
      window.pcControls729.styleText.replaceAll(
        '#controls729',
        '#settings732',
      ) +
      '#settings732 .volume{display:grid;grid-template-columns:42px 1fr 42px;align-items:center}#settings732 .volume button{text-align:center}#settings732 .hint{margin-top:5vh}';
    document.head.append(style);
    root = document.createElement('section');
    root.id = 'settings732';
    root.setAttribute('role', 'dialog');
    root.setAttribute('aria-modal', 'true');
    root.setAttribute('aria-label', 'Configurações');
    root.innerHTML =
      '<h1>CONFIGURAÇÕES</h1><table><thead><tr><th>Opção</th><th>Valor</th></tr></thead><tbody></tbody></table><div class="bottom"><button class="return">Voltar</button></div>';
    document.body.append(root);
    root.querySelector('.return').onclick = () => nav('back');
  }
  function render() {
    if (!root) return;
    const body = root.querySelector('tbody');
    body.replaceChildren();
    ['Volume', 'Mira automática', 'Controles'].forEach((label, i) => {
      const tr = document.createElement('tr'),
        th = document.createElement('th'),
        td = document.createElement('td');
      th.scope = 'row';
      th.textContent = label;
      if (i === 2) {
        th.style.cursor = 'pointer';
        th.onclick = () => {
          state.choice = 3;
          activate();
        };
      }
      tr.append(th, td);
      if (i === 0) {
        const wrap = document.createElement('div');
        wrap.className = 'volume';
        for (const [text, delta] of [
          ['-', -1],
          [state.volume + '%', 0],
          ['+', 1],
        ]) {
          const b = document.createElement('button');
          b.type = 'button';
          b.textContent = text;
          b.dataset.setting =
            delta < 0 ? 'volume-minus' : delta > 0 ? 'volume-plus' : 'volume';
          b.classList.toggle('selected', state.choice === 1 && delta === 0);
          b.onclick = () => {
            state.choice = 1;
            if (delta) change(delta);
            else select(1);
          };
          wrap.append(b);
        }
        td.append(wrap);
      } else {
        const b = document.createElement('button');
        b.type = 'button';
        b.dataset.setting = i === 1 ? 'aim' : 'controls';
        b.textContent =
          i === 1 ? (state.aim ? 'Ligada' : 'Desligada') : 'Personalizar';
        b.classList.toggle('selected', state.choice === i + 1);
        b.onclick = () => {
          state.choice = i + 1;
          activate();
        };
        td.append(b);
      }
      body.append(tr);
    });
  }
  window.pcSettings732Event = (text) => {
    if (!text.startsWith('SETTINGS732|')) return;
    const values = text.slice(12);
    if (values === 'close') {
      opened = false;
      if (root) root.style.display = 'none';
      return;
    }
    const [volume, aim, choice] = values.split('|');
    state = {
      volume: +volume,
      aim: aim === '1',
      choice: Math.max(1, Math.min(3, +choice)),
    };
    create();
    if (!opened) window.pcControls729.release();
    opened = true;
    root.style.display = 'block';
    render();
  };
  function keyboard(code) {
    const b = window.pcControls729.bindings;
    for (const [id, key] of Object.entries({
      forward: 'up',
      backward: 'down',
      left: 'left',
      right: 'right',
      action: 'confirm',
      back: 'back',
    }))
      if (b[id].keyboard === code) return key;
    return {
      ArrowUp: 'up',
      ArrowDown: 'down',
      ArrowLeft: 'left',
      ArrowRight: 'right',
      Enter: 'confirm',
      Escape: 'back',
    }[code];
  }
  window.addEventListener(
    'keydown',
    (e) => {
      if (!opened || e.ctrlKey || e.metaKey) return;
      e.preventDefault();
      e.stopImmediatePropagation();
      if (!e.repeat) nav(keyboard(e.code));
    },
    true,
  );
  window.addEventListener(
    'keyup',
    (e) => {
      if (opened) {
        e.preventDefault();
        e.stopImmediatePropagation();
      }
    },
    true,
  );
  function pad(active, previous) {
    const b = window.pcControls729.bindings;
    const map = { b12: 'up', b13: 'down', b14: 'left', b15: 'right' };
    for (const [id, key] of Object.entries({
      forward: 'up',
      backward: 'down',
      left: 'left',
      right: 'right',
      action: 'confirm',
      back: 'back',
    }))
      map[b[id].gamepad] = key;
    const code = Object.keys(active).find((k) => map[k] && !previous[k]);
    if (code) nav(map[code]);
  }
})();
