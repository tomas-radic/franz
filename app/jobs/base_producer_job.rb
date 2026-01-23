class BaseProducerJob < ApplicationJob
  queue_as :default

  STARTED_SINCE_KEY = "producer:started_since".freeze
  BASE_PRODUCER_INTERVAL = 1.second
  REFRESH_INTERVAL = 3.seconds

  def perform(message, options = {})
    # self.class.start! - controller to call this because it may read started? faster than job is triggered

    @start_time = Time.now
    @message = message
    @messages_per_production = options[:messages_per_production] || Rails.application.credentials.dig(:defaults, :messages_per_production).to_i
    @flush_threshold_seconds = options[:flush_threshold_seconds] || Rails.application.credentials.dig(:defaults, :flush_threshold_seconds).to_i
    @flush_threshold_count = options[:flush_threshold_count] || Rails.application.credentials.dig(:defaults, :flush_threshold_count).to_i
    @flush_type = options[:flush_type] || "flush_async"
    @last_flush_time = @start_time
    @last_refresh_time = @start_time
    @messages_since_last_flush = 0
    per_second = options[:per_second] || 1

    init_counters

    while BaseProducerJob.started? do
      if @productions_per_second < per_second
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
  end

  private

  def produce
    @productions_per_second += 1
  end

  def init_counters
    @messages_count = 0
    @productions_per_second = 0
    @next_produce_time = Time.now + BaseProducerJob::BASE_PRODUCER_INTERVAL
  end

  def reset_counters
    @next_produce_time += BaseProducerJob::BASE_PRODUCER_INTERVAL
    @productions_per_second = 0
  end

  def messages
    raise NotImplementedError
  end

  def time_to_refresh?
    (Time.now - @last_refresh_time) > REFRESH_INTERVAL
  end

  def refresh_progress_panel
    RefreshProgressPanelJob.perform_later(messages_count: @messages_count,
                                          messages_since_last_flush: @messages_since_last_flush,
                                          start_time: @start_time)
  end

  def log_report
    Rails.logger.info("Produced #{@messages_count} messages by #{self.class}")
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
