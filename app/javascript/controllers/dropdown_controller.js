import { Controller } from "@hotwired/stimulus"

// A button that opens a menu of links. The arrow keys move through the links; Escape, tabbing out or a click
// anywhere else closes it.
export default class extends Controller {
  static targets = ["button", "menu"]

  connect() {
    this.close = this.close.bind(this)
    this.closeOnClick = this.closeOnClick.bind(this)
    document.addEventListener("click", this.closeOnClick)
    document.addEventListener("turbo:before-cache", this.close)
  }

  disconnect() {
    document.removeEventListener("click", this.closeOnClick)
    document.removeEventListener("turbo:before-cache", this.close)
  }

  toggle() {
    this.buttonTarget.focus() // Safari doesn't focus a clicked button, and the menu's keys need focus inside it
    this.set(this.menuTarget.hidden)
  }

  close() {
    this.set(false)
  }

  closeOnClick({ target }) {
    if (!this.buttonTarget.contains(target)) this.close()
  }

  closeOnTabOut({ relatedTarget }) {
    if (relatedTarget && !this.element.contains(relatedTarget)) this.close()
  }

  closeOnEscape() {
    if (this.menuTarget.hidden) return

    this.close()
    this.buttonTarget.focus()
  }

  next(event) {
    this.moveFocus(event, (index) => index + 1)
  }

  previous(event) {
    this.moveFocus(event, (index, last) => (index === -1 ? last : index - 1))
  }

  moveFocus(event, step) {
    event.preventDefault()
    this.set(true)

    const links = Array.from(this.menuTarget.querySelectorAll("a"))
    const last = links.length - 1
    const index = step(links.indexOf(document.activeElement), last)
    links[Math.min(Math.max(index, 0), last)].focus()
  }

  set(open) {
    this.menuTarget.hidden = !open
    this.buttonTarget.setAttribute("aria-expanded", String(open))
  }
}
