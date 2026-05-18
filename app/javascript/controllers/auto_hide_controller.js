import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { delay: { type: Number, default: 5000 } }

  connect() {
    this.timer = setTimeout(() => { this.element.hidden = true }, this.delayValue)
  }

  disconnect() {
    clearTimeout(this.timer)
  }
}
