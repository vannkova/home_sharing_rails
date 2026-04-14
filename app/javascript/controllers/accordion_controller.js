import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["item", "panel", "icon"]

  toggle(event) {
    const button = event.currentTarget
    const index = button.dataset.index
    this.panelTargets.forEach(p => {
      if (p.dataset.index === index) {
        p.classList.toggle("hidden")
      } else {
        p.classList.add("hidden")
      }
    })
    this.iconTargets.forEach(icon => {
      if (icon.dataset.index === index) {
        icon.classList.toggle("rotate-180")
      } else {
        icon.classList.remove("rotate-180")
      }
    })
  }
}
