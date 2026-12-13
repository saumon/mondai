import { Controller } from "@hotwired/stimulus"

// Counts a score up from 0 to its value when the page is first shown.
// The value stays in the HTML: without JavaScript, or with reduced motion,
// or after a vote (animate = false), it is shown as is.
export default class extends Controller {
  static values = { animate: Boolean, duration: { type: Number, default: 1100 } }

  connect() {
    // Remember the real value: a page restored from Turbo's cache may have
    // been saved in the middle of the count.
    this.element.dataset.countUpTo ??= this.element.textContent.trim()
    const target = parseInt(this.element.dataset.countUpTo, 10)
    const reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches
    if (!this.animateValue || reduced || Number.isNaN(target) || target === 0) return

    this.target = target
    this.start = performance.now()
    this.element.textContent = "0"
    this.frame = requestAnimationFrame((now) => this.step(now))
  }

  disconnect() {
    cancelAnimationFrame(this.frame)
    if (this.target !== undefined) this.element.textContent = String(this.target)
  }

  step(now) {
    const progress = Math.min((now - this.start) / this.durationValue, 1)
    const eased = 1 - Math.pow(1 - progress, 3)
    this.element.textContent = String(Math.round(this.target * eased))

    if (progress < 1) this.frame = requestAnimationFrame((time) => this.step(time))
  }
}
