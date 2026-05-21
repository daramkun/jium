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

  block(event) {
    event.preventDefault()
    this.editorTarget.focus()
    document.execCommand("formatBlock", false, event.params.name)
    this.sync()
  }

  separator(event) {
    event.preventDefault()
    this.editorTarget.focus()
    document.execCommand("insertHTML", false, "<hr><p><br></p>")
    this.sync()
  }

  sync() {
    this.inputTarget.value = this.editorTarget.innerHTML
  }
}
