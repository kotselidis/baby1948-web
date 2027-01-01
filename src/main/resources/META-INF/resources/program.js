// ---- the machine in the middle, as the page knows it
const FUNCTIONS = ['JMP', 'JRP', 'LDN', 'STO', 'SUB', 'SUB', 'CMP', 'STP'], ALSO = { SKN: 'CMP', HLT: 'STP', STOP: 'STP' }
const now = { store: new Int32Array(32), a: 0, line: 0, stopped: false, count: 0, last: -1, news: '' }
let source = null // the program as it was written; null: take the one that the machine has
let codes = [] // which lines were written as an instruction
let tells = false, talking = false, rest = 0, changed = false, loads = 0, order = null, steps = 0, pace = '0.0048'
const tutorial = fetch('tutorial.json').then(r => r.json())
let known = {}
tutorial.then(t => {
  known = Object.fromEntries(t.programs.map(p => [p.id, p]))
  $('examples').append(...t.programs.filter(p => !p.hidden).map(p => new Option(p.title, p.id)))
})

const TOLD = '0.00001' // the machine waits for the narrator
const paced = () => $('speed').value === TOLD
const minus = n => count(n).replace('-', '−')
const codeOf = word => { const f = word >>> 13 & 7, s = word & 31; return f !== 5 && word === (f << 13 | s) ? FUNCTIONS[f] + (f < 6 ? ' ' + s : '') : null }
const textOf = (word, code) => (code && codeOf(word)) || (word ? String(word) : '')
/** @returns the word and if it is an instruction, or what is wrong */
function read(text) {
  const t = text.trim().toUpperCase().replace('−', '-')
  if (!t) return { word: 0, code: false }
  if (/^[-+]?\d+$/.test(t)) return Math.abs(+t) < 2 ** 31 || +t === -(2 ** 31) ? { word: +t, code: false } : { wrong: 'too large for 32 bits' }
  const [, name, line] = /^([A-Z]+)\s*(\d*)$/.exec(t) ?? [], f = FUNCTIONS.indexOf(ALSO[name] ?? name)
  if (f < 0) return { wrong: 'write it like LDN 10' }
  if (f > 5) return line ? { wrong: 'this one has no line' } : { word: f << 13, code: true }
  if (line === '') return { wrong: 'which line? 0 to 31' }
  return +line < 32 ? { word: f << 13 | +line, code: true } : { wrong: 'there are only lines 0 to 31' }
}
function words(word, code, store) {
  if (!code || !codeOf(word)) return ''
  const f = word >>> 13 & 7, s = word & 31
  return [`go to line ${store[s] + 1 & 31}`, `jump by line ${s}`, `load line ${s}, sign turned`, `store in line ${s}`, `subtract line ${s}`, '', 'below zero? skip a line', 'stop'][f]
}
const parse = lines => { const word = Array(32).fill(0), code = Array(32).fill(false); for (const [n, text] of Object.entries(lines)) { const r = read(text); word[n] = r.word; code[n] = r.code } return { word, code } }

/** Gives the machine a program, from the start. @param first so many steps at once */
function load(word, code, first = 0) {
  source = [...word]; codes = [...code]; order = source; steps = first; again = 0
  now.count = 0; now.last = -1; now.news = ''
}
/** What goes to the server with the next picture. */
function orders() {
  const o = { program: order, step: steps }
  if (order || again) loads++
  o.loads = !!(order || again); order = null; steps = 0
  return o
}
/** Hears about each picture. */
function machine(head, view) {
  if (view.loads) { loads--; now.line = now.a = 0; now.count = 0 }
  if (loads > 0 || view.chosen !== chosen) return // this is still the old one
  const did = head[37], from = now.line + 1 & 31, before = now.store.slice(), a = now.a
  now.store.set(head.subarray(0, 32)); now.a = head[32]; now.line = head[33] & 31; now.stopped = head[34] > 0; now.count += did
  if (tale) tale.adopt(); else if (!source) adopt(head[35])
  if (did === 1 && !view.first) { now.last = from; now.news = happened(from, before[from], a, now); tells = paced() || !+$('speed').value } else if (did) { now.last = view.first && !now.stopped ? now.line : -1; now.news = '' }
  document.body.classList.toggle('near', near())
  if (near()) { list(); lesson() }
  if (paced() && near() && !loads && !order && !steps && !talking && !now.stopped && performance.now() > rest) { steps = 1; rest = performance.now() + 1400 }
}
function happened(line, word, a, now) {
  const f = word >>> 13 & 7, s = word & 31, next = now.line + 1 & 31
  return `Line ${line} ` + [`jumps to line ${next}.`, `jumps to line ${next}.`, `loads line ${s} and turns the sign: ${minus(now.a)}.`, `stores ${minus(now.a)} in line ${s}.`,
    `subtracts line ${s}: ${minus(now.a)}.`, `subtracts line ${s}: ${minus(now.a)}.`,
    now.a < 0 ? `finds it below zero, and skips line ${line + 1 & 31}.` : 'finds it not below zero, and goes on.', 'stops the machine.'][f]
}
/** Takes over what the machine runs already. */
function adopt(number) {
  if (number && known.first) {
    const { word, code } = parse(known.first.lines)
    word[19] = -number; word[20] = number - 1; word[22] = 1 - number; word[24] = 0
    source = word; codes = code
  } else { source = [...now.store]; codes = source.map(w => w !== 0 && codeOf(w) !== null) }
  $('examples').value = ''
}

// ---- the list with the 32 lines
const rows = Array.from({ length: 32 }, (_, n) => {
  const row = document.createElement('li'), input = Object.assign(document.createElement('input'), { spellcheck: false, autocomplete: 'off', maxLength: 12 }), number = document.createElement('b'), says = document.createElement('span')
  number.textContent = n; input.setAttribute('aria-label', `Line ${n}`)
  row.append(number, input, says); $('lines').append(row)
  let was
  const check = () => { const r = read(input.value); row.classList.toggle('wrong', !!r.wrong); says.textContent = r.wrong ?? words(r.word, r.code, source ?? now.store); return r }
  input.onfocus = () => { was = input.value; input.select() }
  input.oninput = check
  input.onblur = () => {
    const r = check()
    if (r.wrong || input.value === was) return // what is wrong stays, and says why
    write(n, r.word, r.code)
  }
  input.onkeydown = e => {
    const to = e.key === 'Enter' || e.key === 'ArrowDown' ? n + 1 : e.key === 'ArrowUp' ? n - 1 : -1
    if (e.key === 'Escape') { input.value = was; row.classList.remove('wrong'); input.blur() }
    if (to >= 0 && to < 32) { e.preventDefault(); rows[to].input.focus() } else if (e.key === 'Enter') input.blur()
  }
  return { row, input, says }
})
/** Changes a line. The machine goes back to the start. */
function write(line, word, code) {
  if (!source || tale) return
  program(true)
  const w = [...source], c = [...codes]; w[line] = word; c[line] = code
  $('speed').value = '0'; changed = true; $('examples').value = ''
  load(w, c)
}
let lit = -2, points = -2
const put = (e, text) => { if (e.textContent !== text) e.textContent = text }
function list() {
  const fast = tale || +$('speed').value > .05 && !now.stopped // too fast to follow
  const next = tale || now.stopped || fast ? -1 : now.line + 1 & 31, last = fast ? -1 : now.last >= 0 ? now.last : now.count ? now.line : -1
  rows.forEach(({ row, input, says }, n) => {
    if (document.activeElement === input || row.classList.contains('wrong')) return
    const code = codes[n] && now.store[n] === source[n], text = textOf(now.store[n], code)
    if (input.value !== text) input.value = text
    put(says, words(now.store[n], code, now.store))
  })
  if (last !== lit) { rows[lit]?.row.classList.remove('last'); rows[last]?.row.classList.add('last'); lit = last }
  if (next !== points) {
    rows[points]?.row.classList.remove('next'); rows[next]?.row.classList.add('next'); points = next
    if (rows[next] && !$('lines').contains(document.activeElement)) rows[next].row.scrollIntoView({ block: 'nearest' })
  }
  const runs = +$('speed').value > 0 && !now.stopped
  put($('run'), runs ? 'Stop' : 'Run'); $('step').disabled = now.stopped
  put($('sum'), minus(now.a))
  if (!tale) put($('news'), now.stopped && !(now.news && talking) ? `The program has ended after ${count(now.count)} instructions.` : +$('speed').value > .05 ? 'It runs.' : now.news || (now.count ? `Stopped. Line ${next} is next.` : 'Ready. Line 1 is the first one.'))
}
const restart = () => source && load(source, codes)
$('run').onclick = () => {
  if ($('run').textContent === 'Stop') { if (paced()) hush(); $('speed').value = '0'; program(true); return }
  if (now.stopped) restart()
  $('speed').value = LESSON()?.speed ?? pace
}
$('step').onclick = () => { program(true); $('speed').value = '0'; steps++ }
$('reset').onclick = () => { program(true); $('speed').value = '0'; restart() }
$('speed').onchange = () => { if (+$('speed').value) pace = $('speed').value; if (near() && now.stopped && +$('speed').value && !tale) restart() }
$('examples').onchange = () => { const p = known[$('examples').value]; if (!p) return; program(true); const { word, code } = parse(p.lines); clean(); $('speed').value = '0'; changed = true; load(word, code); $('news').textContent = p.about; about = p.about }
const clean = () => rows.forEach(r => r.row.classList.remove('wrong'))

// ---- the dots in the round glass are switches
function spot(e) {
  if (!near() || travel || tale) return null
  const [x, y] = middle(chosen), bit = Math.floor(eye.x + (e.clientX - innerWidth / 2) * Math.exp(eye.far) - x + 16), line = Math.floor(eye.y + (e.clientY - innerHeight / 2) * Math.exp(eye.far) - y + 16)
  return bit >= 0 && bit < 32 && line >= 0 && line < 32 ? { bit, line } : null
}
function flip({ bit, line }) {
  const word = now.store[line] ^ 1 << bit
  write(line, word, codes[line] && codeOf(word) !== null)
}
let over = -1
canvas.addEventListener('pointermove', e => {
  const at = spot(e)
  canvas.style.cursor = at ? 'pointer' : ''
  $('spot').textContent = !at ? '' : `Line ${at.line}, bit ${at.bit}: ` + (codes[at.line] && at.bit < 5 ? 'which line' : codes[at.line] && at.bit > 12 && at.bit < 16 ? 'what to do' : codes[at.line] ? 'not used' : `counts ${minus(1 << at.bit)}`)
  rows[over]?.row.classList.remove('over'); over = at ? at.line : -1; rows[over]?.row.classList.add('over')
})
canvas.addEventListener('pointerleave', () => { $('spot').textContent = ''; rows[over]?.row.classList.remove('over'); over = -1 })

function program(on) {
  if (on) endStory()
  if (programming === on) return
  programming = on
  document.body.classList.toggle('programming', on); $('program').setAttribute('aria-pressed', on)
  if (on && document.body.classList.contains('mirror')) mirror(false)
  if (on) { $('speed').value = '0'; clean() } else { canvas.style.cursor = ''; $('spot').textContent = '' }
  const [x, y] = middle(chosen)
  if (on || !isOut()) go(nearest(), x, y, on && isOut() ? 6 : 1.2)
}
$('program').onclick = () => { if (programming) { teach(-1); program(false); $('speed').value = '1'; if (now.stopped) restart() } else program(true) }

// ---- the narrator
// What is always the same was recorded with the voice of the original. Everything else the browser speaks, with a voice of this computer. Voices that send the text to a server are not used.
const speech = window.speechSynthesis
let saying = null
const MEN = /Daniel|Arthur|Oliver|George|Ryan|Thomas/
function voice() {
  const worth = v => (/^en[-_]GB/i.test(v.lang) ? 4 : 0) + (MEN.test(v.name) ? 2 : 0) + (v.default ? 1 : 0)
  return (speech?.getVoices() ?? []).filter(v => v.localService && /^en\b|^en_/i.test(v.lang)).sort((a, b) => worth(b) - worth(a))[0]
}
/** Some browsers tell their voices only after a while. */
async function findVoice() {
  for (let n = 0; n < 20 && speech && !voice(); n++) await wait(.1)
  const found = voice()
  if (!found) throw new Error('No voice')
  return found
}
speech?.getVoices()
addEventListener('pagehide', () => speech?.cancel())
// A silent line to the loudspeaker stays open. Without it, wireless headphones fall asleep between two sentences, and miss the next one.
let air
function speaker() {
  if (!air) {
    air = new AudioContext()
    const silence = new ConstantSourceNode(air, { offset: 0 }); silence.connect(air.destination); silence.start()
  }
  return air.resume()
}
addEventListener('pointerdown', () => { if (pressed('voice')) speaker() })
const wait = seconds => new Promise(r => setTimeout(r, Math.max(0, seconds * 1000)))
const pressed = id => $(id).getAttribute('aria-pressed') === 'true'
let telling = 0, playing = null
const recorded = fetch('voice/voice.json').then(r => r.ok ? r.json() : {}).catch(() => ({})), pieces = new Map()
/** The recording of a sentence. */
function piece(file) {
  if (!pieces.has(file)) {
    const sound = fetch(`voice/${file}`).then(r => { if (!r.ok) throw new Error(r.status); return r.arrayBuffer() }).then(b => air.decodeAudioData(b))
    sound.catch(() => pieces.delete(file))
    pieces.set(file, sound)
  }
  return pieces.get(file)
}
/** Plays a recording. @param begins when one can hear it */
async function play(buffer, begins) {
  const mine = telling
  if (air.state !== 'running') await Promise.race([speaker(), wait(1)])
  if (mine !== telling) return
  if (air.state !== 'running') throw new DOMException('', 'NotAllowedError')
  await new Promise(done => {
    playing = new AudioBufferSourceNode(air, { buffer })
    playing.connect(air.destination); playing.onended = done; playing.start()
    setTimeout(begins, 1000 * (air.outputLatency || 0))
  })
}
/** Says one sentence. @param begins when one can hear it */
const speak = (text, man, begins) => new Promise((done, fail) => {
  const u = saying = new SpeechSynthesisUtterance(text.replace(/-(?=\d)/g, 'minus '))
  u.voice = man; u.lang = man.lang
  const silent = setTimeout(() => { if (saying === u) speech.cancel(); fail(new DOMException('', 'NotAllowedError')) }, 5000)
  u.onstart = () => { clearTimeout(silent); begins() }
  u.onend = () => { clearTimeout(silent); done() }
  u.onerror = e => { clearTimeout(silent); e.error === 'not-allowed' ? fail(new DOMException('', 'NotAllowedError')) : e.error === 'canceled' || e.error === 'interrupted' ? done() : fail(new Error(e.error)) }
  speech.speak(u)
})
const sentences = text => text.replaceAll('−', '-').split(/(?<=[.!?]) +/)
function hush() { telling++; talking = false; saying = null; speech?.cancel(); playing?.stop(); playing = null; put($('listen'), 'Listen'); $('voicing').textContent = ''; follow(null) }
/** Lights up the sentence that is being said, and shows the frames that belong to it. @param n null when nobody speaks */
function follow(where, n) {
  document.querySelectorAll('.said').forEach(s => s.classList.remove('said'))
  if (where) (where.children[n] ?? where).classList.add('said')
  if (!where || where === $('lesson')) for (const f of frames) f.box.style.visibility = where && f.from > n ? 'hidden' : ''
}
const spans = (e, text) => e.replaceChildren(...text.split(/(?<=[.!?]) +/).flatMap((t, n) => { const s = document.createElement('span'); s.textContent = t; return [s, ' '] }))
async function say(text, where = null) {
  hush()
  const mine = telling
  talking = true
  put($('listen'), 'Quiet')
  const slow = setTimeout(() => { if (mine === telling) $('voicing').textContent = 'The narrator is getting ready' }, 700)
  try {
    const all = sentences(text), files = await recorded, known = all.every(s => files[s])
    if (mine !== telling) return
    if (known) speaker().catch(() => {})
    let man
    for (let n = 0; n < all.length; n++) {
      if (mine !== telling) return
      const begins = () => { if (mine === telling) { $('voicing').textContent = ''; follow(where, n) } }
      if (known && all[n + 1]) piece(files[all[n + 1]]).catch(() => {}) // so that it is ready
      const sound = known && await piece(files[all[n]]).catch(() => null)
      if (mine !== telling) return
      if (sound) await play(sound, begins)
      else {
        man ??= await findVoice()
        if (mine !== telling) return
        await speak(all[n], man, begins)
      }
    }
    if (mine !== telling) return
    put($('listen'), 'Listen'); follow(null)
  } catch (e) {
    if (mine !== telling) return
    put($('listen'), 'Listen'); follow(null)
    $('voicing').textContent = e.name === 'NotAllowedError' ? 'Your browser blocked the voice. Press Listen.' : 'This browser has no English voice of its own. You can read along.'
  } finally { clearTimeout(slow); if (mine === telling) talking = false }
}
$('voice').onclick = () => { const on = !pressed('voice'); $('voice').setAttribute('aria-pressed', on); put($('voice'), on ? 'Voice on' : 'Voice off'); if (on) speaker(); else air?.suspend(); if (!on) hush(); else if (introducing) introduce(); else if (tale) tale.recite(); else if (document.body.classList.contains('mirror')) mirror(true); else if (LESSON()) say(LESSON().text, $('lesson')) }

// ---- the tutorial
let lessons = [], at = -1, solved = false, about = ''
const LESSON = () => lessons[at]
const start = n => { // the program and the steps that a lesson begins with
  let p = n; while (p > 0 && !lessons[p].program) p--
  return { id: lessons[p].program, steps: lessons[n].program ? 0 : lessons[n - 1].task?.steps ?? 0 }
}
let having = ''
async function teach(n) {
  lessons = (await tutorial).lessons
  if (n >= 0) endStory()
  hush()
  if (n >= lessons.length) n = -1
  at = n; solved = false
  const l = LESSON()
  if (l) document.body.classList.remove('mirror')
  document.body.classList.toggle('learning', !!l); $('tutorial').setAttribute('aria-pressed', !!l)
  marks(l?.marks ?? [])
  if (!l) { having = ''; return }
  $('place').textContent = `${n + 1} of ${lessons.length}`; $('title').textContent = l.title; spans($('lesson'), l.text); $('good').textContent = ''
  $('back').disabled = n === 0; $('onward').textContent = n === lessons.length - 1 ? 'Finish' : 'Next'; $('onward').classList.toggle('main', !l.task)
  if (l.zoom) { program(false); $('speed').value = '1'; if (!isOut()) $('out').click() } else {
    program(true); $('speed').value = '0'
    const s = start(n)
    if (l.program || having !== s.id || changed || now.count !== s.steps) { const { word, code } = parse(known[s.id].lines); clean(); load(word, code, s.steps); $('examples').value = known[s.id].hidden ? '' : s.id }
    having = s.id
  }
  changed = false
  if (pressed('voice')) say(l.text, $('lesson'))
}
/** Looks if the visitor has done what the lesson asks for. */
function lesson() {
  const l = LESSON(), t = l?.task
  if (order || steps) return
  const news = tells && now.news
  tells = false
  if (!t || solved || t.steps && now.count < t.steps || t.stopped && !now.stopped || t.changed && !changed || t.line !== undefined && now.store[t.line] !== t.is) { if (news && pressed('voice')) say(news, $('news')); return }
  solved = true
  const text = l.done.replace('{A}', minus(now.a))
  spans($('good'), text); $('onward').classList.add('main')
  if (pressed('voice')) say(text, $('good'))
}
$('tutorial').onclick = () => { if (at >= 0) teach(-1); else teach(0) }
$('onward').onclick = () => teach(at + 1)
$('back').onclick = () => teach(at - 1)
$('listen').onclick = () => { if ($('listen').textContent === 'Quiet') hush(); else if (document.body.classList.contains('mirror')) tutorial.then(t => say(t.webcam.text, $('lesson'))); else if (solved) say($('good').textContent.trim(), $('good')); else say(LESSON().text, $('lesson')) }

/** Explains the webcam, in the same place as a lesson. */
async function mirror(on) {
  if (on) { await teach(-1); program(false) }
  document.body.classList.toggle('mirror', on)
  hush()
  if (!on) return
  const { webcam } = await tutorial
  $('place').textContent = 'Webcam'; $('title').textContent = webcam.title; spans($('lesson'), webcam.text); $('good').textContent = ''
  if (pressed('voice')) say(webcam.text, $('lesson'))
}

// ---- frames around the dots that a lesson talks about
let frames = []
function marks(all) {
  $('marks').replaceChildren()
  frames = all.map(m => { const box = document.createElement('div'), label = document.createElement('span'); label.textContent = m.says; if (m.above) box.className = 'above'; box.append(label); $('marks').append(box); return { from: 0, ...m, box } })
}
function place(view) {
  if (!frames.length) return
  const [x, y] = middle(view.chosen), px = d => innerWidth / 2 + (x - 16 + d - view.x) / view.scale, py = d => innerHeight / 2 + (y - 16 + d - view.y) / view.scale
  $('marks').style.opacity = view.others > .05 ? 0 : 1
  for (const { box, lines: [l, m], bits: [b, c] } of frames) Object.assign(box.style, { left: px(b) - 3 + 'px', top: py(l) - 2 + 'px', width: (c + 1 - b) / view.scale + 6 + 'px', height: (m + 1 - l) / view.scale + 4 + 'px' })
}

// ---- TornadoVM and the GPU
const KERNELS = [['Machines', '#6dff93', ['live', 'story']], ['Count', '#ffd76a', ['before', 'count', 'after']], ['Draw', '#59c7ff', ['draw']], ['Glow', '#c792ff', ['shrink', 'across', 'down']], ['Brightness', '#ff9f6b', ['develop']]]
const curve = [], cell = (tag, text) => Object.assign(document.createElement(tag), { textContent: text })
const bytes = n => n >= 1e9 ? (n / 1e9).toFixed(1) + ' GB' : count(n / 1e6) + ' MB'
async function look() {
  try {
    const reply = await fetch('/api/tech')
    if (reply.ok) tech(await reply.json())
  } catch { /* the server is away, and the page says so already */ }
  setTimeout(look, 1000)
}
function tech({ gpu, kernels, versions, java, cpu, cores, heap }) {
  if (!gpu) return
  const backend = { METAL: 'Metal', PTX: 'PTX', CUDA: 'CUDA', OPENCL: 'OpenCL', WEBGPU: 'WebGPU' }[gpu.backend] ?? gpu.backend
  put($('tornado'), `TornadoVM ${versions.tornadovm}, ${backend}`)
  put($('load'), gpu.load < 0 ? 'GPU' : gpu.load + '%')
  put($('gpu'), (gpu.load < 0 ? '' : 'GPU in use\n') + gpu.name + (gpu.cores ? `\n${gpu.cores} cores` : ''))
  $('curve').hidden = gpu.load < 0
  curve.push(Math.max(0, gpu.load)); if (curve.length > 60) curve.shift()
  const c = $('curve').getContext('2d'), x = i => 260 - (curve.length - 1 - i) * 4.4, y = v => 65 - v * .62
  c.clearRect(0, 0, 260, 68); c.beginPath(); curve.forEach((v, i) => c.lineTo(x(i), y(v)))
  c.strokeStyle = '#6dff93'; c.lineWidth = 2.5; c.stroke(); c.lineTo(260, 68); c.lineTo(x(0), 68); c.fillStyle = '#6dff9333'; c.fill()
  const parts = KERNELS.map(([name, color, all]) => ({ name, color, ms: all.reduce((s, k) => s + (kernels[k] ?? 0), 0) })), whole = parts.reduce((s, p) => s + p.ms, 0)
  $('bar').replaceChildren(...parts.map(p => { const d = cell('div', ''); d.title = `${p.name}: ${p.ms.toFixed(2)} ms`; d.style.cssText = `flex: ${p.ms / (whole || 1)} 0 0; background: ${p.color}`; return d }))
  if ($('techbody').hidden) return
  $('key').replaceChildren(...parts.map(p => { const d = cell('div', ''), i = cell('i', ''); i.style.background = p.color; d.append(i, p.name, cell('span', p.ms.toFixed(2) + ' ms')); return d }))
  $('stack').replaceChildren(...[['Kernels for a picture', `${Object.keys(kernels).length}, ${whole.toFixed(1)} ms`], gpu.memory > 0 && ['GPU memory in use', bytes(gpu.memory)], ['Java', `compiled for the browser with TeaVM`], cpu >= 0 && ['CPU load of the demo', `${cpu.toFixed(1)}% of ${cores} cores`], heap >= 0 && ['Java heap', bytes(heap)]].filter(Boolean).flatMap(([a, b]) => [cell('dt', a), cell('dd', b)]))
}
$('more').onclick = () => { const open = $('techbody').hidden; $('techbody').hidden = !open; $('more').setAttribute('aria-expanded', open); $('more').textContent = open ? 'Less' : 'More' }

connect(); tick(); look()
