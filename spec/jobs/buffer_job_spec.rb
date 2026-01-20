require 'rails_helper'

RSpec.describe BufferJob, type: :job do
  describe "#perform" do
    let(:message) { { topic: 'test', payload: 'hello' } }
    let(:per_second) { 1 }
    let(:producer) { double('producer') }

    before do
      allow(Karafka).to receive(:producer).and_return(producer)
      allow(producer).to receive(:buffer)
      allow(producer).to receive(:flush_sync)
      allow(producer).to receive(:flush_async)
      allow(RefreshProgressPanelJob).to receive(:perform_later)

      # Allow the loop to run once by default
      allow(BaseProducerJob).to receive(:started?).and_return(true, false)
    end

    it "buffers messages" do
      expect(producer).to receive(:buffer).with(message)

      described_class.new.perform(
        message,
        per_second: per_second,
        flush_type: 'sync'
      )
    end

    context "when flush threshold count is reached" do
      it "flushes the producer (sync) twice (once in loop, once at the end)" do
        expect(producer).to receive(:flush_sync).twice

        described_class.new.perform(
          message,
          per_second: per_second,
          flush_threshold_count: 1,
          flush_type: 'sync'
        )
      end

      it "flushes the producer (async) twice (once in loop, once at the end)" do
        expect(producer).to receive(:flush_async).twice

        described_class.new.perform(
          message,
          per_second: per_second,
          flush_threshold_count: 1,
          flush_type: 'async'
        )
      end
    end

    context "when flush threshold seconds is reached" do
      before do
        # Fast-forward time
        allow(Time).to receive(:now).and_return(Time.now, Time.now + 11.seconds)
      end

      it "flushes the producer twice (once in loop, once at the end)" do
        expect(producer).to receive(:flush_sync).twice

        described_class.new.perform(
          message,
          per_second: per_second,
          flush_threshold_seconds: 10,
          flush_type: 'sync'
        )
      end
    end

    context "when flush threshold count is reached" do
      it "flushes the producer (sync)" do
        expect(producer).to receive(:flush_sync).twice

        described_class.new.perform(
          message,
          per_second: per_second,
          flush_threshold_count: 1,
          flush_type: 'sync'
        )
      end

      it "flushes the producer (async)" do
        expect(producer).to receive(:flush_async).twice

        described_class.new.perform(
          message,
          per_second: per_second,
          flush_threshold_count: 1,
          flush_type: 'async'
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
          per_second: per_second,
          flush_threshold_seconds: 5,
          flush_type: 'sync'
        )
      end
    end

    context "when flush threshold count is not reached" do
      it "flushes the producer (sync) only at the end" do
        expect(producer).to receive(:flush_sync).once

        described_class.new.perform(
          message,
          per_second: per_second,
          flush_threshold_count: 4,
          flush_type: 'sync'
        )
      end

      it "flushes the producer (async) only at the end" do
        expect(producer).to receive(:flush_async).once

        described_class.new.perform(
          message,
          per_second: per_second,
          flush_threshold_count: 4,
          flush_type: 'async'
        )
      end
    end

    it "logs the report after finishing" do
      expect(Rails.logger).to receive(:info).with(/Produced 1 messages by BufferJob/)

      described_class.new.perform(
        message,
        per_second: per_second,
        flush_type: 'sync'
      )
    end
  end
end
