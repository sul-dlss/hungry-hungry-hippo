import { Controller } from '@hotwired/stimulus'
import * as bootstrap from 'bootstrap'

export default class extends Controller {
  static targets = ['icon']
  static values = {
    ahoy: { type: Boolean, default: false }
  }

  iconTargetConnected (target) {
    const tooltip = new bootstrap.Tooltip(target)

    target.addEventListener('show.bs.tooltip', (event) =>
      this.hideAllExcept(target)
    )

    // Only tracks tooltips shown by clicking, not by focus.
    if (this.ahoyValue) {
      target.addEventListener('click', () => this.track(target))
    }

    return tooltip
  }

  track (target) {
    const label = (target.getAttribute('aria-label') || '').replace(/^More information for /, '')
    ahoy.track('tooltip clicked', { tooltip: label }) // eslint-disable-line no-undef
  }

  // Hide all tooltips (e.g., when switching tabs)
  hideAll (_event) {
    this.iconTargets.forEach(iconTarget => bootstrap.Tooltip.getInstance(iconTarget).hide())
  }

  // Display only one tooltip on the page at a time
  hideAllExcept (target) {
    this.iconTargets
      .filter(iconTarget => iconTarget !== target)
      .forEach(iconTarget => bootstrap.Tooltip.getInstance(iconTarget).hide())
  }
}
