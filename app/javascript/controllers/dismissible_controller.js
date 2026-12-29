import { Controller } from "@hotwired/stimulus"

// A message with a close button.
export default class extends Controller {
  dismiss() {
    this.element.remove()
  }
}
