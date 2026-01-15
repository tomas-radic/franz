require 'rails_helper'

RSpec.describe "Pages", type: :request do
  describe "GET /pages/control_panel" do
    subject { get pages_control_panel_path }

    it "returns http success" do
      subject

      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /pages/start_producer" do
    subject { post start_producer_path, params: }

    let(:params) do
      {
        "topic" => "topic3",
        "payload" => "Quam consequuntur molestias ex.",
        "nr_messages_in_group" => "3",
        "groups_per_second" => "2"
      }
    end

    it "triggers job and redirects" do
      expect(KafkaProducerJob).to receive(:start!)
      expect(KafkaProducerJob).to(
        receive(:perform_later).with(
          { topic: "topic3", payload: { content: params["payload"] }.to_json },
          nr_messages_in_group: params["nr_messages_in_group"].to_i,
          per_second: params["groups_per_second"].to_i))

      subject

      expect(response).to redirect_to(pages_control_panel_path)
    end
  end

  describe "POST /pages/stop_producer" do
    subject { post stop_producer_path, params: }

    let(:params) do
      {
        "topic" => "topic3",
        "payload" => "Quam consequuntur molestias ex.",
        "nr_messages_in_group" => "3",
        "groups_per_second" => "2"
      }
    end

    it "triggers job and redirects" do
      expect(KafkaProducerJob).to receive(:stop!)

      subject

      expect(response).to redirect_to(pages_control_panel_path)
    end
  end
end
