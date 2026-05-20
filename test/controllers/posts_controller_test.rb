require "test_helper"

class PostsControllerTest < ActionDispatch::IntegrationTest
  test "GET /posts returns 200" do
    get root_url
    assert_response :success
  end

  test "index shows only published posts" do
    get root_url
    assert_select "h2", text: /A Published Post/
    assert_select "h2", text: /A Draft Post/, count: 0
    assert_select "h2", text: /A Future Post/, count: 0
  end

  test "GET /posts/:slug returns 200 for a published post" do
    get post_url(posts(:published))
    assert_response :success
  end

  test "GET /posts/:slug returns 404 for a non-existent slug" do
    get post_url("no-such-post")
    assert_response :not_found
  end

  test "show renders the post title" do
    get post_url(posts(:published))
    assert_select "h1", text: /A Published Post/
  end

  test "show does not require authentication" do
    get post_url(posts(:published))
    assert_response :success
  end

  test "index does not require authentication" do
    get root_url
    assert_response :success
  end
end
