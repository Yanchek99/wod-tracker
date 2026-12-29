import { Controller } from "@hotwired/stimulus"

const GAP = 6 // px between the element and its tooltip, which the arrow fills
let count = 0

// Shows a short text beside the element while it is hovered or focused, on the first side it fits:
// above, right, below, left.
export default class extends Controller {
  static values = { text: String }

  connect() {
    this.hide = this.hide.bind(this)
    document.addEventListener("turbo:before-cache", this.hide)
  }

  disconnect() {
    document.removeEventListener("turbo:before-cache", this.hide)
    this.hide()
  }

  show() {
    if (this.tip) return

    this.tip = document.createElement("div")
    this.tip.id = `tooltip-${count += 1}`
    this.tip.className = "tooltip"
    this.tip.role = "tooltip"
    this.tip.textContent = this.textValue
    document.body.append(this.tip)
    this.element.setAttribute("aria-describedby", this.tip.id)
    this.place()
  }

  // One of hover and focus ending leaves the tooltip up while the other lasts.
  leave({ type }) {
    const stillActive = type === "mouseleave" ? this.element === document.activeElement : this.element.matches(":hover")
    if (!stillActive) this.hide()
  }

  hide() {
    this.tip?.remove()
    this.tip = null
    this.element.removeAttribute("aria-describedby")
  }

  place() {
    const anchor = this.element.getBoundingClientRect()
    const { width, height } = this.tip.getBoundingClientRect()
    const { clientWidth, clientHeight } = document.documentElement
    const centerX = anchor.left + anchor.width / 2
    const centerY = anchor.top + anchor.height / 2
    const spots = {
      above: [centerX - width / 2, anchor.top - height - GAP],
      right: [anchor.right + GAP, centerY - height / 2],
      below: [centerX - width / 2, anchor.bottom + GAP],
      left: [anchor.left - width - GAP, centerY - height / 2]
    }
    const fits = ([x, y]) => x >= 0 && y >= 0 && x + width <= clientWidth && y + height <= clientHeight
    const side = Object.keys(spots).find((name) => fits(spots[name])) || (spots.above[1] >= 0 ? "above" : "below")
    const left = Math.max(0, Math.min(spots[side][0], clientWidth - width))
    const top = spots[side][1]

    this.tip.dataset.side = side
    this.tip.style.width = `${width}px`
    this.tip.style.left = `${left + window.scrollX}px`
    this.tip.style.top = `${top + window.scrollY}px`
    this.tip.style.setProperty("--tooltip-arrow", `${centerX - left}px`)
  }
}
