class PagesController < ApplicationController
  def control_panel
    @producer_started = BaseProducerJob.started?

    @topics = Rails.application.credentials.dig(:defaults, :kafka_topics)
    @topic = flash[:topic].presence || params[:topic].presence || @topics.first
    @payload = flash[:payload].presence || Faker::Lorem.sentence

    @production_strategy = flash[:production_strategy].presence || params[:production_strategy].presence || Rails.application.credentials.dig(:defaults, :production_strategy)
    @messages_per_production = flash[:messages_per_production].presence || params[:messages_per_production].presence || Rails.application.credentials.dig(:defaults, :messages_per_production).to_i
    @productions_per_second = flash[:productions_per_second].presence || params[:productions_per_second].presence || Rails.application.credentials.dig(:defaults, :productions_per_second).to_i
    @flush_threshold_seconds = flash[:flush_threshold_seconds].presence || params[:flush_threshold_seconds].presence || Rails.application.credentials.dig(:defaults, :flush_threshold_seconds).to_i
    @flush_threshold_count = flash[:flush_threshold_count].presence || params[:flush_threshold_count].presence || Rails.application.credentials.dig(:defaults, :flush_threshold_count).to_i
    @flush_type = flash[:flush_type].presence || params[:flush_type].presence || Rails.application.credentials.dig(:defaults, :flush_type)
  end

  def start_producer
    set_vars_from_params
    preserve_vars_for_redirect
    if BaseProducerJob.started?
      redirect_to pages_control_panel_path, notice: "Producer already started" and return
    end

    message = { topic: @topic, payload: { content: @payload }.to_json }
    options = {
      messages_per_production: @messages_per_production,
      per_second: @productions_per_second,
      flush_threshold_seconds: @flush_threshold_seconds,
      flush_threshold_count: @flush_threshold_count,
      flush_type: @flush_type
    }

    BaseProducerJob.start!

    case @production_strategy
    when "produce_sync"
      ProduceSyncJob.perform_later(message, options)
    when "produce_many_sync"
      ProduceManySyncJob.perform_later(message, options)
    when "produce_async"
      ProduceAsyncJob.perform_later(message, options)
    when "produce_many_async"
      ProduceManyAsyncJob.perform_later(message, options)
    when "buffer"
      BufferJob.perform_later(message, options)
    when "buffer_many"
      BufferManyJob.perform_later(message, options)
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

  private

  def set_vars_from_params
    @topic = params[:topic]
    @payload = params[:payload].presence || Faker::Lorem.sentence
    @production_strategy = params[:production_strategy].presence || Rails.application.credentials.dig(:defaults, :production_strategy)
    @messages_per_production = params[:messages_per_production].presence&.to_i || Rails.application.credentials.dig(:defaults, :messages_per_production).to_i
    @productions_per_second = params[:productions_per_second].presence&.to_i || Rails.application.credentials.dig(:defaults, :productions_per_second).to_i
    @flush_threshold_seconds = params[:flush_threshold_seconds].presence&.to_i || Rails.application.credentials.dig(:defaults, :flush_threshold_seconds).to_i
    @flush_threshold_count = params[:flush_threshold_count].presence&.to_i || Rails.application.credentials.dig(:defaults, :flush_threshold_count).to_i
    @flush_type = params[:flush_type].presence || Rails.application.credentials.dig(:defaults, :flush_type)
  end

  def preserve_vars_for_redirect
    flash[:topic] = @topic
    flash[:payload] = @payload
    flash[:production_strategy] = @production_strategy
    flash[:messages_per_production] = @messages_per_production
    flash[:productions_per_second] = @productions_per_second
    flash[:flush_threshold_seconds] = @flush_threshold_seconds
    flash[:flush_threshold_count] = @flush_threshold_count
    flash[:flush_type] = @flush_type
  end
end
