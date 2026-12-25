# 조회수 기능
module Impressionable
  extend ActiveSupport::Concern

  included do
    has_many :impressions, as: :impressionable, dependent: :delete_all
  end

  # 같은 IP 의 중복 조회는 한번으로 센다.
  def view_count
    impressions.distinct.count(:ip_address)
  end
end
