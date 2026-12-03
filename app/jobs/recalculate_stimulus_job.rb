# Background entry point for StimulusRecalculation (the RailsAdmin "Recalculate stimulus" step).
class RecalculateStimulusJob < ApplicationJob
  queue_as :default

  # Two runs racing could leave a record with two current predictions.
  limits_concurrency to: 1, key: 'recalculate_stimulus'

  def perform
    StimulusRecalculation.call
  end
end
