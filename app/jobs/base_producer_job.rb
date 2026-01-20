class BaseProducerJob < ApplicationJob
  queue_as :default

  STARTED_SINCE_KEY = "producer:started_since".freeze
  BASE_PRODUCER_INTERVAL = 1.second
  REFRESH_INTERVAL = 3.seconds

  def perform(message, options = {})
    # self.class.start! - controller to call this because it may read started? faster than job is triggered

    @start_time = Time.now
    @message = message
    @messages_per_group = options[:messages_per_group] || 10
    @flush_threshold_seconds = options[:flush_threshold_seconds] || 10
    @flush_threshold_count = options[:flush_threshold_count] || 1000
    @flush_type = options[:flush_type] || "flush_async"
    @last_flush_time = @start_time
    @last_refresh_time = @start_time
    @produced_since_last_flush = 0
    per_second = options[:per_second] || 1

    init_counters

    while BaseProducerJob.started? do
      if @produced_per_second < per_second
        produce

        if time_to_refresh?
          refresh_progress_panel
          @last_refresh_time = Time.now
        end
      else
        pause = @next_produce_time - Time.now
        sleep(pause) if pause > 0
        reset_counters
      end
    end

    flush_buffer
    refresh_progress_panel
    log_report
  end

  private

  def produce
    raise NotImplementedError
  end

  def init_counters
    @produced_total = 0
    @produced_per_second = 0
    @next_produce_time = Time.now + BaseProducerJob::BASE_PRODUCER_INTERVAL
  end

  def reset_counters
    @next_produce_time += BaseProducerJob::BASE_PRODUCER_INTERVAL
    @produced_per_second = 0
  end

  def messages
    raise NotImplementedError
  end

  def flush_buffer
    @flush_type == "async" ? Karafka.producer.flush_async : Karafka.producer.flush_sync
    @last_flush_time = Time.now
    @produced_since_last_flush = 0
  end

  def time_to_refresh?
    (Time.now - @last_refresh_time) > REFRESH_INTERVAL
  end

  def refresh_progress_panel
    RefreshProgressPanelJob.perform_later(produced_total: @produced_total,
                                          produced_since_last_flush: @produced_since_last_flush,
                                          start_time: @start_time)
  end

  def log_report
    raise NotImplementedError
  end

  def self.started?
    REDIS.get(STARTED_SINCE_KEY).present?
  end

  def self.start!
    REDIS.set(STARTED_SINCE_KEY, Time.now.to_s)
  end

  def self.stop!
    REDIS.del(STARTED_SINCE_KEY)
  end
end
