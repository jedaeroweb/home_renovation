class ApplicationMailer < ActionMailer::Base
  default from: -> { ENV.fetch("MAILER_SENDER", "no-reply@#{self.class.default_url_options[:host] || "localhost"}") }
  layout "mailer"
end
