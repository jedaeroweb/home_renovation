# 사용자(User)와 관리자(Admin) 로그인 처리
module Authentication
  extend ActiveSupport::Concern

  included do
    helper_method :current_user, :user_signed_in?, :current_admin, :admin_signed_in?
  end

  private

  def current_user
    resume_user_session
    Current.user
  end

  def user_signed_in?
    current_user.present?
  end

  def current_admin
    resume_admin_session
    Current.admin
  end

  def admin_signed_in?
    current_admin.present?
  end

  def authenticate_user!
    return if user_signed_in?

    respond_to_unauthenticated(new_user_session_path)
  end

  def authenticate_admin!
    return if admin_signed_in?

    respond_to_unauthenticated(new_admin_session_path)
  end

  def respond_to_unauthenticated(login_path)
    if request.format.html? || request.format.turbo_stream?
      store_location
      redirect_to login_path, alert: t('authentication.failure.unauthenticated')
    else
      head :unauthorized
    end
  end

  # 로그인 후 돌아올 주소
  def store_location
    session['user_return_to'] = request.fullpath if request.get?
  end

  def after_sign_in_path
    session.delete('user_return_to') || root_path
  end

  def sign_in_user(user, remember: false)
    renew_session_id
    user.track_sign_in!(request.remote_ip)
    Current.session = user.sessions.create!(ip_address: request.remote_ip, user_agent: request.user_agent.to_s.first(255))
    write_auth_cookie(:user_session_id, Current.session.id, expires: remember ? Session::LIFETIME.from_now : nil)

    session[:company_id] = Company.where(user_id: user.id, enable: true).order('basic desc, id desc').pick(:id)
  end

  def sign_in_admin(admin)
    renew_session_id
    admin.track_sign_in!(request.remote_ip)
    Current.admin_session = admin.sessions.create!(ip_address: request.remote_ip, user_agent: request.user_agent.to_s.first(255))
    write_auth_cookie(:admin_session_id, Current.admin_session.id)
  end

  # 세션을 비우므로 사용자, 관리자 모두 로그아웃 된다.
  def sign_out_all
    resume_user_session&.destroy
    resume_admin_session&.destroy
    Current.session = Current.admin_session = nil
    cookies.delete(:user_session_id)
    cookies.delete(:admin_session_id)
    reset_session
  end

  def resume_user_session
    return Current.session if Current.session || @user_session_checked

    @user_session_checked = true
    id = cookies.signed[:user_session_id]
    Current.session = Session.active.includes(:user).find_by(id: id) if id
  end

  def resume_admin_session
    return Current.admin_session if Current.admin_session || @admin_session_checked

    @admin_session_checked = true
    id = cookies.signed[:admin_session_id]
    admin_session = AdminSession.includes(:admin).find_by(id: id) if id
    return unless admin_session

    if admin_session.timed_out?
      admin_session.destroy
      cookies.delete(:admin_session_id)
      @admin_session_timed_out = true
      return
    end

    admin_session.record_activity
    Current.admin_session = admin_session
  end

  def admin_session_timed_out?
    @admin_session_timed_out
  end

  def write_auth_cookie(name, value, expires: nil)
    cookies.signed[name] = { value: value, expires: expires, httponly: true, same_site: :lax, secure: request.ssl? }.compact
  end

  # 세션 고정 공격 방지
  def renew_session_id
    request.session_options[:renew] = true
  end

  def redirect_signed_in_user
    redirect_to root_path, alert: t('authentication.failure.already_authenticated') if user_signed_in?
  end
end
