class UserMailer < ApplicationMailer
  def confirmation_instructions(user)
    @user = user
    mail to: user.unconfirmed_email.presence || user.email, subject: t('authentication.mailer.confirmation_instructions.subject')
  end

  def reset_password_instructions(user)
    @user = user
    mail to: user.email, subject: t('authentication.mailer.reset_password_instructions.subject')
  end
end
