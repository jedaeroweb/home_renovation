class Users::OmniauthCallbacksController < ApplicationController
  skip_before_action :verify_authenticity_token
  include OmniConcern

  def apple
    create
  end

  def naver
    create
  end

  def facebook
    create
  end

  def twitter
    create
  end

  def google_oauth2
    create
  end

  # 설정되지 않은 SNS 로 요청한 경우
  def passthru
    render status: :not_found, plain: 'Not found. Authentication passthru.'
  end

  def failure
    kind = OmniAuth::Utils.camelize(request.env['omniauth.error.strategy']&.name.to_s)
    reason = request.env['omniauth.error.type'].to_s.humanize
    redirect_to new_user_session_path, alert: t('authentication.omniauth_callbacks.failure', kind: kind, reason: reason)
  end
end
