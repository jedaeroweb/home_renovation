class Admin::AdminController < ApplicationController
  #load_and_authorize_resource except: [:create]
  load_and_authorize_resource

  def current_ability
    @current_ability ||= AdminAbility.new(current_admin)
  end

  rescue_from CanCan::AccessDenied do |_exception|
    if current_admin
      render file: "#{Rails.root}/public/403.html", status: 403, layout: false
    else
      redirect_to new_admin_session_path, alert: (t('authentication.failure.timeout') if admin_session_timed_out?)
    end
  end

  def layout
    if params[:no_layout]
      false
    else
      if params[:popup]
        'admin/popup'
      else
        'admin/application'
      end
    end
  end
end
