class ProduceAsyncJob < BaseProducerJob
  def perform(message, options = {})
    super(message, options)
  end

  private

  def produce
    Karafka.producer.produce_async(@message)
    @produced_total += 1
    @produced_per_second += 1
  end

  def log_report
    Rails.logger.info("Produced #{@produced_total} messages by #{self.class}")
  end
end
