import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["row", "quantity", "lineTotal", "total"]
  static values = { currency: String }

  connect() {
    this.recalculate()
  }

  recalculate() {
    let total = 0

    this.rowTargets.forEach((row) => {
      const input = row.querySelector("[data-return-form-target='quantity']")
      const output = row.querySelector("[data-return-form-target='lineTotal']")
      const unitPrice = Number.parseFloat(row.dataset.unitPrice || "0")
      const quantity = Math.max(Number.parseFloat(input?.value || "0"), 0)
      const lineTotal = quantity * unitPrice

      total += lineTotal
      if (output) output.textContent = this.format(lineTotal)
    })

    if (this.hasTotalTarget) this.totalTarget.textContent = this.format(total)
  }

  format(amount) {
    return `${amount.toLocaleString(undefined, {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    })} ${this.currencyValue}`
  }
}
