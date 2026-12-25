class Users::PasswordsController < ApplicationController
  layout 'user/login'

  before_action :redirect_signed_in_user
  before_action :set_user_by_token, only: [:edit, :update]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_user_password_path, alert: t('authentication.failure.rate_limited') }

  def new
  end

  def create
    user = User.find_by(email: params.require(:user).permit(:email)[:email].to_s)
    UserMailer.reset_password_instructions(user).deliver_later if user

    redirect_to new_user_session_path, notice: t('authentication.passwords.send_paranoid_instructions'), status: :see_other
  end

  def edit
  end

  def update
    attributes = params.require(:user).permit(:password, :password_confirmation)
    @user.errors.add(:password, :blank) if attributes[:password].blank?

    if @user.errors.none? && @user.update(attributes)
      redirect_to new_user_session_path, notice: t('authentication.passwords.updated'), status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_user_by_token
    @token = params[:reset_password_token]
    @user = User.find_by_password_reset_token(@token) if @token.present?
    redirect_to new_user_password_path, alert: t('authentication.passwords.invalid_token') unless @user
  end
end
