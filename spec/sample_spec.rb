require 'rails_helper'

RSpec.describe 'Environment' do
  it 'loads Rails app' do
    expect(Rails.application).not_to be_nil
  end
end
