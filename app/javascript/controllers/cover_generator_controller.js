import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["titleInput", "backgroundInput", "positionInput", "fontInput", "preview", "previewTitle"]

  connect() {
    this.refresh()
  }

  refresh() {
    const backgroundOption = this.backgroundInputTarget.selectedOptions[0]
    const fontOption = this.fontInputTarget.selectedOptions[0]
    const position = this.positionInputTarget.value

    this.previewTarget.style.background = backgroundOption.dataset.preview
    this.previewTarget.style.color = backgroundOption.dataset.color
    this.previewTitleTarget.textContent = this.titleInputTarget.value.trim() || "Untitled"
    this.previewTitleTarget.style.fontFamily = fontOption.dataset.family
    this.previewTitleTarget.dataset.position = position
  }
}
