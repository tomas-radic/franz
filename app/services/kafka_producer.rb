# frozen_string_literal: true

class KafkaProducer
  class << self
    def publish(topic:, payload:)
      Karafka.producer.produce_async(
        topic:,
        payload:
      )
    end
  end
end
