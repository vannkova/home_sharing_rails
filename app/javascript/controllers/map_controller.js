import { Controller } from "@hotwired/stimulus"
import L from "leaflet"

export default class extends Controller {
  static values = { properties: Array }

  connect() {
    // Fix default marker icon paths so Leaflet finds them when bundled.
    delete L.Icon.Default.prototype._getIconUrl
    L.Icon.Default.mergeOptions({
      iconRetinaUrl: "/leaflet/marker-icon-2x.png",
      iconUrl: "/leaflet/marker-icon.png",
      shadowUrl: "/leaflet/marker-shadow.png"
    })

    this.map = L.map(this.element).setView([39.5, -98.35], 4)
    L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
      attribution: "© OpenStreetMap"
    }).addTo(this.map)

    this.propertiesValue.forEach(p => {
      L.marker([p.lat, p.lng])
        .addTo(this.map)
        .bindPopup(`<strong>${p.name}</strong><br>${p.location}<br><a href="${p.url}">View</a>`)
    })
  }
}
