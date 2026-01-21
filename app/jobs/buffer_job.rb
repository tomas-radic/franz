class BufferJob < BaseProducerJob
  include Flushing

  def perform(message, options = {})
    super(message, options)

    flush_buffer
    refresh_progress_panel
    log_report
  end

  private

  def produce
    Karafka.producer.buffer(@message)
    super
    @messages_count += 1
    @messages_since_last_flush += 1

    if flush_threshold_seconds_reached? || flush_threshold_count_reached?
      flush_buffer
    end
  end
end
