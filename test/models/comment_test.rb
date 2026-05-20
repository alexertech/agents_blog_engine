require "test_helper"

class CommentTest < ActiveSupport::TestCase
  def valid_comment
    Comment.new(post: posts(:published), author_name: "Alice", body: "Great post!")
  end

  test "is valid with all required fields" do
    assert valid_comment.valid?
  end

  test "is invalid without author_name" do
    comment = valid_comment
    comment.author_name = ""
    assert_not comment.valid?
    assert_includes comment.errors[:author_name], "can't be blank"
  end

  test "is invalid without body" do
    comment = valid_comment
    comment.body = ""
    assert_not comment.valid?
    assert_includes comment.errors[:body], "can't be blank"
  end

  test "is invalid when author_name exceeds 60 characters" do
    comment = valid_comment
    comment.author_name = "A" * 61
    assert_not comment.valid?
    assert_includes comment.errors[:author_name], "is too long (maximum is 60 characters)"
  end

  test "is invalid when body exceeds 2000 characters" do
    comment = valid_comment
    comment.body = "x" * 2001
    assert_not comment.valid?
    assert_includes comment.errors[:body], "is too long (maximum is 2000 characters)"
  end

  test "is valid when author_name is exactly 60 characters" do
    comment = valid_comment
    comment.author_name = "A" * 60
    assert comment.valid?
  end

  test "is valid when body is exactly 2000 characters" do
    comment = valid_comment
    comment.body = "x" * 2000
    assert comment.valid?
  end

  test "belongs to a post" do
    assert_equal posts(:published), comments(:alice_on_published).post
  end
end
