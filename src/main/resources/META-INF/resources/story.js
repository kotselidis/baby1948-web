// ---- the machines are a language model, and tell a story
const EXAMPLE = 238 * SIDE + 530 // one that is a weight, in the middle of the wall
function startStory() {
  if (film) stopFilm()
  teach(-1); program(false); mirror(false); hush()
  const before = $('speed').value
  const line = new WebSocket(`ws://${location.host}/story`)
  const mine = tale = { text: '', over: false, pieces: [], born: 0, told: 0, voice: 0, says: '',
    /** @param begin how it begins */
    tell(begin, luck) {
      hush(); Object.assign(this, { luck, text: '', over: false, pieces: [], born: performance.now(), told: 0 })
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
      const t = performance.now(), recent = this.pieces.filter(p => p > t - 5000), rate = recent.length > 1 ? (recent.length - 1) / Math.max(.2, (t - recent[0]) / 1000) : 0
      const rows = [['Pictures a second', shown.length], ['Instructions a second', all > 1e9 ? (all / 1e9).toFixed(1) + ' billion' : count(all / 1e6) + ' million'], ['Word pieces a second', this.over ? '–' : rate.toFixed(1)], ['Word pieces so far', this.pieces.length], ['Machines in the model', '643,280']]
      $('numbers').innerHTML = rows.map(([a, b]) => `<dt>${a}</dt><dd>${b}</dd>`).join('')
      put($('how'), this.trouble ?? (this.over ? 'The end. Write how the next one begins, or leave it to them.' : !+$('speed').value || paced() ? 'The machines stand still. Choose a speed to go on.' : !this.pieces.length ? 'All machines get their programs' : 'The ones that light up are calculating. Click on any of them to see what it does.'))
    },
    end() {
      if (tale !== mine) return
      tale = null; hush(); line.onclose = null; line.close()
      document.body.classList.remove('telling'); $('story').setAttribute('aria-pressed', false)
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
    if (news.piece !== undefined) { mine.text += news.piece; mine.pieces.push(performance.now()); mine.show() }
    if (news.says !== undefined) mine.says = news.says
    if (news.over) { mine.over = true; mine.show() }
    if (news.trouble) mine.trouble = news.trouble
  }
  line.onclose = () => mine.end()
  const ask = setInterval(() => { if (tale !== mine) clearInterval(ask); else if (near() && line.readyState === WebSocket.OPEN) line.send('{"begin":null,"luck":false}') }, 400)
}
$('story').onclick = () => tale ? tale.end() : startStory()
$('enough').onclick = () => tale?.end()
$('begin').onsubmit = e => { e.preventDefault(); tale?.tell($('opening').value, true) }
