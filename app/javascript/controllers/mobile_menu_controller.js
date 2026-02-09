import { Controller } from "@hotwired/stimulus"

/**
 * Mobile Menu Controller
 * Toggles mobile navigation panel with accessibility support.
 * Targets: menu, trigger
 * Values: open (Boolean, default: false)
 */
export default class extends Controller {
  static targets = ["menu", "trigger"]
  static values = { open: { type: Boolean, default: false } }

  toggle() {
    this.openValue = !this.openValue
  }

  openValueChanged(isOpen) {
    this.menuTarget.classList.toggle("hidden", !isOpen)
    this.triggerTarget.setAttribute("aria-expanded", isOpen.toString())
    document.body.classList.toggle("overflow-hidden", isOpen)
  }

  disconnect() {
    document.body.classList.remove("overflow-hidden")
  }
}
