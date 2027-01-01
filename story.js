// ---- the machines are a language model, and tell a story
const EXAMPLE = 238 * SIDE + 530 // one that is a weight, in the middle of the wall
let introducing = false, explained = false // the explanation that comes before the first story
async function introduce() {
  if (film) stopFilm()
  teach(-1); program(false); mirror(false); hush()
  introducing = true; $('tells').textContent = 'Tell a story'
  document.body.classList.add('telling', 'introducing'); $('story').setAttribute('aria-pressed', true)
  if (!isOut()) all(14)
  const text = await explain()
  if (introducing && pressed('voice')) say(text, $('explains'))
}
async function explain() {
  const { story } = await tutorial
  $('plot').textContent = story.title; spans($('explains'), story.text.join(' '))
  let last = -1
  for (const t of story.text) { last += sentences(t).length; $('explains').children[last].nextSibling.textContent = '\n\n' }
  return story.text.join(' ')
}
function endStory() {
  if (introducing) { introducing = false; hush(); document.body.classList.remove('telling', 'introducing'); $('story').setAttribute('aria-pressed', false) }
  tale?.end()
}
/** Shows or hides the explanation while the story goes on. */
async function remind(on) {
  await explain()
  if (!tale) return
  document.body.classList.toggle('explaining', on); $('tells').textContent = 'Back to the story'; 
  if (on) $('tale').scrollTop = 0
}
function startStory() {
  if (film) stopFilm()
  teach(-1); program(false); mirror(false); hush()
  introducing = false; explained = true
  document.body.classList.remove('introducing')
  const before = $('speed').value
  const line = new WebSocket(`ws://${location.host}/story`)
  const mine = tale = { text: '', over: false, pieces: [], born: 0, told: 0, voice: 0, says: '', guess: null, guessed: 0, parts: [],
    /** @param begin how it begins */
    tell(begin, luck) {
      hush(); Object.assign(this, { luck, text: '', over: false, pieces: [], born: performance.now(), told: 0, guess: null, guessed: 0 }); $('guesses').hidden = true
      $('told').replaceChildren(); $('how').textContent = 'All machines get their programs'
      line.send(JSON.stringify({ begin, luck }))
      if (pressed('voice')) this.recite()
    },
    /** The sentences that are complete, and at the end all of them. */
    sentences() {
      const every = this.text.match(/[^.!?]*(?:[.!?]+["”]?\s*|$)/g).filter(t => t.trim())
      return this.over || /[.!?]["”]?\s+$/.test(this.text) ? every : every.slice(0, -1)
    },
    show() {
      const every = this.text.match(/[^.!?]*(?:[.!?]+["”]?\s*|$)/g).filter(Boolean), box = $('told'), low = box.scrollHeight - box.scrollTop - box.clientHeight < 40
      every.forEach((t, n) => put(box.children[n] ?? box.appendChild(document.createElement('span')), t))
      if (low && !box.querySelector('.said')) box.scrollTop = box.scrollHeight
    },
    /** What the model thinks comes next. Not each time, because nobody can read so fast. */
    guesses() {
      const t = performance.now(), g = this.guess
      if (!g || g.seen || t - this.guessed < 1500 && !this.over) return
      g.seen = true; this.guessed = t; $('guesses').hidden = false
      const words = g.before.trim().split(/\s+/).filter(Boolean)
      $('after').replaceChildren(words.length ? 'After ' : 'At the beginning', cell('q', (words.length > 4 ? '… ' : '') + words.slice(-4).join(' ')), words.length ? ' it guesses' : ' it guesses')
      if (!words.length) $('after').querySelector('q').remove()
      $('chances').replaceChildren(...g.guesses.flatMap(({ text, chance, taken }) => {
        const name = cell('dt', text.trim() ? (/^[a-z]/i.test(text) && g.before && !/["“\n]$/.test(g.before) ? '…' : '') + text.trim() : text.includes('\n') ? 'new line' : 'space'), bar = cell('dd', chance < 1 ? '<1%' : Math.round(chance) + '%')
        bar.style.setProperty('--chance', chance + '%')
        if (taken) { name.className = bar.className = 'taken' }
        return [name, bar]
      }))
    },
    /** The names of the parts of the model, beside the wall. */
    names(view) {
      const box = $('parts'), right = innerWidth / 2 + (SIDE * PITCH - view.x) / view.scale, wide = SIDE * PITCH / view.scale, left = Math.min(right + 6, innerWidth - (innerWidth > 760 ? 347 : 110)) // not under the numbers
      box.style.opacity = wide < 1.4 * innerWidth ? 1 : 0
      if (box.children.length !== this.parts.length) box.replaceChildren(...this.parts.map(p => cell('span', p.name)))
      this.parts.forEach(({ from, to }, n) => {
        const y = at => innerHeight / 2 + (at / SIDE * PITCH - view.y) / view.scale, label = box.children[n]
        Object.assign(label.style, { top: y(from) + 1 + 'px', height: y(to) - y(from) - 2 + 'px', left: left + 'px' })
      })
    },
    /** The narrator reads each sentence as soon as it is there. */
    async recite() {
      hush()
      const me = telling, gone = () => me !== telling || tale !== mine
      try {
        const files = this.luck ? {} : await recorded // the first story is always the same
        if (gone()) return
        speaker().catch(() => {})
        let man
        while (!gone()) {
          const all = this.sentences()
          if (this.told >= all.length) { if (this.over) break; await wait(.1); continue }
          const n = this.told, text = all[n].trim(), after = all[n + 1]?.trim()
          const begins = () => { if (!gone()) { follow($('told'), n); $('told').children[n]?.scrollIntoView({ block: 'nearest' }) } }
          if (files[after]) piece(files[after]).catch(() => {}) // so that it is ready
          const sound = files[text] && await piece(files[text]).catch(() => null)
          if (gone()) return
          if (sound) await play(sound, begins)
          else {
            man ??= await findVoice()
            if (gone()) return
            await speak(text, man, begins)
          }
          if (gone()) return
          this.told = n + 1
        }
        if (!gone()) follow(null)
      } catch (e) { if (!gone()) { follow(null); this.trouble = e.name === 'NotAllowedError' ? 'Your browser blocked the voice. Press Voice on twice.' : 'This browser has no English voice of its own. You can read along.' } }
    },
    /** What the chosen machine has in its store; its instructions end with STP. */
    adopt() {
      source = [...now.store]
      const last = source.findIndex((w, n) => n > 0 && w === 7 << 13)
      codes = source.map((w, n) => n > 0 && n <= last && codeOf(w) !== null)
      put($('news'), this.says)
    },
    numbers(all) {
      this.guesses()
      const t = performance.now(), recent = this.pieces.filter(p => p > t - 5000), rate = recent.length > 1 ? (recent.length - 1) / Math.max(.2, (t - recent[0]) / 1000) : 0
      const rows = [['Pictures a second', shown.length], ['Instructions a second', all > 1e9 ? (all / 1e9).toFixed(1) + ' billion' : count(all / 1e6) + ' million'], ['Word pieces a second', this.over ? '–' : rate.toFixed(1)], ['Word pieces so far', this.pieces.length], ['Machines in the model', '643,280']]
      $('numbers').innerHTML = rows.map(([a, b]) => `<dt>${a}</dt><dd>${b}</dd>`).join('')
      put($('how'), this.trouble ?? (this.over ? 'The end. Write how the next one begins, or leave it to them.' : !+$('speed').value || paced() ? 'The machines stand still. Choose a speed to go on.' : !this.pieces.length ? 'All machines get their programs' : 'The Babies that light up are calculating. Click on any of them to see what it does.'))
    },
    end() {
      if (tale !== mine) return
      tale = null; hush(); line.onclose = null; line.close()
      document.body.classList.remove('telling', 'explaining'); $('parts').replaceChildren(); $('story').setAttribute('aria-pressed', false)
      $('speed').value = before; chosen = HERO; source = null; changed = true
      if (isOut()) all(2); else go(nearest(), ...middle(HERO), 1.5)
    } }
  document.body.classList.add('telling'); $('story').setAttribute('aria-pressed', true)
  $('speed').value = '10'; chosen = EXAMPLE; source = null; changed = true
  name()
  all(isOut() ? 2 : 14)
  line.onopen = () => mine.tell($('opening').value, !!$('opening').value)
  line.onmessage = e => {
    const news = JSON.parse(e.data)
    if (news.parts) { mine.parts = news.parts; Object.assign(mine, { text: '', pieces: [], guess: null }); $('told').replaceChildren() } // what still came from the story before is gone
    if (news.piece !== undefined) { if (news.guesses.length) mine.guess = { before: mine.text, guesses: news.guesses }; mine.text += news.piece; mine.pieces.push(performance.now()); mine.show() }
    if (news.says !== undefined) mine.says = news.says
    if (news.over) { mine.over = true; mine.show() }
    if (news.trouble) mine.trouble = news.trouble
  }
  line.onclose = () => mine.end()
  const ask = setInterval(() => { if (tale !== mine) clearInterval(ask); else if (near() && line.readyState === WebSocket.OPEN) line.send('{"begin":null,"luck":false}') }, 400)
}
$('story').onclick = () => tale || introducing ? endStory() : explained ? startStory() : introduce()
$('enough').onclick = endStory
$('tells').onclick = () => tale ? remind(false) : startStory()
$('explain').onclick = () => remind(true)
$('begin').onsubmit = e => { e.preventDefault(); tale?.tell($('opening').value, true) }
