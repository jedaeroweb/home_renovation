class Users::RegistrationsController < ApplicationController
  layout 'user/login'

  before_action :redirect_signed_in_user, only: [:new, :create]
  before_action :authenticate_user!, only: [:edit, :update, :destroy]
  before_action :set_user, only: [:edit, :update, :destroy]

  def new
    @user = User.new
    @user.build_user_picture
  end

  def create
    @user = User.new(sign_up_params)

    if @user.save
      redirect_to root_path, notice: t('authentication.registrations.signed_up_but_unconfirmed'), status: :see_other
    else
      @user.build_user_picture unless @user.user_picture
      render :new, status: :unprocessable_content
    end
  end

  def edit
    build_nested
  end

  def update
    if @user.update(account_update_params)
      key = @user.pending_reconfirmation? ? :update_needs_confirmation : :updated
      redirect_to root_path, notice: t(key, scope: 'authentication.registrations'), status: :see_other
    else
      build_nested
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @user.destroy!
    sign_out_all
    redirect_to root_path, notice: t('authentication.registrations.destroyed'), status: :see_other
  end

  private

  def set_user
    @user = User.find(current_user.id)
  end

  def build_nested
    @user.build_user_picture unless @user.user_picture
    @user.build_user_address unless @user.user_address
  end

  def sign_up_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation, :phone, user_picture_attributes: [:picture], user_address_attributes: [:postcode, :address, :address_detail])
  end

  def account_update_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation, :phone, user_picture_attributes: [:id, :picture], user_address_attributes: [:id, :postcode, :address, :address_detail])
  end
end
