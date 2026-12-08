require 'rails_helper'

RSpec.describe "Twitter login", type: :request do
  around do |example|
    previous = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
    example.run
  ensure
    ActionController::Base.allow_forgery_protection = previous
  end

  ["Xでログイン", "Xで登録/ログイン"].each do |label|
    it "starts authentication from #{label} without JavaScript" do
      get root_path
      document = Nokogiri::HTML(response.body)
      button = document.css('button').find { |element| element.text == label }
      expect(button).to be_present

      form = button.ancestors('form').first
      expect(form['method']).to eq('post')
      expect(form['action']).to eq(user_twitter_omniauth_authorize_path)
      token = form.at_css('input[name="authenticity_token"]')
      expect(token).to be_present

      post form['action'], params: { authenticity_token: token['value'] }

      expect(response).to redirect_to(user_twitter_omniauth_callback_url)
    end
  end
end
