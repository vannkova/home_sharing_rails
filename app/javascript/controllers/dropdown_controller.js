import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu"]

  connect() {
    this.close = this.close.bind(this)
  }

  toggle(event) {
    event.stopPropagation()
    const open = !this.menuTarget.classList.contains("hidden")
    if (open) {
      this.close()
    } else {
      this.menuTarget.classList.remove("hidden")
      document.addEventListener("click", this.close)
    }
  }

  close() {
    this.menuTarget.classList.add("hidden")
    document.removeEventListener("click", this.close)
  }
}
