class Session < ApplicationRecord
  LIFETIME = 16.weeks

  belongs_to :user

  scope :active, -> { where(created_at: LIFETIME.ago..) }
end
