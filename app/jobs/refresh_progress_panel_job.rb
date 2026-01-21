class RefreshProgressPanelJob < ApplicationJob
  queue_as :default

  def perform(messages_count:, messages_since_last_flush:, start_time:)
    seconds = (Time.now - start_time.to_time).round
    Turbo::StreamsChannel.broadcast_update_to("progress",
                                              target: "progress-panel",
                                              partial: "pages/progress_panel",
                                              locals: { messages_count:, messages_since_last_flush:, seconds: })
  end
end
