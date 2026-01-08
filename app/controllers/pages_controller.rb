class PagesController < ApplicationController
  def control_panel
    @topics = Rails.configuration.kafka_topics

    @topic = flash[:topic].presence || params[:topic].presence || @topics.first
    @payload = Faker::Lorem.sentence
  end

  def produce
    @topic = params[:topic]
    now = Time.current
    payload = params[:payload].presence || "{ topic: #{@topic}, at: #{now} }"

    KafkaProducer.publish(topic: @topic, payload:)

    # Preserve topic after redirect
    flash[:topic] = @topic

    redirect_to pages_control_panel_path,
                notice: "Produced message to #{@topic}"
  end
end
