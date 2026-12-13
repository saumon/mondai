import { Controller } from "@hotwired/stimulus"

// Hides a confirmation message after a few seconds. Error messages
// (persist) stay until the next page. Hovering pauses the countdown.
export default class extends Controller {
  static values = { delay: { type: Number, default: 4000 }, persist: Boolean }

  connect() {
    this.resume()
  }

  disconnect() {
    this.pause()
  }

  pause() {
    clearTimeout(this.timer)
  }

  resume() {
    if (this.persistValue) return

    this.pause()
    this.timer = setTimeout(() => this.dismiss(), this.delayValue)
  }

  dismiss() {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
      this.element.remove()
      return
    }

    this.element.addEventListener("animationend", () => this.element.remove(), { once: true })
    this.element.classList.add("toast--leaving")
  }
}
