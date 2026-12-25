# User, Admin 공통 인증 기능
module Authenticatable
  extend ActiveSupport::Concern

  PRIVATE_ATTRIBUTES = %w[
    password_digest confirmation_token confirmed_at confirmation_sent_at unconfirmed_email remember_created_at
    sign_in_count current_sign_in_at last_sign_in_at current_sign_in_ip last_sign_in_ip
  ].freeze

  included do
    has_secure_password reset_token: { expires_in: 6.hours }
    normalizes :email, with: ->(email) { email.strip.downcase }

    validates :email, length: { within: 4..40 }, format: { with: URI::MailTo::EMAIL_REGEXP }, uniqueness: true
    validates :password, length: { minimum: 6 }, allow_blank: true

    after_update :destroy_other_sessions, if: :saved_change_to_password_digest?
  end

  def track_sign_in!(ip_address)
    now = Time.current

    self.last_sign_in_at = current_sign_in_at || now
    self.last_sign_in_ip = current_sign_in_ip || ip_address
    self.current_sign_in_at = now
    self.current_sign_in_ip = ip_address
    self.sign_in_count = sign_in_count.to_i + 1

    save!(validate: false)
  end

  # JSON 응답에 인증 정보가 노출되지 않도록 한다.
  def serializable_hash(options = nil)
    options = (options || {}).dup
    options[:except] = Array(options[:except]).map(&:to_s) | PRIVATE_ATTRIBUTES unless options[:only]
    super(options)
  end

  private

  def destroy_other_sessions
    current = [Current.session, Current.admin_session].find { |session| session.is_a?(sessions.klass) }
    sessions.where.not(id: current&.id).destroy_all
  end
end
