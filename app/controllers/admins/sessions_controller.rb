class Admins::SessionsController < ApplicationController
  layout 'admin/login'

  before_action :redirect_signed_in_admin, only: [:new, :create]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_admin_session_path, alert: t('authentication.failure.rate_limited') }

  def new
    @admin = Admin.new
  end

  def create
    credentials = params.require(:admin).permit(:email, :password)
    admin = Admin.authenticate_by(email: credentials[:email].to_s, password: credentials[:password].to_s)

    if admin
      sign_in_admin(admin)
      AdminLoginLog.create!(admin_id: admin.id, client_ip: IPAddr.new(request.remote_ip).to_i)
      redirect_to admin_path, notice: t('authentication.sessions.signed_in'), status: :see_other
    else
      @admin = Admin.new(email: credentials[:email])
      flash.now[:alert] = t('authentication.failure.invalid')
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    sign_out_all
    locale = I18n.locale unless I18n.locale == I18n.default_locale
    redirect_to new_admin_session_path(locale: locale), notice: t('authentication.sessions.signed_out'), status: :see_other
  end

  private

  def redirect_signed_in_admin
    redirect_to admin_path if admin_signed_in?
  end
end
