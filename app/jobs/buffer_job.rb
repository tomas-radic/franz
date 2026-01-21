class BufferJob < BaseProducerJob
  include Flushing

  def perform(message, options = {})
    super(message, options)
  end

  private

  def produce
    Karafka.producer.buffer(@message)
    super
    @productions_since_last_flush += 1

    if flush_threshold_seconds_reached? || flush_threshold_count_reached?
      flush_buffer
    end
  end

  def log_report
    Rails.logger.info("Produced #{@productions_count} messages by #{self.class}")
  end
end
