import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["content", "status", "viewsCount"]
  static values = {
    url: String,
    token: String
  }

  connect() {
    this.load()
  }

  async load() {
    if (!this.hasUrlValue || !this.hasTokenValue) return

    try {
      const response = await fetch(this.urlValue, {
        method: "POST",
        headers: {
          "Accept": "text/html",
          "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
          "X-CSRF-Token": this.csrfToken()
        },
        body: new URLSearchParams({ reader_token: this.tokenValue }),
        credentials: "same-origin"
      })

      if (!response.ok) throw new Error("본문을 불러오지 못했습니다.")

      this.contentTarget.innerHTML = await response.text()
      this.updateViewsCount(response)
      this.setStatus("")
    } catch (error) {
      this.setStatus(error.message || "본문을 불러오지 못했습니다.")
    }
  }

  csrfToken() {
    return document.querySelector("meta[name='csrf-token']")?.content || ""
  }

  setStatus(message) {
    if (this.hasStatusTarget) this.statusTarget.textContent = message
  }

  updateViewsCount(response) {
    if (!this.hasViewsCountTarget) return

    const count = response.headers.get("X-Page-Views-Count")
    if (count) this.viewsCountTarget.textContent = `조회 ${Number(count).toLocaleString()}`
  }
}
