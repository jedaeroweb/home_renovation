# 이메일 인증. 가입시, 그리고 이메일 변경시 인증 메일의 링크를 눌러야 적용된다.
module EmailConfirmable
  extend ActiveSupport::Concern

  included do
    before_create :prepare_confirmation, unless: :confirmed?
    before_update :postpone_email_change, if: :postpone_email_change?
    after_commit :deliver_pending_confirmation, on: [:create, :update]
  end

  class_methods do
    def find_for_confirmation(email)
      email = normalize_value_for(:email, email.to_s)
      return if email.blank?

      find_by(unconfirmed_email: email) || find_by(email: email)
    end
  end

  def confirmed?
    confirmed_at.present?
  end

  def pending_reconfirmation?
    unconfirmed_email.present?
  end

  def skip_confirmation!
    self.confirmed_at = Time.current
  end

  def confirm
    if confirmed? && !pending_reconfirmation?
      errors.add(:email, :already_confirmed)
      return false
    end

    self.confirmed_at = Time.current
    return save(validate: false) unless pending_reconfirmation?

    self.email = unconfirmed_email
    self.unconfirmed_email = nil
    @confirming = true
    save
  ensure
    @confirming = false
  end

  def resend_confirmation_instructions
    return if confirmed? && !pending_reconfirmation?

    if confirmation_token.blank?
      prepare_confirmation
      save!(validate: false)
    else
      @confirmation_pending = true
    end
    deliver_pending_confirmation
  end

  private

  def prepare_confirmation
    self.confirmation_token = SecureRandom.urlsafe_base64(24)
    self.confirmation_sent_at = Time.current
    @confirmation_pending = true
  end

  def postpone_email_change?
    will_save_change_to_email? && !@confirming
  end

  def postpone_email_change
    self.unconfirmed_email = email
    self.email = email_in_database
    prepare_confirmation
  end

  def deliver_pending_confirmation
    return unless @confirmation_pending

    @confirmation_pending = false
    UserMailer.confirmation_instructions(self).deliver_later
  end
end
