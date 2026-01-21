module Flushing
  extend ActiveSupport::Concern

  attr_reader :flush_threshold_seconds, :flush_threshold_count, :flush_type
  attr_accessor :last_flush_time, :productions_since_last_flush

  private

  def flush_threshold_seconds_reached?
    (Time.now - last_flush_time) > flush_threshold_seconds
  end

  def flush_threshold_count_reached?
    productions_since_last_flush >= flush_threshold_count
  end

  def flush_buffer
    flush_type == "async" ? Karafka.producer.flush_async : Karafka.producer.flush_sync
    self.last_flush_time = Time.now
    self.productions_since_last_flush = 0
  end
end
