require "test_helper"

class MarkdownHelperTest < ActionView::TestCase
  include MarkdownHelper

  test "renders a heading" do
    html = render_markdown("# Hello")
    assert_includes html, "<h1>"
    assert_includes html, "Hello"
  end

  test "renders a bullet list" do
    html = render_markdown("- item one\n- item two")
    assert_includes html, "<ul>"
    assert_includes html, "<li>"
  end

  test "renders a code fence" do
    html = render_markdown("```ruby\nputs 'hi'\n```")
    assert_includes html, "<code>"
  end

  test "renders a link" do
    html = render_markdown("[Rails](https://rubyonrails.org)")
    assert_includes html, "href=\"https://rubyonrails.org\""
    assert_includes html, "Rails"
  end

  test "neutralises a raw script tag in the body" do
    html = render_markdown("<script>alert('xss')</script>")
    assert_not_includes html, "<script>"
    assert_not_includes html, "alert('xss')"
  end

  test "neutralises javascript: href" do
    html = render_markdown("[click me](javascript:alert(1))")
    assert_not_includes html, "javascript:"
  end

  test "returns empty string for blank input" do
    assert_equal "", render_markdown("")
    assert_equal "", render_markdown(nil)
  end
end
