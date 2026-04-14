import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["homeowner", "guest"]

  update(event) {
    const role = event.currentTarget.value
    this.homeownerTarget.value = role === "homeowner" ? "1" : "0"
    this.guestTarget.value     = role === "guest"     ? "1" : "0"
  }
}
