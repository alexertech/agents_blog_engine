require "application_system_test_case"

class BlogFlowTest < ApplicationSystemTestCase
  test "visitor reads a post and leaves a comment" do
    # Start at the root (index)
    visit root_url
    assert_text "A Published Post"

    # Click through to the post
    click_on "A Published Post"
    assert_current_path post_path(posts(:published))
    assert_text "A Published Post"

    # Fill in and submit the comment form
    fill_in "Your name", with: "System Tester"
    fill_in "Comment", with: "This is a system test comment."
    click_on "Post comment"

    # Should redirect back to the post with the comment visible
    assert_current_path post_path(posts(:published))
    assert_text "Comment added"
    assert_text "System Tester"
    assert_text "This is a system test comment."
  end
end
