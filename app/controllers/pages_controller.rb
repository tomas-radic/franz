class PagesController < ApplicationController
  MESSAGE_COUNT_OPTIONS = [ 1, 10, 30, 40, 50 ].freeze
  RANDOM_TOPIC_LABEL = "Random".freeze

  def control_panel
    @topics = Rails.configuration.kafka_topics + [ RANDOM_TOPIC_LABEL ]

    @topic = flash[:topic].presence || params[:topic].presence || @topics.first
    @payload = flash[:payload].presence || Faker::Lorem.sentence
  end

  def produce
    count = messages_to_produce
    @topic = params[:topic]
    @payload = params[:payload].presence || Faker::Lorem.sentence

    Rails.logger.info("PRODUCING messages (#{count}) to #{@topic} topic")

    count.times do
      topic = @topic != RANDOM_TOPIC_LABEL ? @topic : Rails.configuration.kafka_topics.sample
      KafkaProducer.publish(
        topic: topic,
        payload: payload_with_time)
    end

    # Preserve params after redirect
    flash[:topic] = @topic
    flash[:payload] = @payload

    redirect_to pages_control_panel_path,
                notice: "Produced messages (#{count}) to #{@topic} topic"
  end

  private

  def messages_to_produce
    mtp = params[:message_count].to_i
    mtp = 1 if mtp.zero? || mtp > MESSAGE_COUNT_OPTIONS.max
    mtp
  end

  def payload_with_time
    "[#{Time.current.to_f}] - #{@payload}"
  end
end
