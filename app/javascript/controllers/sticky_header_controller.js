import { Controller } from "@hotwired/stimulus"

/**
 * Sticky Header Controller
 * Toggles header background, logo filter, nav link colors, language toggle,
 * and hamburger icon color based on scroll position.
 *
 * Targets: header, logo, navLink, langLink, langDivider, hamburger
 * Values: threshold (Number, default: 50)
 */
export default class extends Controller {
  static targets = ["header", "logoWhite", "logoDark", "navLink", "langLink", "langDivider", "hamburger", "scrim"]
  static values = { threshold: { type: Number, default: 50 } }

  connect() {
    this.boundScroll = this.#onScroll.bind(this)
    window.addEventListener("scroll", this.boundScroll, { passive: true })
    // Run immediately + after frame to handle Turbo cache restore timing
    this.#onScroll()
    requestAnimationFrame(() => this.#onScroll())

    // Re-evaluate on Turbo navigation events
    document.addEventListener("turbo:render", this.boundScroll)
    document.addEventListener("turbo:load", this.boundScroll)
  }

  disconnect() {
    window.removeEventListener("scroll", this.boundScroll)
    document.removeEventListener("turbo:render", this.boundScroll)
    document.removeEventListener("turbo:load", this.boundScroll)
  }

  #onScroll() {
    const scrolled = window.scrollY > this.thresholdValue

    // Header background
    this.headerTarget.classList.toggle("bg-white", scrolled)
    this.headerTarget.classList.toggle("shadow-md", scrolled)
    this.headerTarget.classList.toggle("bg-transparent", !scrolled)

    // Logo: swap white/dark logo images based on scroll state
    if (this.hasLogoWhiteTarget) {
      this.logoWhiteTarget.classList.toggle("opacity-0", scrolled)
    }
    if (this.hasLogoDarkTarget) {
      this.logoDarkTarget.classList.toggle("opacity-0", !scrolled)
    }

    // Desktop nav links: white on transparent, gray-700 on scrolled
    this.navLinkTargets.forEach(link => {
      link.classList.toggle("text-white/80", !scrolled)
      link.classList.toggle("hover:text-white", !scrolled)
      link.classList.toggle("text-gray-700", scrolled)
      link.classList.toggle("hover:text-ice-blue", scrolled)
    })

    // Language toggle links
    this.langLinkTargets.forEach(link => {
      const isActive = link.dataset.activeLocale === "true"
      if (isActive) {
        link.classList.toggle("text-white", !scrolled)
        link.classList.toggle("text-ice-blue", scrolled)
      } else {
        link.classList.toggle("text-white/50", !scrolled)
        link.classList.toggle("text-gray-500", scrolled)
      }
    })

    // Language divider
    if (this.hasLangDividerTarget) {
      this.langDividerTarget.classList.toggle("text-white/30", !scrolled)
      this.langDividerTarget.classList.toggle("text-gray-300", scrolled)
    }

    // Mobile hamburger
    if (this.hasHamburgerTarget) {
      this.hamburgerTarget.classList.toggle("text-white", !scrolled)
      this.hamburgerTarget.classList.toggle("text-navy", scrolled)
    }

    // Gradient scrim — visible when transparent, hidden when scrolled (white bg takes over)
    if (this.hasScrimTarget) {
      this.scrimTarget.classList.toggle("opacity-0", scrolled)
    }
  }
}
