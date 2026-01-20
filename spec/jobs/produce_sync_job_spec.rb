require 'rails_helper'

RSpec.describe ProduceSyncJob, type: :job do
  describe "#perform" do
    let(:message) { { topic: 'test', payload: 'hello' } }
    let(:per_second) { 1 }
    let(:producer) { double('producer') }

    before do
      allow(Karafka).to receive(:producer).and_return(producer)
      allow(producer).to receive(:produce_sync)
      allow(producer).to receive(:flush_sync)
      allow(RefreshProgressPanelJob).to receive(:perform_later)

      # Allow the loop to run once
      allow(BaseProducerJob).to receive(:started?).and_return(true, false)
    end

    it "produces messages and increments counters" do
      expect(producer).to receive(:produce_sync).with(message)

      described_class.new.perform(
        message,
        per_second: per_second,
        flush_type: 'sync'
      )
    end

    it "logs the report after finishing" do
      expect(Rails.logger).to receive(:info).with(/Produced 1 messages by ProduceSyncJob/)

      described_class.new.perform(
        message,
        per_second: per_second,
        flush_type: 'sync'
      )
    end
  end
end
