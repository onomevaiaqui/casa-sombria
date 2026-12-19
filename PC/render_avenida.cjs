// Bake the neighborhood behind the parking lot in the original indexed
// street palette. Inputs are the clean PC 875 assets, output is the preview.
const fs = require('node:fs'),
  path = require('node:path');
const [source, target] = process.argv.slice(2);
if (!source || !target || path.resolve(source) === path.resolve(target))
  throw Error('Use: node render_avenida.cjs original preview');
const views = [
  [
    'q872_market_143_',
    [0.878006, 1.003436, 99.84185],
    [-0.586405, 0.513104, 2.23864, 20.27254],
    [-0.710753, 0.621909, -0.328723, 38.26073],
    102,
    0.13,
    438,
  ],
  [
    'q388_bar_133_',
    [1.19257, 0.596285, 71.55419],
    [-0.274726, 0.549452, 2.289385, 27.01471],
    [-0.431934, 0.863868, -0.25916, 61.76659],
    125,
    0.19,
    308,
  ],
];
for (const [prefix, u, v, w, base, slope, right] of views) {
  const layer = new Uint8Array(480 * 135);
  function project([x, y, z]) {
    const d = w[0] * x + w[1] * y + w[2] * z + w[3];
    return [
      240 * (1 + (u[0] * x + u[1] * y + u[2]) / d),
      135 * (1 - (v[0] * x + v[1] * y + v[2] * z + v[3]) / d),
    ];
  }
  function face(color, ...points) {
    const p = points.map(project);
    for (
      let y = Math.max(0, Math.ceil(Math.min(...p.map((a) => a[1]))));
      y <= Math.min(base, Math.max(...p.map((a) => a[1])));
      y++
    ) {
      const cuts = [];
      p.forEach(([a, b], i) => {
        const [c, d] = p[(i + 1) % p.length];
        if (b > y != d > y) cuts.push(a + ((c - a) * (y - b)) / (d - b));
      });
      for (
        let x = Math.max(0, Math.ceil(Math.min(...cuts)));
        x < Math.min(right, Math.max(...cuts));
        x++
      )
        layer[y * 480 + x] = color;
    }
  }
  let seed = 137;
  const rand = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
  function tree(x, y, h, ink) {
    face(
      ink,
      [x, y - 0.17, -2],
      [x, y + 0.17, -2],
      [x, y + 0.1, h * 0.6],
      [x, y - 0.1, h * 0.6],
    );
    for (let j = 0; j < 6; j++) {
      const z = h * (0.13 + j * 0.132),
        r = h * (0.19 - j * 0.022);
      face(
        ink,
        [x, y - r, z],
        [x, y + r, z + 0.3 * rand()],
        [x, y, h * (0.51 + j * 0.1)],
      );
    }
  }
  for (let i = 0; i < 140; i++) tree(-63, -100 + i * 0.56, 5 + rand() * 7, 98);
  for (let i = 0; i < 9; i++) {
    const x = -48 - rand() * 4,
      y = -94 + i * 6.9,
      h = 3 + rand() * 3.5;
    const wall = (color, a, b, z, t) =>
      face(color, [x, y + a, z], [x, y + b, z], [x, y + b, t], [x, y + a, t]);
    face(115, [x, y, 0], [x - 6, y, 0], [x - 6, y, h], [x, y, h]);
    wall(i % 2 ? 101 : 98, 0, 6, 0, h);
    face(
      118,
      [x + 0.25, y - 0.3, h],
      [x + 0.25, y + 6.3, h],
      [x - 3, y + 6.3, h + 1.5],
      [x - 3, y - 0.3, h + 1.5],
    );
    face(122, [x, y, h], [x - 6, y, h], [x - 3, y, h + 1.5]);
    wall(122, 0, 6, h - 0.22, h);
    wall(115, 4, 4.6, h, h + 1.9);
    for (let a = 1; a < 6; a += 2) {
      wall(122, a, a + 1.15, h - 2, h - 0.78);
      if (rand() < 0.32) wall(47, a + 0.1, a + 0.54, h - 1.85, h - 0.9);
    }
  }
  for (let i = 0; i < 76; i++)
    tree(
      -42 - rand() * 2,
      -90 + i * 0.7,
      1.5 + rand() ** 3 * 5,
      rand() < 0.5 ? 115 : 122,
    );
  for (let i = 0; i < 115; i++)
    tree(
      -48 + i * 0.46,
      -42 - rand() * 3,
      4 + rand() * 5,
      rand() < 0.5 ? 115 : 98,
    );
  for (let i = 0; i < 105; i++)
    tree(
      -46 + i * 0.37,
      -46 - rand() * 2,
      2 + rand() * 3,
      rand() < 0.5 ? 115 : 122,
    );
  for (let i = 0; i < 95; i++)
    tree(-39 - rand(), -88 + i * 0.46, 1.3 + rand() * 1.5, 122);
  for (const state of ['0', '1', '0g823', '1g823'])
    for (let tile = 0; tile < 2; tile++) {
      const file = prefix + state + '_' + tile,
        data = fs.readFileSync(path.join(source, file));
      if (data.length !== 480 * 90) throw Error(file);
      for (let n = 0; n < data.length; n++) {
        const x = n % 480,
          y = tile * 90 + Math.floor(n / 480),
          color = layer[y * 480 + x];
        if (prefix.includes('143') && x >= 181 && x <= 191) continue;
        const limit = prefix.includes('143')
          ? Math.max(base - slope * x, 68 - (x - 300) * 0.01)
          : Math.max(base - slope * x, 88 - (x - 180) * 0.02);
        if (color && y < limit && [49, 69, 91, 98].includes(data[n]))
          data[n] =
            rand() < 0.14
              ? { 122: 118, 115: 98, 98: 69, 101: 98, 118: 115 }[color] || color
              : color;
      }
      fs.writeFileSync(path.join(target, file), data);
    }
}
