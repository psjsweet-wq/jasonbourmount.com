import { Controller } from "@hotwired/stimulus"

/**
 * Counter Controller
 * Counts up from 0 to a target number when the element enters the viewport.
 * Uses requestAnimationFrame for smooth animation.
 * Values: target (Number), suffix (String), duration (Number, ms)
 */
export default class extends Controller {
  static values = {
    target: { type: Number, default: 0 },
    suffix: { type: String, default: "" },
    duration: { type: Number, default: 2000 }
  }

  connect() {
    this.hasAnimated = false
    this.observer = new IntersectionObserver(
      entries => this.#handleIntersect(entries),
      { threshold: 0.3 }
    )
    this.observer.observe(this.element)
  }

  disconnect() {
    this.observer?.disconnect()
  }

  #handleIntersect(entries) {
    entries.forEach(entry => {
      if (entry.isIntersecting && !this.hasAnimated) {
        this.hasAnimated = true
        this.#animate()
        this.observer.unobserve(this.element)
      }
    })
  }

  #animate() {
    const target = this.targetValue
    const duration = this.durationValue
    const suffix = this.suffixValue
    const startTime = performance.now()

    const step = (currentTime) => {
      const elapsed = currentTime - startTime
      const progress = Math.min(elapsed / duration, 1)
      const eased = 1 - Math.pow(1 - progress, 3)
      const current = Math.round(eased * target)

      this.element.textContent = this.#formatNumber(current) + suffix

      if (progress < 1) {
        requestAnimationFrame(step)
      }
    }

    requestAnimationFrame(step)
  }

  #formatNumber(num) {
    return num.toLocaleString()
  }
}
