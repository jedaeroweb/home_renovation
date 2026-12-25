require "test_helper"

class UserAuthenticationTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  PASSWORD = "secret12"

  setup do
    @user = User.new(email: "user@example.com", name: "사용자", password: PASSWORD, phone: "010")
    @user.skip_confirmation!
    @user.save!
  end

  def login(email: "user@example.com", password: PASSWORD, **extra)
    post user_session_path, params: { user: { email: email, password: password, **extra } }
  end

  test "로그인과 로그아웃" do
    login(email: " USER@example.com ")
    assert_redirected_to root_path
    assert_equal 1, @user.reload.sign_in_count
    assert_equal "127.0.0.1", @user.current_sign_in_ip

    get my_path
    assert_response :success

    get destroy_user_session_path
    assert_redirected_to root_path
    assert_equal 0, Session.count
    get my_path
    assert_redirected_to new_user_session_path
  end

  test "devise 로 만든 비밀번호로 로그인" do
    @user.update_columns(password_digest: BCrypt::Password.create("devise-pass", cost: 12).to_s)
    login(password: "devise-pass")
    assert_redirected_to root_path
  end

  test "잘못된 비밀번호와 빈 값" do
    login(password: "wrong")
    assert_response :unprocessable_content
    login(email: "", password: "")
    assert_response :unprocessable_content
    assert_equal 0, Session.count
  end

  test "로그인 후 원래 페이지로 돌아간다" do
    get my_path
    login
    assert_redirected_to my_path
  end

  test "기억하기를 선택할 때만 쿠키가 유지된다" do
    login(remember_me: "0")
    assert_no_match(/user_session_id=[^\n]*expires/i, Array(response.headers["Set-Cookie"]).join("\n"))
    get destroy_user_session_path
    login(remember_me: "1")
    assert_match(/user_session_id=[^\n]*expires/i, Array(response.headers["Set-Cookie"]).join("\n"))

    travel(17.weeks) { get my_path }
    assert_redirected_to new_user_session_path
  end

  test "가입 후 이메일을 인증해야 로그인된다" do
    perform_enqueued_jobs do
      post user_registration_path, params: { user: { email: "new@example.com", password: PASSWORD, password_confirmation: PASSWORD, phone: "010" } }
    end
    assert_redirected_to root_path

    login(email: "new@example.com")
    assert_response :unprocessable_content

    mail = ActionMailer::Base.deliveries.last
    assert_equal ["new@example.com"], mail.to
    get mail.body.to_s[/href="([^"]+)"/, 1]
    assert_redirected_to new_user_session_path

    login(email: "new@example.com")
    assert_redirected_to root_path
  end

  test "가입 검증 오류" do
    assert_no_difference "User.count" do
      post user_registration_path, params: { user: { email: "user@example.com", password: "123", password_confirmation: "456" } }
    end
    assert_response :unprocessable_content
  end

  test "가입할 때 관리 항목은 지정할 수 없다" do
    post user_registration_path, params: { user: { email: "new@example.com", password: PASSWORD, password_confirmation: PASSWORD, confirmed_at: Time.current, point: 999_999 } }
    user = User.find_by!(email: "new@example.com")
    assert_nil user.confirmed_at
    assert_equal 3000, user.point
  end

  test "이메일 변경은 인증 후에 적용된다" do
    login
    perform_enqueued_jobs { put user_registration_path, params: { user: { name: "새이름", email: "changed@example.com" } } }
    assert_equal ["새이름", "user@example.com", "changed@example.com"], @user.reload.values_at(:name, :email, :unconfirmed_email)
    assert_equal ["changed@example.com"], ActionMailer::Base.deliveries.last.to

    get user_confirmation_path(confirmation_token: @user.confirmation_token)
    assert_equal ["changed@example.com", nil], @user.reload.values_at(:email, :unconfirmed_email)

    get user_confirmation_path(confirmation_token: @user.confirmation_token)
    assert_response :unprocessable_content
  end

  test "인증 메일 재발송" do
    pending = User.create!(email: "pending@example.com", password: PASSWORD)
    assert_enqueued_emails(1) { post user_confirmation_path, params: { user: { email: pending.email } } }
    assert_enqueued_emails(0) { post user_confirmation_path, params: { user: { email: @user.email } } }
    get user_confirmation_path
    assert_response :unprocessable_content
  end

  test "비밀번호 재설정" do
    @user.sessions.create!
    perform_enqueued_jobs { post user_password_path, params: { user: { email: @user.email } } }
    link = CGI.unescapeHTML(ActionMailer::Base.deliveries.last.body.to_s[/href="([^"]+)"/, 1])
    token = Rack::Utils.parse_query(URI(link).query)["reset_password_token"]
    get link
    assert_response :success

    put user_password_path, params: { reset_password_token: token, user: { password: "", password_confirmation: "" } }
    assert_response :unprocessable_content
    put user_password_path, params: { reset_password_token: token, user: { password: "changed12", password_confirmation: "changed12" } }
    assert_redirected_to new_user_session_path
    assert_equal 0, @user.sessions.count

    get link
    assert_redirected_to new_user_password_path
    login(password: "changed12")
    assert_redirected_to root_path
  end

  test "없는 이메일로 재설정을 요청해도 같은 응답을 준다" do
    assert_enqueued_emails(0) { post user_password_path, params: { user: { email: "none@example.com" } } }
    assert_redirected_to new_user_session_path
  end

  test "회원 탈퇴" do
    login
    delete user_registration_path
    assert_redirected_to root_path
    assert_not User.exists?(@user.id)
    assert_equal 0, Session.count
  end

  test "JSON 에 인증 정보가 포함되지 않는다" do
    assert_empty @user.as_json.keys & Authenticatable::PRIVATE_ATTRIBUTES
  end

  test "SNS 로그인" do
    OmniAuth.config.test_mode = true
    OmniAuth.config.mock_auth[:facebook] = OmniAuth::AuthHash.new(provider: "facebook", uid: "1", info: { email: "sns@example.com", name: "SNS" }, credentials: { token: "t" })

    assert_enqueued_emails(0) do
      assert_difference(["User.count", "UserAuthentication.count"], 1) { get user_facebook_omniauth_callback_path }
    end
    assert_redirected_to root_path
    get my_path
    assert_response :success

    get destroy_user_session_path
    assert_no_difference("User.count") { get user_facebook_omniauth_callback_path }
    assert_redirected_to root_path

    get destroy_user_session_path
    OmniAuth.config.mock_auth[:facebook] = OmniAuth::AuthHash.new(provider: "facebook", uid: "2", info: { email: @user.email }, credentials: {})
    get user_facebook_omniauth_callback_path
    assert_redirected_to new_user_registration_path

    OmniAuth.config.mock_auth[:facebook] = :invalid_credentials
    get user_facebook_omniauth_callback_path
    assert_redirected_to new_user_session_path
  ensure
    OmniAuth.config.mock_auth.delete(:facebook)
    OmniAuth.config.test_mode = false
  end
end
