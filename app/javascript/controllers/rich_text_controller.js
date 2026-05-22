import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["editor", "input", "status"]
  static values = { uploadUrl: String }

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

  paste(event) {
    const files = this.imageFilesFromTransfer(event.clipboardData)
    if (files.length === 0) return

    event.preventDefault()
    this.uploadImages(files)
  }

  dragover(event) {
    if (this.imageFilesFromTransfer(event.dataTransfer).length === 0) return

    event.preventDefault()
  }

  drop(event) {
    const files = this.imageFilesFromTransfer(event.dataTransfer)
    if (files.length === 0) return

    event.preventDefault()
    this.moveCaretToPoint(event.clientX, event.clientY)
    this.uploadImages(files)
  }

  sync() {
    this.inputTarget.value = this.editorTarget.innerHTML
  }

  async uploadImages(files) {
    if (!this.hasUploadUrlValue) return

    this.setStatus("이미지를 업로드하는 중입니다.")
    let range = this.currentRange()

    try {
      for (const file of files) {
        const attachment = await this.uploadImage(file)
        this.restoreRange(range)
        this.insertImage(attachment)
        range = this.currentRange()
      }
      this.sync()
      this.setStatus("이미지를 삽입했습니다.")
    } catch (error) {
      this.setStatus(error.message || "이미지 업로드에 실패했습니다.")
    }
  }

  async uploadImage(file) {
    const formData = new FormData()
    formData.append("image", file)

    const response = await fetch(this.uploadUrlValue, {
      method: "POST",
      headers: {
        "Accept": "application/json",
        "X-CSRF-Token": this.csrfToken()
      },
      body: formData,
      credentials: "same-origin"
    })
    const payload = await response.json()

    if (!response.ok) throw new Error(payload.error || "이미지 업로드에 실패했습니다.")

    return payload
  }

  insertImage(attachment) {
    const html = [
      `<figure data-image-attachment-id="${this.escapeAttribute(attachment.id)}" contenteditable="false">`,
      `<img src="${this.escapeAttribute(attachment.url)}" alt="${this.escapeAttribute(attachment.filename || "")}">`,
      "</figure>",
      "<p><br></p>"
    ].join("")

    this.editorTarget.focus()
    document.execCommand("insertHTML", false, html)
  }

  imageFilesFromTransfer(transfer) {
    if (!transfer) return []

    const files = Array.from(transfer.files || [])
    if (files.length > 0) return files.filter((file) => file.type.startsWith("image/"))

    return Array.from(transfer.items || [])
      .filter((item) => item.kind === "file" && item.type.startsWith("image/"))
      .map((item) => item.getAsFile())
      .filter(Boolean)
  }

  currentRange() {
    const selection = window.getSelection()
    if (!selection || selection.rangeCount === 0) return null

    return selection.getRangeAt(0).cloneRange()
  }

  restoreRange(range) {
    if (!range) {
      this.editorTarget.focus()
      return
    }

    const selection = window.getSelection()
    selection.removeAllRanges()
    selection.addRange(range)
  }

  moveCaretToPoint(x, y) {
    const range = document.caretRangeFromPoint?.(x, y) || document.caretPositionFromPoint?.(x, y)
    if (!range) return

    const selection = window.getSelection()
    selection.removeAllRanges()

    if (range.startContainer) {
      selection.addRange(range)
    } else {
      const caretRange = document.createRange()
      caretRange.setStart(range.offsetNode, range.offset)
      caretRange.collapse(true)
      selection.addRange(caretRange)
    }
  }

  csrfToken() {
    return document.querySelector("meta[name='csrf-token']")?.content || ""
  }

  setStatus(message) {
    if (this.hasStatusTarget) this.statusTarget.textContent = message
  }

  escapeAttribute(value) {
    return String(value).replace(/[&<>"']/g, (character) => ({
      "&": "&amp;",
      "<": "&lt;",
      ">": "&gt;",
      "\"": "&quot;",
      "'": "&#39;"
    })[character])
  }
}
