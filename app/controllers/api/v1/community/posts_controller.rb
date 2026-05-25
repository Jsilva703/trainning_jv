module Api
  module V1
    module Community
      class PostsController < ApplicationController
        def index
          group = Group.find(params[:group_id])
          posts = group.community_posts.includes(:user).order(created_at: :desc).limit(50)

          render json: posts.map { |post| serialize(post) }
        end

        def create
          group = Group.find(params[:group_id])
          post = group.community_posts.create!(post_params.merge(user: current_user))

          render json: serialize(post), status: :created
        end

        private

        def post_params
          params.permit(:kind, :body)
        end

        def serialize(post)
          {
            id: post.id,
            kind: post.kind,
            body: post.body,
            author: UserSerializer.new(post.user).as_json,
            created_at: post.created_at
          }
        end
      end
    end
  end
end
