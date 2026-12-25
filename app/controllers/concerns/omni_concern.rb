module OmniConcern
  extend ActiveSupport::Concern

  private

  def create
    auth_params = request.env['omniauth.auth']
    provider = AuthenticationProvider.find_or_create_by!(name: auth_params.provider)
    authentication = provider.user_authentications.find_by(uid: auth_params.uid)

    if authentication
      sign_in_with_omniauth(authentication.user)
    elsif user_signed_in?
      connect_social_account(auth_params, provider)
    else
      sign_up_with_omniauth(auth_params, provider)
    end
  end

  def sign_in_with_omniauth(user)
    sign_in_user(user)
    redirect_to after_sign_in_path, status: :see_other
  end

  def connect_social_account(auth_params, provider)
    SocialAccount.get_provider_account(current_user.id, provider.id).first_or_create(
      user_id: current_user.id,
      authentication_provider_id: provider.id,
      token: auth_params.dig('credentials', 'token'),
      secret: auth_params.dig('credentials', 'secret')
    )
    redirect_to my_path
  end

  def sign_up_with_omniauth(auth_params, provider)
    user = User.create_from_omniauth(auth_params)

    if user.persisted?
      UserAuthentication.create_from_omniauth(auth_params, user, provider)
      sign_in_with_omniauth(user)
    else
      redirect_to new_user_registration_path, alert: user.errors.full_messages.first
    end
  end
end
