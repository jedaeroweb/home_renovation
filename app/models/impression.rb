class Impression < ApplicationRecord
  belongs_to :impressionable, polymorphic: true, optional: true
end
