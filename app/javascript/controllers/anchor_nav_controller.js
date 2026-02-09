import { Controller } from "@hotwired/stimulus"

/**
 * Anchor Nav Controller
 * Tracks scroll position and highlights the active anchor link.
 * Supports smooth scrolling to sections with offset for sticky header + nav.
 * Targets: link, section
 * Values: offset (Number, default: 120)
 */
export default class extends Controller {
  static targets = ["link", "section"]
  static values = { offset: { type: Number, default: 120 } }

  connect() {
    this.observer = new IntersectionObserver(
      entries => this.#handleIntersect(entries),
      { rootMargin: `-${this.offsetValue}px 0px -50% 0px` }
    )
    this.sectionTargets.forEach(s => this.observer.observe(s))
  }

  disconnect() {
    this.observer?.disconnect()
  }

  scrollTo(event) {
    event.preventDefault()
    const id = event.currentTarget.getAttribute("href").slice(1)
    const el = document.getElementById(id)
    if (el) {
      const top = el.offsetTop - this.offsetValue
      window.scrollTo({ top, behavior: "smooth" })
    }
  }

  #handleIntersect(entries) {
    entries.forEach(entry => {
      if (entry.isIntersecting) {
        this.linkTargets.forEach(link => {
          const active = link.getAttribute("href") === `#${entry.target.id}`
          link.classList.toggle("border-b-2", active)
          link.classList.toggle("border-ice-blue", active)
          link.classList.toggle("text-ice-blue", active)
          link.classList.toggle("text-gray-500", !active)
        })
      }
    })
  }
}
