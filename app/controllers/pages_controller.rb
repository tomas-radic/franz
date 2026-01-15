class PagesController < ApplicationController
  def control_panel
    @producer_started = KafkaProducerJob.started?

    @topics = Rails.configuration.kafka_topics # + [ RANDOM_TOPIC_LABEL ]
    @topic = flash[:topic].presence || params[:topic].presence || @topics.first
    @payload = flash[:payload].presence || Faker::Lorem.sentence
    @nr_messages_in_group = flash[:nr_messages_in_group].presence || params[:nr_messages_in_group].presence || 10
    @groups_per_second = flash[:groups_per_second].presence || params[:groups_per_second].presence || 10
  end

  def start_producer
    set_vars_from_params
    Rails.logger.info(
      "Starting PRODUCTION of #{@nr_messages_in_group} messages in group, #{@groups_per_second} per second to #{@topic} topic"
    )

    message = { topic: @topic, payload: { content: @payload }.to_json }
    KafkaProducerJob.start!
    KafkaProducerJob.perform_later(message,
                                   nr_messages_in_group: @nr_messages_in_group,
                                   per_second: @groups_per_second)

    preserve_vars_for_redirect
    redirect_to pages_control_panel_path, notice: "Producer started"
  end

  def stop_producer
    set_vars_from_params
    Rails.logger.info("Stopping PRODUCTION")
    KafkaProducerJob.stop!
    preserve_vars_for_redirect

    redirect_to pages_control_panel_path, notice: "Producer stopped"
  end

  # def produce
  #   count = messages_to_produce
  #   @topic = params[:topic]
  #   @payload = params[:payload].presence || Faker::Lorem.sentence
  #
  #   Rails.logger.info("PRODUCING messages (#{count}) to #{@topic} topic")
  #
  #   count.times do
  #     topic = @topic != RANDOM_TOPIC_LABEL ? @topic : Rails.configuration.kafka_topics.sample
  #     KafkaProducer.publish(
  #       topic: topic,
  #       payload: payload_with_time)
  #   end
  #
  #   # Preserve params after redirect
  #   flash[:topic] = @topic
  #   flash[:payload] = @payload
  #
  #   redirect_to pages_control_panel_path,
  #               notice: "Produced messages (#{count}) to #{@topic} topic"
  # end

  private

  def set_vars_from_params
    @topic = params[:topic]
    @payload = params[:payload].presence || Faker::Lorem.sentence
    @nr_messages_in_group = params[:nr_messages_in_group].to_i
    @groups_per_second = params[:groups_per_second].presence.to_i
  end

  def preserve_vars_for_redirect
    flash[:topic] = @topic
    flash[:payload] = @payload
    flash[:nr_messages_in_group] = @nr_messages_in_group
    flash[:groups_per_second] = @groups_per_second
  end
end
