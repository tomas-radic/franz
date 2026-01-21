class RefreshProgressPanelJob < ApplicationJob
  queue_as :default

  def perform(productions_count:, productions_since_last_flush:, start_time:)
    seconds = (Time.now - start_time.to_time).round
    Turbo::StreamsChannel.broadcast_update_to("progress",
                                              target: "progress-panel",
                                              partial: "pages/progress_panel",
                                              locals: { productions_count:, productions_since_last_flush:, seconds: })
  end
end
