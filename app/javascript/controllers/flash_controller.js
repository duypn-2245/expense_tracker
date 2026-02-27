// T-072: Flash controller — auto-dismiss flash messages after 3s
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.timeout = setTimeout(() => this.dismiss(), 3000)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }

  dismiss() {
    this.element.style.transition = "opacity 0.5s ease"
    this.element.style.opacity = "0"
    setTimeout(() => this.element.remove(), 500)
  }
}
