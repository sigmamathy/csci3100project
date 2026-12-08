require "test_helper"

class RequestsControllerTest < ActionDispatch::IntegrationTest
  test "should get show" do
    get requests_show_url
    assert_response :success
  end

  test "should get accept" do
    get requests_accept_url
    assert_response :success
  end

  test "should get decline" do
    get requests_decline_url
    assert_response :success
  end
end
