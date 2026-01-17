class BufferJob < BaseProducerJob
  def perform(message, options = {})
    super(message, options)
  end

  private

  def produce
    Karafka.producer.buffer(@message)
    @produced_total += 1
    @produced_per_second += 1
    @produced_since_last_flush += 1

    if flush_threshold_seconds_reached? || flush_threshold_count_reached?
      flush_buffer
    end
  end

  def flush_threshold_seconds_reached?
    (Time.now - @last_flush_time) > @flush_threshold_seconds
  end

  def flush_threshold_count_reached?
    @produced_total >= @flush_threshold_count
  end

  def log_report
    Rails.logger.info("Produced #{@produced_total} messages by #{self.class}")
  end
end
