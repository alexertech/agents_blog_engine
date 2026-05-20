require "test_helper"

module Admin
  class PostsControllerTest < ActionDispatch::IntegrationTest
    # Unauthenticated access
    test "GET /admin/posts redirects unauthenticated user to sign-in" do
      get admin_posts_url
      assert_redirected_to new_session_url
    end

    test "GET /admin/posts/new redirects unauthenticated user to sign-in" do
      get new_admin_post_url
      assert_redirected_to new_session_url
    end

    # Authenticated access
    test "GET /admin/posts returns 200 when signed in" do
      sign_in_as users(:one)
      get admin_posts_url
      assert_response :success
    end

    test "admin index lists all posts" do
      sign_in_as users(:one)
      get admin_posts_url
      assert_select "td", text: /A Published Post/
    end

    test "admin can create a new post" do
      sign_in_as users(:one)
      assert_difference "Post.count", 1 do
        post admin_posts_url, params: {
          post: { title: "Admin Created Post", body: "Content here.", published_at: Time.current.iso8601 }
        }
      end
      assert_redirected_to admin_posts_url
    end

    test "admin cannot create post with missing title" do
      sign_in_as users(:one)
      post admin_posts_url, params: { post: { title: "", body: "Content." } }
      assert_response :unprocessable_entity
    end

    test "admin can update a post" do
      sign_in_as users(:one)
      p = posts(:published)
      patch admin_post_url(id: p.id), params: { post: { title: "Updated Title", body: p.body } }
      assert_redirected_to admin_posts_url
      assert_equal "Updated Title", p.reload.title
    end

    test "admin can delete a post" do
      sign_in_as users(:one)
      p = posts(:draft)
      assert_difference "Post.count", -1 do
        delete admin_post_url(id: p.id)
      end
      assert_redirected_to admin_posts_url
    end
  end
end
