class ProduceSyncJob < BaseProducerJob
  def perform(message, options = {})
    super(message, options)
  end

  private

  def produce
    Karafka.producer.produce_sync(@message)
    super
  end

  def log_report
    Rails.logger.info("Produced #{@productions_count} messages by #{self.class}")
  end
end
