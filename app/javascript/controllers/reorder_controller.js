import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["item"]
  static values = {
    confirmMessage: { type: String, default: "순서를 변경할까요?" }
  }

  dragstart(event) {
    event.stopPropagation()
    this.draggedItem = event.currentTarget
    event.dataTransfer.effectAllowed = "move"
    event.currentTarget.classList.add("is-dragging")
  }

  dragend(event) {
    event.stopPropagation()
    event.currentTarget.classList.remove("is-dragging")
    this.draggedItem = null
  }

  dragover(event) {
    event.preventDefault()
    event.stopPropagation()
    event.dataTransfer.dropEffect = "move"
  }

  drop(event) {
    event.preventDefault()
    event.stopPropagation()
    const targetItem = event.currentTarget
    if (!this.draggedItem || this.draggedItem === targetItem) return

    const positionInput = this.draggedItem.querySelector("[data-reorder-target='position']")
    const form = this.draggedItem.querySelector("[data-reorder-target='form']")
    if (!positionInput || !form) return

    positionInput.value = targetItem.dataset.reorderPosition
    if (window.confirm(this.confirmMessageValue)) form.requestSubmit()
  }
}
