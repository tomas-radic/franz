class KafkaProducerJob < ApplicationJob
  queue_as :default

  IS_STARTED_KEY = "kafka_producer:started".freeze
  BASE_INTERVAL = 1.second

  def perform(message, nr_messages_in_group: 10, per_second: 1)
    # self.class.start! - controller may read started? faster than job is triggered
    return if nr_messages_in_group <= 0
    return if per_second <= 0

    @message = message
    @nr_messages_in_group = nr_messages_in_group
    init_counters

    while self.class.started? do
      if @produced_per_second >= per_second
        pause = @next_round_time - Time.now
        sleep(pause) if pause > 0
        reset_counters
      else
        produce
      end
    end
  end

  private

  def produce
    Karafka.producer.produce_many_sync(messages)
    @produced_total += 1
    @produced_per_second += 1
  end

  def init_counters
    @produced_total = 0
    @produced_per_second = 0
    @next_round_time = Time.now + BASE_INTERVAL
  end

  def reset_counters
    @next_round_time += BASE_INTERVAL
    @produced_per_second = 0
  end

  def messages
    @messages ||= Array.new(@nr_messages_in_group) do
      @message
    end
  end

  def self.started?
    REDIS.get(IS_STARTED_KEY) == "true"
  end

  def self.start!
    REDIS.set(IS_STARTED_KEY, "true")
  end

  def self.stop!
    REDIS.del(IS_STARTED_KEY)
  end
end
