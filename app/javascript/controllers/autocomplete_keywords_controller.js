import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static targets = ['uri', 'value', 'type']

  connect () {
    this.change()
  }

  // Bound to the hidden value target's "input" event, which the autocomplete
  // controller dispatches when a FAST term is selected (and which the browser
  // may replay on back/forward navigation). Only acts when there is a value, so
  // it never clobbers uri/cocina_type that were rendered from the saved record
  // -- the hidden value target is always blank on a fresh page load.
  change () {
    if (!this.valueTarget.value) return

    const [uri, cocinaType] = this.valueTarget.value.split('::')
    this.uriTarget.value = uri
    this.typeTarget.value = cocinaType
  }

  // Bound to the visible text input's "input" event (every keystroke). Any edit
  // to the text invalidates a previously selected (or previously saved) FAST
  // term, so clear uri/cocina_type immediately. The autocomplete controller's
  // own handler for this event clears the hidden value target too, but it's
  // debounced (so it lags behind keystrokes) and doesn't dispatch an event when
  // it runs -- relying on it would leave a window where a FAST selection that's
  // being edited away still has stale uri/cocina_type.
  clear () {
    this.valueTarget.value = ''
    this.uriTarget.value = ''
    this.typeTarget.value = ''
  }

  preventEnter (event) {
    if (event.key === 'Enter') event.preventDefault()
  }
}
