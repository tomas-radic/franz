require 'rails_helper'

RSpec.describe ProduceManySyncJob, type: :job do
  describe "#perform" do
    let(:message) { { topic: 'test', payload: 'hello' } }
    let(:messages_per_production) { 2 }
    let(:per_second) { 1 }
    let(:producer) { double('producer') }

    before do
      allow(Karafka).to receive(:producer).and_return(producer)
      allow(producer).to receive(:produce_many_sync)
      allow(producer).to receive(:flush_sync)
      allow(producer).to receive(:flush_async)
      allow(RefreshProgressPanelJob).to receive(:perform_later)

      # Allow the loop to run once
      allow(BaseProducerJob).to receive(:started?).and_return(true, false)
    end

    it "produces messages and increments counters" do
      expect(producer).to receive(:produce_many_sync).with(Array.new(messages_per_production, message))

      described_class.new.perform(
        message,
        messages_per_production: messages_per_production,
        per_second: per_second,
        flush_type: 'sync'
      )
    end

    it "logs the report after finishing" do
      expect(Rails.logger).to receive(:info).with(/Produced 1 groups per 2 messages by ProduceManySyncJob/)

      described_class.new.perform(
        message,
        messages_per_production: messages_per_production,
        per_second: per_second,
        flush_type: 'sync'
      )
    end
  end
end
