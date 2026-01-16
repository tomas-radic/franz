class PagesController < ApplicationController

  DEFAULT_PRODUCTION_STRATEGY = "buffer_many"
  DEFAULT_FLUSH_TYPE = "flush_async"
  def control_panel
    @producer_started = BaseProducerJob.started?

    @topics = Rails.configuration.kafka_topics # + [ RANDOM_TOPIC_LABEL ]
    @topic = flash[:topic].presence || params[:topic].presence || @topics.first
    @payload = flash[:payload].presence || Faker::Lorem.sentence

    @production_strategy = flash[:production_strategy].presence || params[:production_strategy].presence || DEFAULT_PRODUCTION_STRATEGY
    @messages_per_group = flash[:messages_per_group].presence || params[:messages_per_group].presence || 10
    @productions_per_second = flash[:productions_per_second].presence || params[:productions_per_second].presence || 10
    @flush_threshold_seconds = flash[:flush_threshold_seconds].presence || params[:flush_threshold_seconds].presence || 10
    @flush_threshold_count = flash[:flush_threshold_count].presence || params[:flush_threshold_count].presence || 1000
    @flush_type = flash[:flush_type].presence || params[:flush_type].presence || DEFAULT_FLUSH_TYPE
  end

  def start_producer
    set_vars_from_params
    preserve_vars_for_redirect
    if BaseProducerJob.started?
      redirect_to pages_control_panel_path, notice: "Producer already started" and return
    end

    message = { topic: @topic, payload: { content: @payload }.to_json }

    BaseProducerJob.start!

    case @production_strategy
    when "produce_sync"
      # Do nothing
    when "produce_many_sync"
      ProduceManySyncJob.perform_later(message,
                                       messages_per_group: @messages_per_group,
                                       per_second: @productions_per_second,
                                       flush_threshold_seconds: @flush_threshold_seconds,
                                       flush_threshold_count: @flush_threshold_count,
                                       flush_type: @flush_type)
    when "produce_async"
      # Do nothing
    when "produce_many_async"
      # Do nothing
    when "buffer"
      # Do nothing
    when "buffer_many"
      BufferManyJob.perform_later(message,
                                  messages_per_group: @messages_per_group,
                                  per_second: @productions_per_second,
                                  flush_threshold_seconds: @flush_threshold_seconds,
                                  flush_threshold_count: @flush_threshold_count,
                                  flush_type: @flush_type)
    end



    redirect_to pages_control_panel_path
  end

  def stop_producer
    set_vars_from_params
    Rails.logger.info("Stopping PRODUCTION")
    BaseProducerJob.stop!
    preserve_vars_for_redirect

    redirect_to pages_control_panel_path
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
    @production_strategy = params[:production_strategy].presence || DEFAULT_PRODUCTION_STRATEGY
    @messages_per_group = params[:messages_per_group].to_i
    @productions_per_second = params[:productions_per_second].presence.to_i
    @flush_threshold_seconds = params[:flush_threshold_seconds].presence.to_i
    @flush_threshold_count = params[:flush_threshold_count].presence.to_i
    @flush_type = params[:flush_type].presence || DEFAULT_FLUSH_TYPE
  end

  def preserve_vars_for_redirect
    flash[:topic] = @topic
    flash[:payload] = @payload
    flash[:production_strategy] = @production_strategy
    flash[:messages_per_group] = @messages_per_group
    flash[:productions_per_second] = @productions_per_second
    flash[:flush_threshold_seconds] = @flush_threshold_seconds
    flash[:flush_threshold_count] = @flush_threshold_count
    flash[:flush_type] = @flush_type
  end
end
