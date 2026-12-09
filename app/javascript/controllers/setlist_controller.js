import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="setlist"
export default class extends Controller {
  static targets = [ "artist", "songSelect", "songOptions" ]

  changeArtist() {
    this.songSelectTargets.forEach((select) => {
      select.innerHTML = this.songOptionsHTML()
    })
  }

  songSelectTargetConnected(select) {
    const selectedValue = select.value
    select.innerHTML = this.songOptionsHTML()
    select.value = selectedValue
  }

  songOptionsHTML() {
    const artistId = this.artistTarget.value
    const template = this.songOptionsTargets.find((template) => template.dataset.artistId === artistId)
    if (template) {
      return template.innerHTML
    } else {
      return '<option value="">曲を選択してください</option>'
    }
  }
}
