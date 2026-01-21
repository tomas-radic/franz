module MassProduction
  extend ActiveSupport::Concern

  attr_reader :messages_per_production, :message

  private

  def messages
    @messages ||= Array.new(messages_per_production) do
      message
    end
  end
end
