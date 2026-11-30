import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["list", "template", "row"]

  static values = {
    nextIndex: Number
  }

  add() {
    const html = this.templateTarget.innerHTML.replace(
      /NEW_UNIT_INDEX/g,
      this.nextIndexValue
    )

    this.listTarget.insertAdjacentHTML("beforeend", html)

    this.nextIndexValue++
  }

  remove(event) {
    const row = event.currentTarget.closest("[data-product-units-target='row']")

    row.remove()

    if (!this.baseInputTargets.some(input => input.value === "1")) {
      const firstRow = this.rowTargets[0]

      if (firstRow) {
        const radio = firstRow.querySelector(
          "[data-base-radio]"
        )

        if (radio) {
          radio.checked = true
          this.updateBaseUnits()
        }
      }
    }
  }

  selectBase() {
    this.updateBaseUnits()
  }

  updateBaseUnits() {
    this.rowTargets.forEach(row => {
      const radio = row.querySelector("[data-base-radio]")
      const hidden = row.querySelector("[data-base-input]")
      const factor = row.querySelector("[data-conversion-factor]")

      const isBase = radio.checked

      hidden.value = isBase ? "1" : "0"

      factor.readOnly = isBase
      factor.min = isBase ? "1" : "0.000001"

      if (isBase) {
        factor.value = "1"
      }
    })
  }

  get baseInputTargets() {
    return this.rowTargets.map(row =>
      row.querySelector("[data-base-input]")
    )
  }
}
