class User < ApplicationRecord
  include Authenticatable
  include EmailConfirmable
  include OmniauthAttributesConcern

  attr_accessor :remember_me

  before_create :default_values
  has_many :sessions, dependent: :destroy
  has_many :ads, dependent: :destroy
  has_many :orders, dependent: :destroy
  has_many :user_authentications, dependent: :destroy
  has_one :user_address, dependent: :destroy
  has_one :user_picture, dependent: :destroy
  has_one :user_content, dependent: :destroy
  has_one :company, dependent: :destroy

  validates_length_of :name, within: 0..60, allow_blank: true

  accepts_nested_attributes_for :user_content, allow_destroy: true
  accepts_nested_attributes_for :user_picture, allow_destroy: true
  accepts_nested_attributes_for :user_address, allow_destroy: true
  accepts_nested_attributes_for :user_authentications, allow_destroy: true

  private

  def default_values
    self.name ||= '#'+SecureRandom.uuid
  end
end
