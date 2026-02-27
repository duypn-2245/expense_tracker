// T-028: Confirm delete controller — custom modal instead of native confirm()
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { message: String }

  connect() {
    this.element.addEventListener("submit", this.#handleSubmit.bind(this))
  }

  disconnect() {
    this.element.removeEventListener("submit", this.#handleSubmit.bind(this))
  }

  #handleSubmit(event) {
    const message = this.messageValue || "Bạn có chắc muốn xóa?"
    if (!window.confirm(message)) {
      event.preventDefault()
      event.stopPropagation()
    }
  }
}
