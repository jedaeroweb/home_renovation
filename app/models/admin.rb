class Admin < ActiveRecord::Base
  include Authenticatable

  has_many :sessions, class_name: 'AdminSession', dependent: :destroy
  has_one :admin_picture, dependent: :destroy
  has_one :role_admin
  has_one :role, through: :role_admin
  has_many :admin_login_log, dependent: :destroy
  accepts_nested_attributes_for :admin_picture, allow_destroy: true

  validates_length_of :name, within: 1..60

  def role?(role)
    unless self.role.present?
      return false
    end

    if self.role.role==role.to_s
      return true
    else
      return false
    end
  end
end
