class PostsController < ApplicationController
  allow_unauthenticated_access

  def index
    @posts = Post.published
  end

  def show
    @post = Post.find_by!(slug: params[:slug])
    @post.comments.load
    @comment = @post.comments.new
  end
end
