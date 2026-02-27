// T-035: Filter controller — live filter categories by transaction type
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["categorySelect"]
  static values  = { categories: Array }

  filterCategories(event) {
    const selectedType = event.target.value
    const select = this.categorySelectTarget

    Array.from(select.options).forEach(option => {
      if (!option.value) return // skip blank prompt
      const optionType = option.dataset.type
      option.hidden = optionType && optionType !== selectedType
    })

    // Reset selection if current selection is hidden
    const selectedOption = select.options[select.selectedIndex]
    if (selectedOption && selectedOption.hidden) {
      select.value = ""
    }
  }
}
