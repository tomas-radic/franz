# frozen_string_literal: true

# A pass-through deserializer that returns raw Kafka value as a String/bytes
# depending on what Karafka passes in. In some Karafka versions/integrations,
# the deserializer receives the full `Karafka::Messages::Message` object; in
# others it receives the raw value. We handle both to avoid logging objects.
class RawDeserializer
  def call(input)
    # If Karafka passes the full message object, extract the underlying value
    if input.respond_to?(:raw_payload)
      # Newer Karafka exposes raw bytes/string via `raw_payload`
      input.raw_payload
    elsif input.respond_to?(:value)
      # Fallback used by some instrumentation paths
      input.value
    elsif input.is_a?(String)
      input
    else
      # Last resort: to_s so we never bubble up a Message object
      input.to_s
    end
  end
end
