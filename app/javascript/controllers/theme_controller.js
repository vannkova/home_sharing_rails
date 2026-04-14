import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  toggle() {
    const html = document.documentElement
    const next = html.dataset.theme === "luxury" ? "modern" : "luxury"
    html.dataset.theme = next
    document.cookie = `theme=${next}; path=/; max-age=31536000; SameSite=Lax`
  }
}
