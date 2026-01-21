class ProduceSyncJob < BaseProducerJob
  def perform(message, options = {})
    super(message, options)

    refresh_progress_panel
    log_report
  end

  private

  def produce
    Karafka.producer.produce_sync(@message)
    @messages_count += 1
    super
  end
end
