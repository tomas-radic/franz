class PublishJob < BaseProducerJob
  def perform(message, options = {})
    super(message, options)

    refresh_progress_panel
    log_report
  end

  private

  def produce
    KafkaProducer.publish(topic: @message[:topic], payload: @message[:payload])
    @messages_count += 1
    super
  end
end
