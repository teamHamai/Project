import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["name", "unit"]

  defaultUnits = {
    "にんじん": "本",
    "牛乳": "mL",
    "卵": "個",
    "豚肉": "g",
    "牛肉": "g",
    "鶏肉": "g",
    "玉ねぎ": "個"
  }

  connect() {
    this.unitWasManual = false
    this.unitWasAutoFilled = false
    this.nameChanged()
  }

  nameChanged() {
    if (this.unitWasManual) return

    const defaultUnit = this.defaultUnits[this.nameTarget.value.trim()]

    if (defaultUnit) {
      if (this.unitTarget.value === "" || this.unitWasAutoFilled) {
        this.unitTarget.value = defaultUnit
        this.unitWasAutoFilled = true
      }
    } else if (this.unitWasAutoFilled) {
      this.unitTarget.value = ""
      this.unitWasAutoFilled = false
    }
  }

  unitChanged() {
    this.unitWasManual = true
    this.unitWasAutoFilled = false
  }
}
