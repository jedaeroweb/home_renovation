require "test_helper"

class AdminAuthenticationTest < ActionDispatch::IntegrationTest
  setup { @admin = Admin.create!(email: "admin@example.com", name: "관리자", password: "secret12") }

  def login(password: "secret12")
    post admin_session_path, params: { admin: { email: @admin.email, password: password } }
  end

  test "로그인해야 관리자 페이지를 볼 수 있다" do
    get admin_users_path
    assert_redirected_to new_admin_session_path

    login
    assert_redirected_to admin_path
    assert_equal 1, AdminLoginLog.where(admin: @admin).count
    get admin_users_path
    assert_response :success

    get destroy_admin_session_path
    assert_equal 0, AdminSession.count
    get admin_users_path
    assert_redirected_to new_admin_session_path
  end

  test "잘못된 비밀번호" do
    login(password: "wrong")
    assert_response :unprocessable_content
  end

  test "일반 사용자는 관리자 페이지를 볼 수 없다" do
    user = User.new(email: "user@example.com", password: "secret12")
    user.skip_confirmation!
    user.save!
    post user_session_path, params: { user: { email: user.email, password: "secret12" } }
    get admin_users_path
    assert_redirected_to new_admin_session_path
  end

  test "하루동안 사용하지 않으면 로그아웃된다" do
    login
    travel 23.hours
    get admin_users_path
    assert_response :success
    travel 23.hours
    get admin_users_path
    assert_response :success
    travel 25.hours
    get admin_users_path
    assert_redirected_to new_admin_session_path
    assert_equal I18n.t("authentication.failure.timeout"), flash[:alert]
  end

  test "정보 수정에는 현재 비밀번호가 필요하다" do
    login
    get edit_admin_registration_path
    assert_response :success
    patch admin_registration_path, params: { admin: { name: "변경" } }
    assert_response :unprocessable_content
    patch admin_registration_path, params: { admin: { name: "변경", password_challenge: "secret12" } }
    assert_redirected_to admin_path
    assert_equal "변경", @admin.reload.name
  end
end
