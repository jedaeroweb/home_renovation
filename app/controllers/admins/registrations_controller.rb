# 관리자 본인 정보 수정. 관리자 가입은 제공하지 않는다.
class Admins::RegistrationsController < ApplicationController
  layout 'admin/login'

  before_action :authenticate_admin!
  before_action :set_admin

  def edit
    @admin.build_admin_picture unless @admin.admin_picture
  end

  def update
    if @admin.update(admin_params)
      redirect_to admin_path, notice: t('authentication.registrations.updated'), status: :see_other
    else
      @admin.build_admin_picture unless @admin.admin_picture
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_admin
    @admin = Admin.find(current_admin.id)
  end

  # password_challenge 가 항상 있어야 현재 비밀번호를 검사한다.
  def admin_params
    params.require(:admin).permit(:name, :email, :password_challenge, admin_picture_attributes: [:id, :picture]).with_defaults(password_challenge: '')
  end
end
