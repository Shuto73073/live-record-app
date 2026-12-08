import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="nested-form"
export default class extends Controller {
  static targets = [ "list", "template" ]

  add() {
    const html = this.templateTarget.innerHTML.replace(/NEW_RECORD/g, Date.now())
    this.listTarget.insertAdjacentHTML("beforeend", html)
  }

  remove(event) {
    const field = event.target.closest(".nested-fields")
    field.querySelector("input[name*='_destroy']").value = "1"
    field.classList.add("hidden")
  }
}
