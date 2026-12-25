require "test_helper"

class ImpressionTest < ActionDispatch::IntegrationTest
  BROWSER = "Mozilla/5.0 (X11; Linux x86_64) Firefox/140.0"

  setup { @notice = Notice.create!(title: "공지", notice_content_attributes: { content: "내용" }) }

  def visit(ip: "1.1.1.1", agent: BROWSER, **params)
    get notice_path(@notice, **params), headers: { "REMOTE_ADDR" => ip, "User-Agent" => agent }
  end

  test "조회수는 IP 별로 한번만 센다" do
    2.times { visit }
    visit(ip: "2.2.2.2")
    assert_equal 3, @notice.impressions.count
    assert_equal 2, @notice.view_count
  end

  test "검색봇과 실패한 요청은 기록하지 않는다" do
    visit(agent: "Googlebot/2.1")
    get notice_path(id: 0), headers: { "User-Agent" => BROWSER }
    assert_equal 0, Impression.count
  end

  test "목록은 기록하지 않고 긴 파라미터는 잘라서 저장한다" do
    get notices_path, headers: { "User-Agent" => BROWSER }
    assert_equal 0, Impression.count
    visit(q: "a" * 500)
    assert_equal 150, Impression.last.params.length
  end

  test "삭제하면 조회 기록도 삭제된다" do
    visit
    @notice.destroy!
    assert_equal 0, Impression.count
  end
end
