require 'rails_helper'

RSpec.describe "Pages", type: :request do
  describe "GET /control_panel" do
    subject { get pages_control_panel_path }

    it "returns http success" do
      subject

      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /produce" do
    subject do
      post produce_pages_path,
           params: { topic: "topic", payload: "payload", message_count: 2 }
    end

    it "returns http success" do
      expect(KafkaProducer)
        .to(receive(:publish).twice)

      subject

      expect(response).to redirect_to(pages_control_panel_path)
    end
  end
end
