# frozen_string_literal: true

class KafkaProducer
  def self.publish(topic:, payload:)
    Karafka.producer.produce_async(
      topic:,
      payload:
    )
  end
end
