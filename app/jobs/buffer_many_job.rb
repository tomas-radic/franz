class BufferManyJob < BaseProducerJob
  include Flushing
  include MassProduction

  def perform(message, options = {})
    super(message, options)

    flush_buffer
    refresh_progress_panel
    log_report
  end

  private

  def produce
    Karafka.producer.buffer_many(messages)
    super
    count = messages.count
    @messages_count += count
    @messages_since_last_flush += count

    if flush_threshold_seconds_reached? || flush_threshold_count_reached?
      flush_buffer
    end
  end
end
