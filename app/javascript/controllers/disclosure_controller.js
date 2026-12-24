import { Controller } from "@hotwired/stimulus"

// A button that slides the element named by its aria-controls open and shut.
export default class extends Controller {
  toggle({ currentTarget: button }) {
    const panel = document.getElementById(button.getAttribute("aria-controls"))
    const open = button.getAttribute("aria-expanded") !== "true"

    button.setAttribute("aria-expanded", String(open))
    panel.getAnimations().forEach((animation) => animation.cancel())
    panel.hidden = false

    const closed = { height: "0", overflow: "hidden" }
    const opened = { height: `${panel.scrollHeight}px`, overflow: "hidden" }
    const animation = panel.animate(open ? [closed, opened] : [opened, closed], { duration: this.duration, easing: "ease" })
    animation.onfinish = () => { panel.hidden = !open }
  }

  get duration() {
    return window.matchMedia("(prefers-reduced-motion: reduce)").matches ? 0 : 350
  }
}
