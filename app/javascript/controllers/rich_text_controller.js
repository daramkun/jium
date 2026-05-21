import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["editor", "input"]

  connect() {
    this.sync()
  }

  format(event) {
    event.preventDefault()
    this.editorTarget.focus()
    document.execCommand(event.params.command, false, null)
    this.sync()
  }

  sync() {
    this.inputTarget.value = this.editorTarget.innerHTML
  }
}
