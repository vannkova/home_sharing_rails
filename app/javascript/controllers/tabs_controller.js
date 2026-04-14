import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab", "panel"]

  select(event) {
    const tab = event.currentTarget.dataset.tab
    this.tabTargets.forEach(t => t.classList.toggle("active", t.dataset.tab === tab))
    this.panelTargets.forEach(p => p.classList.toggle("hidden", p.dataset.tab !== tab))
  }
}
