class ProduceManyAsyncJob < BaseProducerJob
  include MassProduction

  def perform(message, options = {})
    super(message, options)
  end

  private

  def produce
    Karafka.producer.produce_many_async(messages)
    super
  end

  def log_report
    Rails.logger.info("Produced #{@productions_count} groups per #{@messages_per_production} messages by #{self.class}")
  end
end
