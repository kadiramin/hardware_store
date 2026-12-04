import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "list",
    "template",
    "row",
    "currency",
    "paymentType",
    "creditFields",
    "product",
    "quantity",
    "price",
    "lineTotal",
    "discount",
    "tax",
    "subtotal",
    "discountDisplay",
    "taxDisplay",
    "total"
  ]

  static values = {
    nextIndex: Number
  }

  connect() {
    this.nextIndexValue = this.nextIndexValue || 1
    this.togglePaymentType()
    this.recalculate()
  }

  add() {
    const html = this.templateTarget.innerHTML.replace(
      /NEW_ITEM/g,
      this.nextIndexValue
    )

    this.listTarget.insertAdjacentHTML("beforeend", html)
    this.nextIndexValue++
    this.recalculate()
  }

  remove(event) {
    const row = event.currentTarget.closest(
      "[data-order-form-target='row']"
    )

    if (!row) return

    if (row.dataset.persisted === "true") {
      const destroy = row.querySelector(
        "[data-order-form-target='destroy']"
      )

      if (destroy) destroy.value = "1"

      row.classList.add("hidden")
    } else {
      row.remove()
    }

    this.recalculate()
  }

  updatePrice(event) {
    this.applyPrice(event.target)
    this.recalculate()
  }

  currencyChanged() {
    this.rowTargets.forEach((row) => {
      const select = row.querySelector(
        "[data-order-form-target='product']"
      )

      if (select && select.value) this.applyPrice(select)
    })

    this.recalculate()
  }

  applyPrice(select) {
    const row = select.closest("[data-order-form-target='row']")
    if (!row) return

    const priceInput = row.querySelector(
      "[data-order-form-target='price']"
    )

    if (!priceInput) return

    let prices = {}

    try {
      prices = JSON.parse(
        select.selectedOptions[0]?.dataset.prices || "{}"
      )
    } catch (_error) {
      prices = {}
    }

    const currency = this.currencyTarget.value

    if (prices[currency] !== undefined) {
      priceInput.value = Number(prices[currency]).toFixed(2)
    }
  }

  togglePaymentType() {
    if (!this.hasPaymentTypeTarget || !this.hasCreditFieldsTarget) return

    const isCredit = this.paymentTypeTarget.value === "credit"
    this.creditFieldsTarget.classList.toggle("hidden", !isCredit)
  }

  recalculate() {
    let subtotal = 0

    this.rowTargets.forEach((row) => {
      if (row.classList.contains("hidden")) return

      const quantity = this.numberFrom(
        row.querySelector("[data-order-form-target='quantity']")
      )

      const price = this.numberFrom(
        row.querySelector("[data-order-form-target='price']")
      )

      const lineTotal = quantity * price

      const lineTotalTarget = row.querySelector(
        "[data-order-form-target='lineTotal']"
      )

      if (lineTotalTarget) {
        lineTotalTarget.textContent = this.format(lineTotal)
      }

      subtotal += lineTotal
    })

    const discount = this.numberFrom(this.discountTarget)
    const tax = this.numberFrom(this.taxTarget)
    const total = Math.max(subtotal - discount + tax, 0)

    this.setText("subtotal", subtotal)
    this.setText("discountDisplay", discount)
    this.setText("taxDisplay", tax)
    this.setText("total", total)
  }

  numberFrom(element) {
    if (!element) return 0

    const value = Number.parseFloat(element.value)
    return Number.isFinite(value) ? value : 0
  }

  setText(targetName, value) {
    const target = this[`${targetName}Target`]
    if (target) target.textContent = this.format(value)
  }

  format(value) {
    return value.toLocaleString(undefined, {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    })
  }
}
