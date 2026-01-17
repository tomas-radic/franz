class ProduceManyAsyncJob < BaseProducerJob
  def perform(message, options = {})
    super(message, options)
  end

  private

  def produce
    Karafka.producer.produce_many_async(messages)
    @produced_total += 1
    @produced_per_second += 1
  end

  def messages
    @messages ||= Array.new(@messages_per_group) do
      @message
    end
  end

  def log_report
    Rails.logger.info("Produced #{@produced_total} groups per #{@messages_per_group} messages by #{self.class}")
  end
end
