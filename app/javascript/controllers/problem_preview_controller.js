import { Controller } from "@hotwired/stimulus"

// Keeps the character counters and the preview card of the publication
// form up to date while the author types. The server renders the same
// initial state, so the form works the same without JavaScript.
export default class extends Controller {
  static targets = [ "title", "titleCount", "description", "descriptionCount",
                     "previewTitle", "previewCategory", "previewAuthor" ]
  static values = { pseudo: String, anonymousName: String, placeholder: String, byline: String }

  connect() {
    this.update()
  }

  update() {
    this.count(this.titleTarget, this.titleCountTarget)
    this.count(this.descriptionTarget, this.descriptionCountTarget)

    const title = this.titleTarget.value.trim()
    this.previewTitleTarget.textContent = title || this.placeholderValue
    this.previewTitleTarget.classList.toggle("preview__title--placeholder", title === "")

    const category = this.element.querySelector("input[name='problem[category]']:checked")
    this.previewCategoryTarget.hidden = !category
    if (category) this.previewCategoryTarget.textContent = category.labels[0].textContent.trim()

    const anonymous = this.element.querySelector("input[name='problem[anonymous]']:checked")?.value !== "0"
    const author = anonymous ? this.anonymousNameValue : this.pseudoValue
    this.previewAuthorTarget.textContent = this.bylineValue.replace("%{author}", author)
  }

  count(field, counter) {
    const length = [ ...field.value ].length
    const max = field.maxLength
    counter.textContent = `${length} / ${max}`
    counter.classList.toggle("form__counter--full", length >= max)
  }
}
