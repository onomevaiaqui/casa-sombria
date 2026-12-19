// Run with Node.js and jsdom 26. No server or hardware required.
const { JSDOM } = require("jsdom"),
  assert = require("node:assert/strict"),
  fs = require("fs"),
  path = require("path");
const dir = process.argv[2] || path.join(__dirname, "src");
const dom = new JSDOM(
  '<body><canvas id="canvas"></canvas><button id="play"></button></body>',
  { url: "https://example.invalid", runScripts: "outside-only" },
);
const w = dom.window,
  d = w.document;
let loop = 0,
  raf,
  pad = { id: "Pad", buttons: [], axes: [0, 0, 0, 0] },
  cmd = {},
  events = [];
w.navigator.getGamepads = () => [pad];
Object.assign(w, {
  structuredClone,
  requestAnimationFrame: (f) => (raf = f),
  Module: {
    pauseMainLoop() {
      assert.equal(loop, 0);
      loop++;
    },
    resumeMainLoop() {
      assert.equal(loop, 1);
      loop--;
    },
  },
  FS: {
    writeFile(n, v) {
      cmd[n] = v;
    },
  },
  GLFW: {
    onKeyChanged(k, v) {
      events.push([k, v]);
    },
  },
});
for (const f of ["controls729.js", "settings732.js"])
  w.eval(fs.readFileSync(path.join(dir, f), "utf8"));
const key = (code) => {
  for (const type of ["keydown", "keyup"])
    w.dispatchEvent(
      new w.KeyboardEvent(type, { code, bubbles: true, cancelable: true }),
    );
};
const click = (q) => {
  let t = d.querySelector(q);
  assert(t, q);
  t.click();
};
const tick = (b = -1) => {
  pad.buttons = Array.from({ length: 17 }, (_, i) => ({
    pressed: i === b,
    value: Number(i === b),
  }));
  raf();
};
const press = (b) => {
  tick(b);
  tick();
};
const api = w.pcControls729;
const play = () => w.pcInput731Event("PAUSE876|play|100|1");
tick();
key("KeyP");
assert.equal(loop, 0);
play();
w.pcInput731Event("INPUT731|game");
key("KeyM");
assert.equal(loop, 1);
key("KeyM");
assert.equal(loop, 0);
w.dispatchEvent(new w.KeyboardEvent("keydown", {code:"KeyH"}));
key("KeyM");
assert.equal(loop, 0);
assert(events.some(([k,v])=>k===77 && v===1));
w.dispatchEvent(new w.KeyboardEvent("keyup", {code:"KeyH"}));
w.pcInput731Event("INPUT731|menu");
key("KeyM");
assert.equal(loop, 0);
events.length=0;
const layout = () =>
  Array.from(api.actions, ([id]) => api.bindings[id].gamepad);
const original = [
  "axis1-",
  "axis1+",
  "axis0-",
  "axis0+",
  "b0",
  "b1",
  "b2",
  "b5",
  "b3",
  "b9",
];
assert.deepEqual(layout(), original);
w.pcInput731Event("INPUT731|game");
tick();
for (const [axis, sign, button, keyCode] of [
  [1, -1, 12, 87],
  [1, 1, 13, 83],
  [0, -1, 14, 65],
  [0, 1, 15, 68],
]) {
  events.length = 0;
  pad.axes[axis] = sign;
  tick();
  for (let n = 0; n < 60; n++) tick();
  assert.deepEqual(events, [[keyCode, 1]]);
  assert.equal(cmd["/loaded_game/pc-axis731.txt"], "0,0,0");
  pad.axes[axis] = 0;
  tick();
  press(button);
  assert.deepEqual(events, [
    [keyCode, 1],
    [keyCode, 0],
    [keyCode, 1],
    [keyCode, 0],
  ]);
}
press(9);
assert.equal(loop, 1);
pad.axes[1] = 1;
tick();
pad.axes[1] = 0;
tick();
press(12);
press(13);
press(0);
assert(w.pcSettings732.opened);
click("[data-setting=volume-minus]");
click("[data-setting=aim]");
click("[data-setting=controls]");
assert(api.opened);
assert.equal(loop, 1);
tick();
// A resting trigger must not block shoulder capture or navigation.
pad.axes.push(-1);
tick();
for (const [button, label] of [
  [5, "RB / R1"],
  [6, "LT / L2"],
  [7, "RT / R2"],
  [4, "LB / L1"],
]) {
  click("[data-id=action][data-device=gamepad]");
  press(button);
  assert.equal(api.bindings.action.gamepad, "b" + button);
  assert.equal(
    d.querySelector("[data-id=action][data-device=gamepad]").textContent,
    label,
  );
}
assert.equal(api.bindings.aim.gamepad, "b0");
click("[data-id=aim][data-device=gamepad]");
press(5);
click("#controls729 tbody tr:nth-child(5) th button");
tick();
press(4);
assert.equal(api.bindings.action.gamepad, "b4");
click("[data-id=run][data-device=gamepad]");
tick();
press(1);
assert.equal(api.bindings.run.gamepad, "b1");
assert.equal(api.bindings.back.gamepad, "b2");
click("[data-id=aim][data-device=gamepad]");
key("Escape");
assert(!api.pending);
click("[data-id=pause][data-device=keyboard]");
key("KeyO");
click("[data-id=pause][data-device=gamepad]");
tick();
press(8);
assert.equal(
  JSON.parse(w.localStorage.getItem("ultima-entrega-pc-controls729")).pause
    .gamepad,
  "b8",
);
click("#controls729 .return");
assert(w.pcSettings732.opened);
assert.equal(loop, 1);
tick();
click("#settings732 .return");
assert.equal(loop, 1);
press(8);
assert.equal(loop, 0);
assert.equal(cmd["/loaded_game/pause876.cmd"], "resume|90|0");
tick(4);
tick();
assert.deepEqual(events.slice(-2), [
  [74, 1],
  [74, 0],
]);
press(5);
assert.deepEqual(events.slice(-2), [
  [72, 1],
  [72, 0],
]);
key("KeyP");
assert.equal(loop, 0);
key("KeyO");
assert.equal(loop, 1);
key("ArrowUp");
key("Enter");
assert.match(d.querySelector("#pause876 p").textContent, /perdido/);
key("Escape");
assert.equal(loop, 1);
key("Enter");
key("ArrowDown");
key("Enter");
assert.equal(loop, 0);
assert.equal(cmd["/loaded_game/pause876.cmd"], "title|90|0");
press(8);
assert.equal(loop, 0);
w.pcSettings732Event("SETTINGS732|90|0|3");
click("[data-setting=controls]");
assert.equal(cmd["/loaded_game/settings732.cmd"], "controls");
w.pcControls729Event("CONTROLS729|open");
w.pcSettings732Event("SETTINGS732|close");
Promise.resolve().then(() => {
  assert.equal(loop, 1);
  click("#controls729 .reset");
  assert.deepEqual(layout(), original);
  click("#controls729 .return");
  assert.equal(loop, 0);
  assert.equal(cmd["/loaded_game/settings732.cmd"], "close-controls");
  w.close();
  console.log(
    "OK: pause, settings, gamepad, keyboard, conflict, storage, exit, title",
  );
});
