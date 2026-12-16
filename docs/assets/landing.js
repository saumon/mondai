// Landing page: inks sections in as they scroll into view, and plays the
// mock-up of the app. Without this script, or with reduced motion, every
// element is shown in its final state.

const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches
const canObserve = "IntersectionObserver" in window

// ---------- Sections ----------

// Until a [data-reveal] block is visible, its animations wait on their first
// frame (see landing.css). The class is set here, not in the page, so that a
// missing script never leaves the page frozen.
function revealSections() {
  if (reducedMotion || !canObserve) return

  document.documentElement.classList.add("js-reveal")
  const observer = new IntersectionObserver((entries) => {
    for (const entry of entries) {
      if (!entry.isIntersecting) continue
      entry.target.classList.add("is-visible")
      observer.unobserve(entry.target)
    }
  }, { rootMargin: "0px 0px -12% 0px" })

  document.querySelectorAll("[data-reveal]").forEach((element) => observer.observe(element))
}

// ---------- Mock-up ----------

const RANKS = ["一", "二", "三"]

// Waits that stop while the mock-up is off screen, then resume.
class Clock {
  constructor() {
    this.paused = false
    this.timers = new Set()
  }

  wait(ms) {
    return new Promise((resolve) => {
      const timer = { remaining: ms, start: 0, id: null }
      timer.run = () => {
        timer.start = performance.now()
        timer.id = setTimeout(() => {
          this.timers.delete(timer)
          resolve()
        }, timer.remaining)
      }
      timer.stop = () => {
        if (timer.id === null) return
        clearTimeout(timer.id)
        timer.id = null
        timer.remaining -= performance.now() - timer.start
      }
      this.timers.add(timer)
      if (!this.paused) timer.run()
    })
  }

  // Counts an element's text from 0 to a value, like the app's count-up.
  count(element, to, duration) {
    return new Promise((resolve) => {
      let elapsed = 0
      let last = performance.now()
      const step = (now) => {
        if (!this.paused) elapsed += now - last
        last = now
        const progress = Math.min(elapsed / duration, 1)
        element.textContent = String(Math.round(to * (1 - Math.pow(1 - progress, 3))))
        if (progress < 1) requestAnimationFrame(step)
        else resolve()
      }
      requestAnimationFrame(step)
    })
  }

  pause() {
    this.paused = true
    this.timers.forEach((timer) => timer.stop())
  }

  resume() {
    this.paused = false
    this.timers.forEach((timer) => { if (timer.id === null) timer.run() })
  }
}

class Mock {
  constructor(element) {
    this.element = element
    this.list = element.querySelector("[data-mock-list]")
    this.rows = [...this.list.children]
    this.scores = [...element.querySelectorAll("[data-mock-score]")]
    this.button = element.querySelector("[data-mock-vote]")
    this.votedRow = this.button.closest(".mock__row")
    this.votedScore = this.votedRow.querySelector("[data-mock-score]")
    this.cursor = element.querySelector("[data-mock-cursor]")
    this.toast = element.querySelector("[data-mock-toast]")
    this.clock = new Clock()
  }

  // The state after the vote, shown at once when motion is reduced.
  showFinalState() {
    this.button.classList.add("is-voted")
    this.votedScore.textContent = this.votedScore.dataset.mockVotedScore
    this.moveVotedRowUp()
  }

  pause() {
    this.clock.pause()
    this.element.classList.add("is-paused")
  }

  resume() {
    this.element.classList.remove("is-paused")
    this.clock.resume()
  }

  async play() {
    for (;;) {
      this.reset()
      await Promise.all(this.scores.map((score) => this.clock.count(score, Number(score.dataset.mockScore), 1100)))
      await this.clock.wait(700)
      await this.vote()
      await this.clock.wait(1500)
      await this.publish()
      await this.clock.wait(1200)
    }
  }

  reset() {
    this.list.replaceChildren(...this.rows)
    this.updateRanks()
    this.button.classList.remove("is-voted")
    this.button.replaceChildren(this.button.textContent)
    this.scores.forEach((score) => {
      score.textContent = "0"
      score.classList.remove("is-bumped")
    })
    this.rows.forEach((row) => row.classList.remove("is-flashing", "is-moving"))
    this.toast.classList.remove("is-shown", "is-leaving")
  }

  async vote() {
    // The fingertip comes over the 賛 button, then presses it.
    const mockBox = this.element.getBoundingClientRect()
    const buttonBox = this.button.getBoundingClientRect()
    const size = this.cursor.offsetWidth
    this.cursor.style.left = `${buttonBox.left - mockBox.left + (buttonBox.width - size) / 2 - this.element.clientLeft}px`
    this.cursor.style.top = `${buttonBox.top - mockBox.top + (buttonBox.height - size) / 2 - this.element.clientTop}px`
    this.cursor.classList.add("is-shown")
    await this.clock.wait(800)
    this.cursor.classList.add("is-pressing")
    await this.clock.wait(150)

    this.stamp()
    this.cursor.classList.remove("is-pressing", "is-shown")
    await this.clock.wait(350)

    this.votedScore.textContent = this.votedScore.dataset.mockVotedScore
    this.votedScore.classList.add("is-bumped")
    this.votedRow.classList.add("is-flashing")
    await this.clock.wait(700)

    this.moveVotedRowUp({ animate: true })
    await this.clock.wait(700)
    this.rows.forEach((row) => row.classList.remove("is-moving"))
  }

  // The 賛 seal is printed, with a ring and sparks, as in the app.
  stamp() {
    this.button.classList.add("is-voted")
    const ring = document.createElement("span")
    ring.className = "mock__ring"
    const sparks = Array.from({ length: 8 }, (_, index) => {
      const spark = document.createElement("span")
      const angle = (index / 8) * 2 * Math.PI
      spark.className = "mock__spark"
      spark.style.setProperty("--dx", `${Math.round(Math.cos(angle) * 26)}px`)
      spark.style.setProperty("--dy", `${Math.round(Math.sin(angle) * 26)}px`)
      return spark
    })
    this.button.append(ring, ...sparks)
  }

  // Puts the voted problem above the one it now outscores, sliding the rows
  // from their old place to the new one (FLIP).
  moveVotedRowUp({ animate = false } = {}) {
    const rows = [...this.list.children]
    const before = new Map(rows.map((row) => [row, row.getBoundingClientRect().top]))
    const above = this.votedRow.previousElementSibling
    if (!above) return

    this.list.insertBefore(this.votedRow, above)
    this.updateRanks()
    if (!animate) return

    rows.forEach((row) => {
      const shift = before.get(row) - row.getBoundingClientRect().top
      row.classList.remove("is-moving")
      row.style.transform = `translateY(${shift}px)`
    })
    this.list.getBoundingClientRect()
    rows.forEach((row) => {
      row.classList.add("is-moving")
      row.style.transform = ""
    })
  }

  updateRanks() {
    [...this.list.children].forEach((row, index) => {
      row.querySelector("[data-mock-rank]").textContent = RANKS[index]
    })
  }

  // A new problem is published: the 受理 seal is stamped in a toast.
  async publish() {
    this.toast.classList.add("is-shown")
    await this.clock.wait(2600)
    this.toast.classList.replace("is-shown", "is-leaving")
    await this.clock.wait(350)
    this.toast.classList.remove("is-leaving")
  }
}

function playMock() {
  const element = document.querySelector("[data-mock]")
  if (!element) return

  const mock = new Mock(element)
  if (reducedMotion) {
    mock.showFinalState()
    return
  }
  if (!canObserve) {
    mock.play()
    return
  }

  let started = false
  new IntersectionObserver(([entry]) => {
    if (!entry.isIntersecting) {
      if (started) mock.pause()
    } else if (!started) {
      started = true
      mock.play()
    } else {
      mock.resume()
    }
  }).observe(element)
}

// ---------- Language switch ----------

// The masthead scrolls away with the page: once it is off screen, the switch
// floats in the top corner so the language can change from any section.
// Without this script, the switch stays in the masthead.
function floatLanguageSwitch() {
  const masthead = document.querySelector(".masthead")
  const languageSwitch = document.querySelector(".lang-switch")
  if (!masthead || !languageSwitch || !canObserve) return

  new IntersectionObserver(([entry]) => {
    languageSwitch.classList.toggle("is-floating", !entry.isIntersecting)
  }).observe(masthead)
}

// Both languages share their section ids: switching language opens the other
// page on the section being read. Without this script, the link opens the top
// of the other page.
function keepSectionOnLanguageSwitch() {
  const sections = [...document.querySelectorAll("main section[id]")]

  // The section whose top has passed the upper third of the screen.
  const currentSection = () => {
    const line = window.innerHeight / 3
    return sections.filter((section) => section.getBoundingClientRect().top <= line).pop()
  }

  document.querySelectorAll("[data-lang-switch]").forEach((link) => {
    link.addEventListener("click", () => {
      const section = currentSection()
      const url = new URL(link.href)
      url.hash = section ? section.id : ""
      link.href = url.href
    })
  })
}

revealSections()
playMock()
floatLanguageSwitch()
keepSectionOnLanguageSwitch()
