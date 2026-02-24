class ApplicationMailer < ActionMailer::Base
  default from: -> { Rails.application.credentials.dig(:gmail, :username) || ENV["GMAIL_USERNAME"] }
  layout "mailer"
end
