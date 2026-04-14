import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab", "email"]
  static values = { homeownerEmail: String, guestEmail: String }

  select(event) {
    const role = event.currentTarget.dataset.role
    this.tabTargets.forEach(t => t.classList.toggle("active", t.dataset.role === role))
    if (this.hasEmailTarget) {
      this.emailTarget.value = role === "homeowner" ? this.homeownerEmailValue : this.guestEmailValue
    }
  }
}
