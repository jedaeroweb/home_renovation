class AdminSession < ApplicationRecord
  TIMEOUT = 1.day

  belongs_to :admin

  def timed_out?
    updated_at < TIMEOUT.ago
  end

  # 매 요청마다 쓰지 않도록 1분에 한번만 갱신한다.
  def record_activity
    touch if updated_at < 1.minute.ago
  end
end
