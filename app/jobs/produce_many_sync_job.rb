class ProduceManySyncJob < BaseProducerJob
  include MassProduction

  def perform(message, options = {})
    super(message, options)

    refresh_progress_panel
    log_report
  end

  private

  def produce
    Karafka.producer.produce_many_sync(messages)
    @messages_count += messages.count
    super
  end
end
