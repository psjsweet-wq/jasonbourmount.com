import { Controller } from "@hotwired/stimulus"

/**
 * Scroll Animation Controller
 * Observes elements and applies fade-in-up animation when they enter the viewport.
 * Targets: item (elements to animate)
 * Values: threshold (Number, default: 0.1)
 */
export default class extends Controller {
  static targets = ["item"]
  static values = { threshold: { type: Number, default: 0.1 } }

  connect() {
    this.observer = new IntersectionObserver(
      entries => this.#handleIntersect(entries),
      { threshold: this.thresholdValue }
    )
    this.itemTargets.forEach(el => this.observer.observe(el))
  }

  disconnect() {
    this.observer?.disconnect()
  }

  itemTargetConnected(element) {
    element.classList.add("opacity-0", "translate-y-4", "transition-all", "duration-700", "ease-out")
    this.observer?.observe(element)
  }

  #handleIntersect(entries) {
    entries.forEach(entry => {
      if (entry.isIntersecting) {
        entry.target.classList.remove("opacity-0", "translate-y-4")
        entry.target.classList.add("opacity-100", "translate-y-0")
        this.observer.unobserve(entry.target)
      }
    })
  }
}
