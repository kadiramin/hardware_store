import { Controller } from "@hotwired/stimulus"

const DESKTOP_QUERY = "(min-width: 1024px)"
const STORAGE_KEY = "hardware-store:sidebar-collapsed"

export default class extends Controller {
  static targets = ["toggle", "backdrop"]

  connect() {
    this.desktop = window.matchMedia(DESKTOP_QUERY)
    this.handleKeydown = this.handleKeydown.bind(this)
    this.handleViewportChange = this.handleViewportChange.bind(this)

    document.addEventListener("keydown", this.handleKeydown)
    this.desktop.addEventListener("change", this.handleViewportChange)

    if (this.desktop.matches) {
      this.setCollapsed(this.storedCollapsed(), { persist: false })
    } else {
      this.closeDrawer()
    }
  }

  disconnect() {
    document.removeEventListener("keydown", this.handleKeydown)
    this.desktop.removeEventListener("change", this.handleViewportChange)
  }

  toggle(event) {
    event?.preventDefault()

    if (this.desktop.matches) {
      this.setCollapsed(!this.element.classList.contains("sidebar-collapsed"))
    } else {
      this.element.classList.toggle("sidebar-open")
      this.syncAria()
    }
  }

  close(event) {
    event?.preventDefault()
    this.closeDrawer()
  }

  handleKeydown(event) {
    const isToggleShortcut =
      (event.ctrlKey || event.metaKey) &&
      !event.altKey &&
      !event.shiftKey &&
      event.key.toLowerCase() === "b"

    if (isToggleShortcut) {
      event.preventDefault()
      this.toggle()
      return
    }

    if (event.key === "Escape") {
      this.closeDrawer()
    }
  }

  handleViewportChange() {
    this.closeDrawer()

    if (this.desktop.matches) {
      this.setCollapsed(this.storedCollapsed(), { persist: false })
    }
  }

  setCollapsed(collapsed, { persist = true } = {}) {
    this.element.classList.toggle("sidebar-collapsed", collapsed)
    if (persist) this.persistCollapsed(collapsed)
    this.syncAria()
  }

  closeDrawer() {
    this.element.classList.remove("sidebar-open")
    this.syncAria()
  }

  syncAria() {
    const expanded = this.desktop.matches
      ? !this.element.classList.contains("sidebar-collapsed")
      : this.element.classList.contains("sidebar-open")

    this.toggleTargets.forEach((toggle) => {
      toggle.setAttribute("aria-expanded", expanded.toString())
    })
  }

  storedCollapsed() {
    try {
      return localStorage.getItem(STORAGE_KEY) === "true"
    } catch {
      return false
    }
  }

  persistCollapsed(collapsed) {
    try {
      localStorage.setItem(STORAGE_KEY, collapsed.toString())
    } catch {
      // Storage may be unavailable in private browsing; the toggle still works.
    }
  }
}
