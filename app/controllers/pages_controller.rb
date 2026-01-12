class PagesController < ApplicationController
  MESSAGE_COUNT_OPTIONS = [ 1, 10, 30, 40, 50 ].freeze

  def control_panel
    @topics = Rails.configuration.kafka_topics

    @topic = flash[:topic].presence || params[:topic].presence || @topics.first
    @payload = Faker::Lorem.sentence
  end

  def produce
    now = Time.current
    count = messages_to_produce
    @topic = params[:topic]
    @payload = params[:payload]
    @payload ||= { topic: @topic, at: now }

    Rails.logger.info("PRODUCING messages (#{count}) to topic #{@topic}")

    count.times do |i|
      KafkaProducer.publish(
        topic: @topic,
        payload: sequenced_payload(i + 1, now))
    end

    # Preserve topic after redirect
    flash[:topic] = @topic

    redirect_to pages_control_panel_path,
                notice: "Produced messages (#{count}) to #{@topic}"
  end

  private

  def messages_to_produce
    mtp = params[:message_count].to_i
    mtp = 1 if mtp.zero? || mtp > MESSAGE_COUNT_OPTIONS.max
    mtp
  end

  def sequenced_payload(sequence, timestamp)
    if @payload.is_a?(Hash)
      @payload.merge(sequence: sequence).to_s
    else
      "[#{sequence} - #{timestamp}] #{@payload}"
    end
  end
end
