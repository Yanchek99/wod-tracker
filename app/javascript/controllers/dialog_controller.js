import { Controller } from "@hotwired/stimulus"

// Opens a native <dialog>, which itself handles Escape and keeps focus inside. A click beside its panel closes it.
export default class extends Controller {
  static targets = ["dialog"]

  connect() {
    this.close = this.close.bind(this)
    document.addEventListener("turbo:before-cache", this.close)
  }

  disconnect() {
    document.removeEventListener("turbo:before-cache", this.close)
    this.unlockScroll()
  }

  open({ currentTarget }) {
    this.opener = currentTarget
    this.lockScroll()
    this.dialogTarget.showModal()
    this.dialogTarget.focus() // or the browser highlights the first button
  }

  close() {
    this.dialogTarget.close()
    this.unlockScroll()
  }

  // The dialog's own close event, which Escape sends too.
  closed() {
    this.unlockScroll()
    this.opener?.focus()
  }

  // Remembered so that dragging a text selection out of the panel doesn't count as a click beside it.
  press({ target }) {
    this.pressed = target
  }

  closeOnBackdrop({ target }) {
    if (target === this.dialogTarget && this.pressed === this.dialogTarget) this.close()
  }

  // The padding stands in for the page's scrollbar, so nothing shifts when it goes.
  lockScroll() {
    const scrollbar = window.innerWidth - document.documentElement.clientWidth
    document.body.style.overflow = "hidden"
    if (scrollbar > 0) document.body.style.paddingRight = `${scrollbar}px`
  }

  unlockScroll() {
    document.body.style.overflow = ""
    document.body.style.paddingRight = ""
  }
}
