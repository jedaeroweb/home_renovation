class Users::SessionsController < ApplicationController
  layout 'user/login'

  before_action :redirect_signed_in_user, only: [:new, :create]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_user_session_path, alert: t('authentication.failure.rate_limited') }

  def new
    @user = User.new
  end

  def create
    credentials = params.require(:user).permit(:email, :password, :remember_me)
    user = User.authenticate_by(email: credentials[:email].to_s, password: credentials[:password].to_s)

    if user&.confirmed?
      sign_in_user(user, remember: credentials[:remember_me] == '1')
      redirect_to after_sign_in_path, notice: t('authentication.sessions.signed_in'), status: :see_other
    else
      @user = User.new(email: credentials[:email], remember_me: credentials[:remember_me])
      flash.now[:alert] = t(user ? :unconfirmed : :invalid, scope: 'authentication.failure')
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    sign_out_all
    redirect_to root_path, notice: t('authentication.sessions.signed_out'), status: :see_other
  end
end
