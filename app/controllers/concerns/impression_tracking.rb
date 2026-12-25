# 상세 페이지 조회 기록
module ImpressionTracking
  extend ActiveSupport::Concern

  BOT_PATTERN = /bot|yahoo|slurp|google|msn|crawler|spider/i

  class_methods do
    def track_impressions(type: controller_name.classify)
      after_action(only: :show) { record_impression(type) }
    end
  end

  private

  def record_impression(type)
    return unless response.successful?
    return if BOT_PATTERN.match?(request.user_agent.to_s)

    Impression.create!(
      impressionable_type: type,
      impressionable_id: params[:id],
      user_id: current_user&.id,
      controller_name: controller_name,
      action_name: action_name,
      request_hash: request.uuid,
      session_hash: session.id&.private_id,
      ip_address: request.remote_ip,
      referrer: request.referer,
      params: request.filtered_parameters.except('controller', 'action', 'id').presence&.to_json&.truncate(150)
    )
  end
end
