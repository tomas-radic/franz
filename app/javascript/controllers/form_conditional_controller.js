import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "strategy", "messagesPerProduction", "flushThreshold", "flushType" ]

  connect() {
    this.toggleFields()
    this.handleSubmit = this.enableFieldsBeforeSubmit.bind(this)
    this.element.addEventListener("submit", this.handleSubmit)
  }

  disconnect() {
    this.element.removeEventListener("submit", this.handleSubmit)
  }

  enableFieldsBeforeSubmit() {
    this.allControlledTargets.forEach(target => target.disabled = false)
  }

  get allControlledTargets() {
    const targets = []
    if (this.hasMessagesPerProductionTarget) targets.push(this.messagesPerProductionTarget)
    if (this.hasFlushThresholdTarget) targets.push(...this.flushThresholdTargets)
    if (this.hasFlushTypeTarget) targets.push(...this.flushTypeTargets)
    return targets
  }

  toggleFields() {
    const selectedStrategy = this.strategyTargets.find(radio => radio.checked)?.id

    this.toggleMessagesPerProduction(selectedStrategy)
    this.toggleFlushFields(selectedStrategy)
    this.updateVisualStyles()
  }

  toggleMessagesPerProduction(strategy) {
    if (!this.hasMessagesPerProductionTarget) return

    const enabledStrategies = [
      "production_strategy_produce_many_sync",
      "production_strategy_produce_many_async",
      "production_strategy_buffer_many"
    ]
    const shouldEnable = enabledStrategies.includes(strategy)
    this.messagesPerProductionTarget.disabled = !shouldEnable
  }

  toggleFlushFields(strategy) {
    const enabledStrategies = [
      "production_strategy_buffer",
      "production_strategy_buffer_many"
    ]
    const shouldEnable = enabledStrategies.includes(strategy)

    if (this.hasFlushThresholdTarget) {
      this.flushThresholdTargets.forEach(target => {
        target.disabled = !shouldEnable
      })
    }

    if (this.hasFlushTypeTarget) {
      this.flushTypeTargets.forEach(target => {
        target.disabled = !shouldEnable
      })
    }
  }

  updateVisualStyles() {
    this.allControlledTargets.forEach(target => {
      if (target.disabled) {
        target.classList.add("opacity-50", "cursor-not-allowed")
      } else {
        target.classList.remove("opacity-50", "cursor-not-allowed")
      }
    })
  }
}
