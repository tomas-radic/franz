# frozen_string_literal: true

class TopicsConsumer < ApplicationConsumer
  def consume
    messages.each do |message|
      simulate_message_handling(message.payload)
      mark_as_consumed(message)
    end
  end

  private

  def simulate_message_handling(payload)
    delay = rand(1..3)
    sleep delay

    Rails.logger.info("CONSUMED topic=#{topic.name} delay=#{delay} payload=#{payload}")
  end
end
