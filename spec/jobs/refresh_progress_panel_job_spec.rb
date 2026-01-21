require 'rails_helper'

RSpec.describe RefreshProgressPanelJob, type: :job do
  it "broadcasts update to progress channel" do
    expect(Turbo::StreamsChannel).to receive(:broadcast_update_to).with(
      "progress",
      target: "progress-panel",
      partial: "pages/progress_panel",
      locals: hash_including(productions_count: 100, productions_since_last_flush: 10, seconds: kind_of(Numeric))
    )

    RefreshProgressPanelJob.perform_now(
      productions_count: 100,
      productions_since_last_flush: 10,
      start_time: Time.now - 5.seconds
    )
  end
end
