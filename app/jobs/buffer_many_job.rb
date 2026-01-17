class BufferManyJob < BaseProducerJob
  def perform(message, options = {})
    super(message, options)
  end

  private

  def produce
    Karafka.producer.buffer_many(messages)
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

  def flush_buffer
    @flush_type == "async" ? Karafka.producer.flush_async : Karafka.producer.flush_sync
    @last_flush_time = Time.now
    @produced_since_last_flush = 0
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
