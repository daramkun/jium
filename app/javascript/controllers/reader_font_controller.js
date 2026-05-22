import { Controller } from "@hotwired/stimulus"

const STORAGE_KEY = "jium.readerFont"
const DEFAULT_FONT = "noto_serif"
const FONT_CLASSES = [
  "reader-font-noto-sans",
  "reader-font-noto-serif",
  "reader-font-nanum-gothic",
  "reader-font-nanum-myeongjo"
]

export default class extends Controller {
  static targets = ["select"]

  connect() {
    const font = this.savedFont()
    this.apply(font)
    if (this.hasSelectTarget) this.selectTarget.value = font
  }

  change() {
    const font = this.selectTarget.value
    localStorage.setItem(STORAGE_KEY, font)
    this.apply(font)
  }

  savedFont() {
    const font = localStorage.getItem(STORAGE_KEY)
    return this.fontClass(font) ? font : DEFAULT_FONT
  }

  apply(font) {
    document.body.classList.remove(...FONT_CLASSES)
    document.body.classList.add(this.fontClass(font) || this.fontClass(DEFAULT_FONT))
  }

  fontClass(font) {
    if (!font) return null

    const className = `reader-font-${font.replaceAll("_", "-")}`
    return FONT_CLASSES.includes(className) ? className : null
  }
}
