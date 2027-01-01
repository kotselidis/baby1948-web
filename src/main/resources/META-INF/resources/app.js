{ // as long as a page holds this line, the server stays
  const hold = () => { new WebSocket(`ws://${location.host}/here`).onclose = () => setTimeout(hold, 1000) }
  hold()
}

const $ = id => document.getElementById(id)
const PITCH = 36, SIDE = 1024, HERO = 512 * SIDE + 511, MIDDLE = SIDE * PITCH / 2
const count = n => Math.round(n).toLocaleString('en-US')
const middle = baby => [(baby % SIDE) * PITCH + 18, Math.floor(baby / SIDE) * PITCH + 18]

// ---- the screen: the picture comes as one byte for each pixel, and gets the color of the phosphor here
const canvas = $('wall'), gl = canvas.getContext('webgl2', { alpha: false, antialias: false })
{
  const shader = (kind, text) => { const s = gl.createShader(kind); gl.shaderSource(s, text); gl.compileShader(s); return s }
  const program = gl.createProgram()
  gl.attachShader(program, shader(gl.VERTEX_SHADER, `#version 300 es
    out vec2 at; void main() { vec2 p = vec2(gl_VertexID & 1, gl_VertexID >> 1) * 2.; at = vec2(p.x, 1. - p.y); gl_Position = vec4(p * 2. - 1., 0, 1); }`))
  gl.attachShader(program, shader(gl.FRAGMENT_SHADER, `#version 300 es
    precision mediump float; in vec2 at; uniform sampler2D picture; out vec4 color;
    void main() { float v = texture(picture, at).r; color = vec4(v * v * v * .75 + v * .04, v * 1.05, v * v * .62 + v * .13, 1); }`))
  gl.linkProgram(program); gl.useProgram(program)
  gl.bindTexture(gl.TEXTURE_2D, gl.createTexture())
  for (const [k, v] of [[gl.TEXTURE_MIN_FILTER, gl.LINEAR], [gl.TEXTURE_MAG_FILTER, gl.LINEAR], [gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D, k, v)
  gl.pixelStorei(gl.UNPACK_ALIGNMENT, 1)
}
let ratio = 1
function fit() { // as sharp as the window, but not more than the GPU has room for
  ratio = Math.min(devicePixelRatio || 1, 2560 / innerWidth, 1600 / innerHeight)
  size = [Math.floor(innerWidth * ratio / 4) * 4, Math.floor(innerHeight * ratio / 4) * 4]
}
let size; fit(); addEventListener('resize', () => { const close = near(); fit(); if (close && !travel) eye.far = nearest() })

// ---- the eye. far is the logarithm of how many dots there are in one point of the window
const [hx, hy] = middle(HERO)
const GLASS = { x: 1641, y: 1163, wide: 180, dots: 50 } // the round glass in the photo, and how many dots wide it is
const nearest = () => Math.log(GLASS.dots / Math.min(innerHeight * .62, Math.max(300, innerWidth - 830))), farthest = () => Math.log(SIDE * PITCH * 1.02 / Math.min(innerHeight - 90, innerWidth))
let programming = false, tale = null // the story, while the machines tell one
const eye = { x: hx, y: hy, far: nearest() }
// one alone at first; the others come out of the dark
const others = () => { const [x, y] = middle(chosen), off = Math.hypot(eye.x - x, eye.y - y) / PITCH; return Math.max(0, Math.min(1, Math.max((eye.far - nearest() - 1.1) / .9, off * 2 - .4))) }
const near = () => others() < .05 // one machine alone, with its program beside it
let film = null // the webcam, when it is on
let chosen = HERO, travel = null, again = 0, lastMove = 0
const still = () => performance.now() - lastMove > 120
const ease = t => t * t * t * (t * (6 * t - 15) + 10)
function go(to, x, y, seconds) { travel = { from: { ...eye }, far: to, x, y, begin: performance.now(), seconds }; name() }
const isOut = () => (travel ? travel.far : eye.far) > (nearest() + farthest()) / 2
const ONE = $('what').textContent
function name() {
  $('out').textContent = isOut() ? 'Back to one' : 'Zoom out'
  $('what').textContent = !isOut() || tale ? ONE : film ? 'A million of them, and all are running. Together they are your mirror. Click on any of them, or scroll, to come closer.'
    : 'A million of them, and all are running. Together they show the memory of the one in the middle. Click on any of them, or scroll, to come closer.'
}
function move() {
  if (!travel) return
  const t = Math.min(1, (performance.now() - travel.begin) / 1000 / travel.seconds), e = ease(t), { from } = travel
  eye.far = from.far + (travel.far - from.far) * e
  // the way across shrinks together with the view, so nothing races past
  const a = Math.exp(from.far), b = Math.exp(travel.far), part = Math.abs(b - a) < 1e-6 * a ? e : (Math.exp(eye.far) - a) / (b - a)
  eye.x = from.x + (travel.x - from.x) * part; eye.y = from.y + (travel.y - from.y) * part
  lastMove = performance.now()
  if (t === 1) travel = null
}
const all = seconds => go(farthest(), MIDDLE, (tale ? 314 * PITCH : MIDDLE) + 26 * Math.exp(farthest()), seconds) // the story needs only the upper 628 rows
$('out').onclick = () => { const [x, y] = middle(chosen); isOut() ? go(nearest(), x, y, 9) : all(14) }
canvas.onwheel = e => {
  e.preventDefault(); travel = null
  const before = Math.exp(eye.far)
  eye.far = Math.max(nearest() - 1.4, Math.min(farthest() + .4, eye.far + e.deltaY * (e.ctrlKey ? .01 : .002)))
  const change = before - Math.exp(eye.far)
  eye.x += (e.clientX - innerWidth / 2) * change; eye.y += (e.clientY - innerHeight / 2) * change
  lastMove = performance.now(); name()
}
let held = null
canvas.onpointerdown = e => { held = { x: e.clientX, y: e.clientY, moved: 0 }; canvas.setPointerCapture(e.pointerId) }
canvas.onpointermove = e => {
  if (!held) return
  const dx = e.clientX - held.x, dy = e.clientY - held.y
  held.moved += Math.hypot(dx, dy); held.x = e.clientX; held.y = e.clientY
  if (held.moved > 4) { travel = null; eye.x -= dx * Math.exp(eye.far); eye.y -= dy * Math.exp(eye.far); lastMove = performance.now() }
}
canvas.onpointerup = e => { // a click flies to that machine
  if (held && held.moved <= 4) {
    const bx = Math.floor((eye.x + (e.clientX - innerWidth / 2) * Math.exp(eye.far)) / PITCH), by = Math.floor((eye.y + (e.clientY - innerHeight / 2) * Math.exp(eye.far)) / PITCH)
    if (bx >= 0 && by >= 0 && bx < SIDE && by < SIDE) {
      const dot = spot(e), baby = by * SIDE + bx
      if (dot) flip(dot)
      else if (others() > .05) { if (baby !== chosen) { chosen = baby; source = null; changed = true } const [x, y] = middle(chosen); go(nearest(), x, y, 1.2 + Math.max(0, eye.far - nearest())) }
    }
  }
  held = null
}
canvas.onpointercancel = () => held = null

// ---- the line to the server: always two pictures on their way, so the GPU does not wait
let socket, asked = 0, waits = 0
const ask = () => {
  while (asked < 2 && socket.readyState === WebSocket.OPEN) {
    asked++; move()
    const o = orders()
    views.push({ x: eye.x, y: eye.y, scale: Math.exp(eye.far), chosen, others: others(), loads: o.loads, first: o.loads && o.step > 0 })
    socket.send(JSON.stringify({ x: eye.x, y: eye.y, scale: Math.exp(eye.far) / ratio, width: size[0], height: size[1], speed: paced() ? 0 : +$('speed').value, still: still(), others: others(), chosen, again, camera: !!film, program: o.program, step: o.step }))
    again = 0
  }
}
let later // asks again, once for all that were turned away
let views = [], waiting = [], shown = [], ran = []
function connect() {
  socket = new WebSocket(`ws://${location.host}/wall`); socket.binaryType = 'arraybuffer'
  socket.onopen = () => { asked = 0; waits = 0; waiting = []; views = []; loads = 0; ask() }
  socket.onmessage = e => {
    if (typeof e.data === 'string') { $('loading').hidden = false; $('loading').textContent = JSON.parse(e.data).doing; clearTimeout(later); later = setTimeout(() => { asked = 0; views = []; loads = 0; ask() }, 300); return }
    $('loading').hidden = true
    waiting.push(e.data)
  }
  socket.onclose = () => { $('loading').hidden = false; $('loading').textContent = 'The demo has ended'; setTimeout(connect, Math.min(5000, 500 * 2 ** waits++)) }
}
// the photo of the rack moves with the machine that has its dots in the round glass; it needs the view that the picture was made for
function photos(view) {
  const [x, y] = middle(view.chosen), k = GLASS.dots / view.scale / GLASS.wide, rack = $('rack').style, seen = 1 - view.others
  rack.visibility = seen > 0 ? 'visible' : 'hidden'
  rack.opacity = seen.toFixed(3)
  rack.transform = `translate(${innerWidth / 2 + (x - view.x) / view.scale - GLASS.x * k}px, ${innerHeight / 2 + (y - view.y) / view.scale - GLASS.y * k}px) scale(${k})`
  $('replica').style.opacity = (.25 * view.others).toFixed(3)
}
function tick() {
  requestAnimationFrame(tick)
  if (!waiting.length) return
  const data = waiting.shift(), head = new Int32Array(data, 0, 64), wide = head[40], high = head[41]
  asked--; ask()
  if (canvas.width !== wide || canvas.height !== high) { canvas.width = wide; canvas.height = high; gl.viewport(0, 0, wide, high) }
  gl.texImage2D(gl.TEXTURE_2D, 0, gl.R8, wide, high, 0, gl.RED, gl.UNSIGNED_BYTE, new Uint8Array(data, 256))
  gl.drawArrays(gl.TRIANGLES, 0, 3)
  const view = views.shift()
  photos(view); place(view); tale?.names(view); machine(head, view)
  const now = performance.now()
  shown.push(now); ran.push([now, head[43], head[42]])
  while (shown[0] < now - 1000) shown.shift()
  while (ran[0][0] < now - 1000) ran.shift()
  tell(head, new Float32Array(data, 46 * 4, 1)[0], now)
}

// ---- in words
let told = 0
function tell(head, ms, now) {
  if (now - told < (+$('speed').value < .05 ? 30 : 120)) return
  told = now
  const scale = Math.exp(eye.far), span = (at, half) => Math.max(0, Math.min(SIDE, Math.ceil((at + half) / PITCH)) - Math.max(0, Math.floor((at - half) / PITCH)))
  const many = others() > .05 ? span(eye.x, innerWidth * scale / 2) * span(eye.y, innerHeight * scale / 2) : 1
  $('many').textContent = count(many); $('screens').textContent = many === 1 ? 'machine on the screen' : 'machines on the screen'
  const seconds = Math.max(.2, (now - ran[0][0]) / 1000), all = ran.reduce((s, r) => s + r[1], 0) / seconds, each = ran.reduce((s, r) => s + r[2], 0) / seconds
  const rows = [['Pictures a second', shown.length], ['GPU for a picture', ms.toFixed(1) + ' ms'], ['Machines running', count(SIDE * SIDE - head[44])], ['Instructions a second', all > 1e9 ? (all / 1e9).toFixed(1) + ' billion' : count(all / 1e6) + ' million'], ['Speed of each', (each * .0012).toFixed(each < 80 ? 3 : 1) + ' × 1948'], ['Answers found', count(head[45])]]
  $('numbers').innerHTML = rows.map(([a, b]) => `<dt>${a}</dt><dd>${b}</dd>`).join('')
  if (tale) { tale.numbers(all); return }
  const line = head[33] & 31, code = head[line], f = code >>> 13 & 7, s = code & 31, number = head[35], stopped = head[34] > 0
  $('task').textContent = `It looks for the highest factor of ${count(number)}, and tries ${count(Math.max(1, head[20]))}.`
  if (!number) {
    $('task').textContent = stopped ? 'The program that was found has ended.' : 'It runs the program that was found.'
    if (stopped) { $('does').textContent = `Answer: ${count(head[32])}`; return }
  } else if (stopped) { $('task').textContent = `The highest factor of ${count(number)}?`; $('does').textContent = `Done: ${count(head[20] + 1)}`; return }
  if (+$('speed').value < .05) $('does').textContent = `Line ${line}: ` + [`go to the line after the one in line ${s}`, `jump by what is in line ${s}`, `load line ${s}, with the sign turned`, `store in line ${s}`, `subtract line ${s}`, `subtract line ${s}`, 'below zero? Then skip a line', 'stop'][f] + `\nAccumulator: ${count(head[32])}`
  else $('does').textContent = ''
}
$('again').onsubmit = e => { e.preventDefault(); const n = Math.round(+$('number').value.replace(/[^0-9]/g, '')); if (n >= 2) { again = Math.min(n, 1 << 20); source = null; $('number').value = again; if (+$('speed').value < .05) $('speed').value = '1' } }

// ---- the webcam: a square picture, one byte for each machine, like in a mirror
const lens = Object.assign(document.createElement('canvas'), { width: SIDE, height: SIDE }).getContext('2d', { willReadFrequently: true })
let dark = 0, bright = 255
async function startFilm() {
  $('webcam').disabled = true
  let stream
  try {
    stream = await navigator.mediaDevices.getUserMedia({ video: { width: { ideal: 1280 }, height: { ideal: 720 }, frameRate: { ideal: 30 } } })
  } catch (e) {
    $('what').textContent = e.name === 'NotAllowedError' ? 'The browser may not use the webcam. You can allow it next to the address of this page.' : 'There is no webcam that this page can use.'
    return
  } finally { $('webcam').disabled = false }
  const video = Object.assign(document.createElement('video'), { srcObject: stream, muted: true, playsInline: true })
  const line = new WebSocket(`ws://${location.host}/camera`)
  film = { stream, video, line }
  mirror(true); if (+$('speed').value < .05) $('speed').value = '1'
  const mine = film
  stream.getVideoTracks()[0].onended = line.onclose = () => { if (film === mine) stopFilm() }
  $('webcam').setAttribute('aria-pressed', true)
  lens.setTransform(-1, 0, 0, 1, SIDE, 0)
  const frame = () => {
    if (film !== mine) return
    video.requestVideoFrameCallback(frame)
    if (line.readyState === WebSocket.OPEN && line.bufferedAmount === 0) line.send(grey(video))
  }
  video.requestVideoFrameCallback(frame)
  await video.play()
  name()
  if (!isOut()) $('out').click()
}
function stopFilm() {
  const { stream, line } = film
  film = null
  mirror(false)
  stream.getTracks().forEach(t => t.stop()); line.close()
  $('webcam').setAttribute('aria-pressed', false); name()
}
function grey(video) {
  const w = video.videoWidth, h = video.videoHeight, side = Math.min(w, h)
  lens.drawImage(video, (w - side) / 2, (h - side) / 2, side, side, 0, 0, SIDE, SIDE)
  const from = new Uint32Array(lens.getImageData(0, 0, SIDE, SIDE).data.buffer), to = new Uint8Array(SIDE * SIDE), many = new Uint32Array(256), table = new Uint8Array(256)
  for (let i = 0; i < to.length; i++) { const c = from[i]; to[i] = ((c & 255) * 77 + (c >> 8 & 255) * 150 + (c >> 16 & 255) * 29) >> 8 }
  for (let i = 0; i < to.length; i += 7) many[to[i]]++
  // from the darkest to the brightest part, whatever the light in the room; slowly, so that it does not flicker
  const edge = part => { let sum = 0, v = 0; while (v < 255 && (sum += many[v]) < part * to.length / 7) v++; return v }
  dark += .1 * (edge(.02) - dark); bright += .1 * (edge(.98) - bright)
  const range = Math.max(40, bright - dark)
  for (let v = 0; v < 256; v++) table[v] = 190 * Math.max(0, Math.min(1, (v - dark) / range)) ** 1.4
  for (let i = 0; i < to.length; i++) to[i] = table[to[i]]
  return to
}
$('webcam').onclick = () => { if (film) return stopFilm(); endStory(); startFilm() }

// ---- find a program
const NAMES = { gpu: 'GPU, TornadoVM', plain: 'One CPU core, Java' }
let race = {}, sought = 0
const million = n => n < 1e6 ? count(n) : (n / 1e6).toFixed(n < 1e7 ? 1 : 0) + ' million'
$('find').onsubmit = e => {
  e.preventDefault()
  sought = parseInt($('wanted').value, 10)
  if (!Number.isFinite(sought)) return
  race = {}; $('race').innerHTML = ''; $('outcome').textContent = 'Getting ready'; $('find').lastChild.disabled = true
  const line = new WebSocket(`ws://${location.host}/hunt`), end = () => { $('find').lastChild.disabled = false; line.close() }
  line.onopen = () => line.send(String(sought))
  line.onclose = () => $('find').lastChild.disabled = false
  line.onmessage = m => {
    const news = JSON.parse(m.data)
    if (news.trouble) { $('outcome').textContent = news.trouble; end(); return }
    race[news.way] = news
    $('race').innerHTML = Object.entries(race).map(([way, r]) => `<dt>${NAMES[way]}</dt><dd${way === 'gpu' ? ' class="best"' : ''}>${r.over && !r.found ? 'not in 10 s' : r.seconds.toFixed(r.seconds < 1 ? 3 : 1) + ' s'}</dd>`).join('')
    const g = race.gpu
    $('outcome').textContent = !g.over ? `${million(g.tried)} programs tried` : g.found ? `Number ${count(g.tried)} gives ${sought}. The machine in the middle has it now.` : `Nothing among ${million(g.tried)} programs.`
    if (news.way === 'gpu' && news.found) { load(news.program, news.program.map((w, n) => n > 0 && n < 10 && codeOf(w) !== null)); $('speed').value = '0.0012'; if (isOut() || others() > .05) { const [x, y] = middle(chosen); go(nearest(), x, y, 5) } }
    if (news.way === 'plain' && news.over) end()
  }
}
$('about').onclick = () => { $('real').showModal(); $('real').scrollTop = 0 }
