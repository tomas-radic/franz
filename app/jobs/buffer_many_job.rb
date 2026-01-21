class BufferManyJob < BaseProducerJob
  include Flushing
  include MassProduction

  def perform(message, options = {})
    super(message, options)
  end

  private

  def produce
    Karafka.producer.buffer_many(messages)
    super
    @productions_since_last_flush += 1

    if flush_threshold_seconds_reached? || flush_threshold_count_reached?
      flush_buffer
    end
  end

  def log_report
    Rails.logger.info("Produced #{@productions_count} groups per #{@messages_per_production} messages by #{self.class}")
  end
end
