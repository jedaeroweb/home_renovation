# 구글 애드센스 (layouts/_ad). 운영 환경이면 항상 실제 광고가 나온다
module AdsenseHelper
  ADSENSE_CLIENT = 'ca-pub-5400903051441488'.freeze
  ADSENSE_SLOT = '8412654331'.freeze

  def adsense?
    Rails.env.production?
  end

  # 메인 화면은 배너 자리(home/index)에 직접 넣으므로 레이아웃에서는 뺀다
  def adsense_below_header?
    controller_path != 'home'
  end
end
