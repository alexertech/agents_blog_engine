require "test_helper"

class CommentsControllerTest < ActionDispatch::IntegrationTest
  test "POST /posts/:post_slug/comments creates a valid comment and redirects" do
    p = posts(:published)
    assert_difference "Comment.count", 1 do
      post post_comments_url(p),
        params: { comment: { author_name: "Tester", body: "A fine post indeed." } }
    end
    assert_redirected_to post_url(p)
    follow_redirect!
    assert_match "Comment added", response.body
  end

  test "POST with invalid params re-renders the show view with 422" do
    p = posts(:published)
    post post_comments_url(p),
      params: { comment: { author_name: "", body: "" } }
    assert_response :unprocessable_entity
  end

  test "creating a comment does not require authentication" do
    p = posts(:published)
    post post_comments_url(p),
      params: { comment: { author_name: "Guest", body: "Hello!" } }
    assert_redirected_to post_url(p)
  end
end
