import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab", "panel"]

  select(event) {
    const role = event.currentTarget.dataset.role
    this.tabTargets.forEach(t => t.classList.toggle("active", t.dataset.role === role))
    this.panelTargets.forEach(p => p.classList.toggle("hidden", p.dataset.role !== role))
  }
}
