require 'rails_helper'

RSpec.describe PublishJob, type: :job do
  describe "#perform" do
    let(:message) { { topic: 'test', payload: 'hello' } }
    let(:per_second) { 1 }

    before do
      allow(KafkaProducer).to receive(:publish)
      allow(RefreshProgressPanelJob).to receive(:perform_later)

      # Allow the loop to run once
      allow(BaseProducerJob).to receive(:started?).and_return(true, false)
    end

    it "publishes messages and increments counters" do
      expect(KafkaProducer).to receive(:publish).with(topic: 'test', payload: 'hello')

      described_class.new.perform(
        message,
        per_second: per_second
      )
    end

    it "logs the report after finishing" do
      expect(Rails.logger).to receive(:info).with(/Produced 1 messages by PublishJob/)

      described_class.new.perform(
        message,
        per_second: per_second
      )
    end

    it "refreshes the progress panel" do
      expect(RefreshProgressPanelJob).to receive(:perform_later)

      described_class.new.perform(
        message,
        per_second: per_second
      )
    end
  end
end
