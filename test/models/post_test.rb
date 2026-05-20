require "test_helper"

class PostTest < ActiveSupport::TestCase
  # Validations
  test "is invalid without a title" do
    post = Post.new(body: "some body")
    assert_not post.valid?
    assert_includes post.errors[:title], "can't be blank"
  end

  test "is invalid without a body" do
    post = Post.new(title: "Some Title")
    assert_not post.valid?
    assert_includes post.errors[:body], "can't be blank"
  end

  # Slug generation
  test "generates a slug from the title on create" do
    post = Post.create!(title: "Hello World", body: "content")
    assert_equal "hello-world", post.slug
  end

  test "uses title.parameterize for the slug" do
    post = Post.create!(title: "Rails 8: What's New?", body: "content")
    assert_equal "rails-8-what-s-new", post.slug
  end

  test "appends -2 on first collision" do
    Post.create!(title: "Collision Test", body: "first")
    second = Post.create!(title: "Collision Test", body: "second")
    assert_equal "collision-test-2", second.slug
  end

  test "appends -3 on second collision" do
    Post.create!(title: "Triple Clash", body: "first")
    Post.create!(title: "Triple Clash", body: "second")
    third = Post.create!(title: "Triple Clash", body: "third")
    assert_equal "triple-clash-3", third.slug
  end

  # to_param
  test "to_param returns slug" do
    post = posts(:published)
    assert_equal post.slug, post.to_param
  end

  # Scope :published
  test "published scope includes posts with published_at in the past" do
    assert_includes Post.published, posts(:published)
  end

  test "published scope excludes draft posts (nil published_at)" do
    assert_not_includes Post.published, posts(:draft)
  end

  test "published scope excludes future-dated posts" do
    assert_not_includes Post.published, posts(:future)
  end

  test "published scope orders newest first" do
    older = Post.create!(title: "Older Post", body: "x", published_at: 3.days.ago)
    newer = Post.create!(title: "Newer Post", body: "x", published_at: 1.day.ago)
    published = Post.published.to_a
    newer_index = published.index(newer)
    older_index = published.index(older)
    assert newer_index < older_index, "newer post should appear before older post"
  end

  # XSS neutralisation in markdown helper (tested via helper, not model)
  test "Post body can store a script tag as plain text (sanitization happens in helper)" do
    post = Post.create!(title: "XSS Test", body: "<script>alert('xss')</script>")
    assert_equal "<script>alert('xss')</script>", post.body
  end
end
