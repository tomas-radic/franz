module CredentialsHelper
  def stub_credentials(values)
    allow(Rails.application).to receive(:credentials).and_return(
      ActiveSupport::OrderedOptions.new.merge(values)
    )
  end
end
