import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { booked: Array }

  connect() {
    const today = new Date()
    const year = today.getFullYear()
    const month = today.getMonth()
    const first = new Date(year, month, 1)
    const daysInMonth = new Date(year, month + 1, 0).getDate()
    const isBooked = (d) => this.bookedValue.some(r => {
      const from = new Date(r.from), to = new Date(r.to)
      return d >= from && d < to
    })

    const grid = document.createElement("div")
    grid.className = "grid grid-cols-7 gap-1 text-center text-sm"
    for (let i = 0; i < first.getDay(); i++) grid.appendChild(document.createElement("div"))
    for (let d = 1; d <= daysInMonth; d++) {
      const cell = document.createElement("div")
      const date = new Date(year, month, d)
      cell.textContent = d
      cell.className = "rounded p-1 " + (isBooked(date) ? "bg-red-200 line-through" : "")
      grid.appendChild(cell)
    }
    this.element.appendChild(grid)
  }
}
