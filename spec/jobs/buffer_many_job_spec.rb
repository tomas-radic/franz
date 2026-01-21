require 'rails_helper'

RSpec.describe BufferManyJob, type: :job do
  describe "#perform" do
    let(:message) { { topic: 'test', payload: 'hello' } }
    let(:messages_per_production) { 2 }
    let(:per_second) { 1 }
    let(:producer) { double('producer') }

    before do
      allow(Karafka).to receive(:producer).and_return(producer)
      allow(producer).to receive(:buffer_many)
      allow(producer).to receive(:flush_sync)
      allow(producer).to receive(:flush_async)
      allow(RefreshProgressPanelJob).to receive(:perform_later)

      # Allow the loop to run once by default
      allow(BaseProducerJob).to receive(:started?).and_return(true, false)
    end

    it "buffers messages" do
      expect(producer).to receive(:buffer_many).with(Array.new(messages_per_production, message))

      described_class.new.perform(
        message,
        messages_per_production: messages_per_production,
        per_second: per_second,
        flush_type: 'sync'
      )
    end

    context "when flush threshold count is reached" do
      it "flushes the producer (sync)" do
        expect(producer).to receive(:flush_sync).twice

        described_class.new.perform(
          message,
          messages_per_production: messages_per_production,
          per_second: per_second,
          flush_threshold_count: 1,
          flush_type: 'sync'
        )
      end

      it "flushes the producer (async)" do
        expect(producer).to receive(:flush_async).twice

        described_class.new.perform(
          message,
          messages_per_production: messages_per_production,
          per_second: per_second,
          flush_threshold_count: 1,
          flush_type: 'async'
        )
      end
    end

    context "when flush threshold count is not reached" do
      it "flushes the producer (sync) only at the end" do
        expect(producer).to receive(:flush_sync).once

        described_class.new.perform(
          message,
          messages_per_production: messages_per_production,
          per_second: per_second,
          flush_threshold_count: 4,
          flush_type: 'sync'
        )
      end

      it "flushes the producer (async) only at the end" do
        expect(producer).to receive(:flush_async).once

        described_class.new.perform(
          message,
          messages_per_production: messages_per_production,
          per_second: per_second,
          flush_threshold_count: 4,
          flush_type: 'async'
        )
      end
    end

    context "when flush threshold seconds is reached" do
      before do
        # Fast-forward time
        allow(Time).to receive(:now).and_return(Time.now, Time.now + 10.seconds)
      end

      it "flushes the producer twice (once in loop, once at the end)" do
        expect(producer).to receive(:flush_sync).twice

        described_class.new.perform(
          message,
          messages_per_production: messages_per_production,
          per_second: per_second,
          flush_threshold_seconds: 5,
          flush_type: 'sync'
        )
      end
    end

    context "when flush threshold seconds is not reached" do
      before do
        # Fast-forward time
        allow(Time).to receive(:now).and_return(Time.now, Time.now + 3.seconds)
      end

      it "flushes the producer only at the end" do
        expect(producer).to receive(:flush_sync).once

        described_class.new.perform(
          message,
          messages_per_production: messages_per_production,
          per_second: per_second,
          flush_threshold_seconds: 5,
          flush_type: 'sync'
        )
      end
    end

    it "logs the report after finishing" do
      expect(Rails.logger).to receive(:info).with(/Produced 1 groups per 2 messages by BufferManyJob/)

      described_class.new.perform(
        message,
        messages_per_production: messages_per_production,
        per_second: per_second,
        flush_type: 'sync'
      )
    end
  end
end
