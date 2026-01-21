require 'rails_helper'

RSpec.describe "Pages", type: :request do
  describe "GET /pages/control_panel" do
    subject { get pages_control_panel_path }

    it "returns http success" do
      allow(BaseProducerJob).to receive(:started?).and_return(false)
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
        "production_strategy" => "produce_many_sync",
        "messages_per_production" => "3",
        "productions_per_second" => "2",
        "flush_threshold_seconds" => "10",
        "flush_threshold_count" => "1000",
        "flush_type" => "flush_async"
      }
    end

    it "triggers job and redirects" do
      expect(BaseProducerJob).to receive(:started?).and_return(false)
      expect(BaseProducerJob).to receive(:start!)
      expect(ProduceManySyncJob).to(
        receive(:perform_later).with(
          { topic: "topic3", payload: { content: params["payload"] }.to_json },
          {
            messages_per_production: params["messages_per_production"].to_i,
            per_second: params["productions_per_second"].to_i,
            flush_threshold_seconds: params["flush_threshold_seconds"].to_i,
            flush_threshold_count: params["flush_threshold_count"].to_i,
            flush_type: params["flush_type"]
          }))

      subject

      expect(response).to redirect_to(pages_control_panel_path)
    end

    it "does not trigger if already started" do
      expect(BaseProducerJob).to receive(:started?).and_return(true)
      expect(BaseProducerJob).not_to receive(:start!)
      expect(ProduceManySyncJob).not_to(receive(:perform_later))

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
        "production_strategy" => "produce_many_sync",
        "messages_per_production" => "3",
        "productions_per_second" => "2",
        "flush_threshold_seconds" => "10",
        "flush_threshold_count" => "1000",
        "flush_type" => "flush_async"
      }
    end

    it "stops job and redirects" do
      expect(BaseProducerJob).to receive(:stop!)

      subject

      expect(response).to redirect_to(pages_control_panel_path)
    end
  end
end
