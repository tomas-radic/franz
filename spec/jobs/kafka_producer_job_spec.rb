require 'rails_helper'

RSpec.describe KafkaProducerJob, type: :job do
  let(:message) { { 'foo' => 'bar' } }
  let(:producer) { double('Karafka::Producer') }

  before do
    allow(Karafka).to receive(:producer).and_return(producer)
    allow(producer).to receive(:produce_many_sync)
    allow(KafkaProducerJob).to receive(:started?).and_call_original
    allow(REDIS).to receive(:get).with(KafkaProducerJob::IS_STARTED_KEY).and_return("true", "false")
    allow_any_instance_of(KafkaProducerJob).to receive(:sleep)
  end

  describe '#perform' do
    it 'produces messages using Karafka producer' do
      expect(producer).to receive(:produce_many_sync).with(Array.new(10, message))
      KafkaProducerJob.perform_now(message)
    end

    it 'respects nr_messages_in_group' do
      expect(producer).to receive(:produce_many_sync).with(Array.new(5, message))
      KafkaProducerJob.perform_now(message, nr_messages_in_group: 5)
    end

    it 'loops while started' do
      # Set per_second to a high value so it doesn't sleep/reset in this test
      allow(REDIS).to receive(:get).with(KafkaProducerJob::IS_STARTED_KEY).and_return("true", "true", "false")
      expect(producer).to receive(:produce_many_sync).twice
      KafkaProducerJob.perform_now(message, per_second: 100)
    end

    it 'returns early if nr_messages_in_group <= 0' do
      expect(producer).not_to receive(:produce_many_sync)
      KafkaProducerJob.perform_now(message, nr_messages_in_group: 0)
    end

    it 'returns early if per_second <= 0' do
      expect(producer).not_to receive(:produce_many_sync)
      KafkaProducerJob.perform_now(message, per_second: 0)
    end
  end

  describe '.start!' do
    it 'sets started key in redis' do
      expect(REDIS).to receive(:set).with(KafkaProducerJob::IS_STARTED_KEY, "true")
      KafkaProducerJob.start!
    end
  end

  describe '.stop!' do
    it 'deletes started key from redis' do
      expect(REDIS).to receive(:del).with(KafkaProducerJob::IS_STARTED_KEY)
      KafkaProducerJob.stop!
    end
  end

  describe '.started?' do
    it 'returns true if redis key is true' do
      allow(REDIS).to receive(:get).with(KafkaProducerJob::IS_STARTED_KEY).and_return("true")
      expect(KafkaProducerJob.started?).to be true
    end

    it 'returns false if redis key is not true' do
      allow(REDIS).to receive(:get).with(KafkaProducerJob::IS_STARTED_KEY).and_return(nil)
      expect(KafkaProducerJob.started?).to be false
    end
  end
end
