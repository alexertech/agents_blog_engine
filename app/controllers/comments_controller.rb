class CommentsController < ApplicationController
  allow_unauthenticated_access

  def create
    @post = Post.find_by!(slug: params[:post_slug])
    @comment = @post.comments.new(comment_params)

    if @comment.save
      redirect_to post_path(@post), notice: "Comment added."
    else
      @post.comments.load
      render "posts/show", status: :unprocessable_entity
    end
  end

  private

  def comment_params
    params.require(:comment).permit(:author_name, :body)
  end
end
