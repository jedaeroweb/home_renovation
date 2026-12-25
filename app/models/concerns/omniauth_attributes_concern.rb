module OmniauthAttributesConcern
  extend ActiveSupport::Concern

  class_methods do
    # SNS 에서 받은 이메일은 이미 확인된 것으로 보고 인증 메일을 보내지 않는다.
    def create_from_omniauth(params)
      user = new(
        email: params['info']['email'].presence || "dummy#{SecureRandom.hex(10)}@dummy.com",
        name: params['info']['name'],
        password: SecureRandom.base58(24)
      )
      user.skip_confirmation!
      user.save
      user
    end
  end
end
