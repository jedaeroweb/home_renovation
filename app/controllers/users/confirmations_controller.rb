class Users::ConfirmationsController < ApplicationController
  layout 'user/login'

  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_user_confirmation_path, alert: t('authentication.failure.rate_limited') }

  # 인증 메일 재발송
  def new
  end

  def create
    User.find_for_confirmation(params.require(:user).permit(:email)[:email])&.resend_confirmation_instructions

    redirect_to new_user_session_path, notice: t('authentication.confirmations.send_paranoid_instructions'), status: :see_other
  end

  # 인증 메일의 링크
  def show
    user = User.find_by(confirmation_token: params[:confirmation_token].to_s) if params[:confirmation_token].present?

    if user&.confirm
      redirect_to user_signed_in? ? root_path : new_user_session_path, notice: t('authentication.confirmations.confirmed')
    else
      flash.now[:alert] = user ? user.errors.full_messages.to_sentence : t('authentication.confirmations.invalid_token')
      render :new, status: :unprocessable_content
    end
  end
end
