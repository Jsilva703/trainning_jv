module Api
  module V1
    module Community
      class GroupsController < ApplicationController
        def index
          groups = Group.order(created_at: :desc).limit(50)
          render json: groups.map { |group| serialize(group) }
        end

        def show
          render json: serialize(Group.find(params[:id]))
        end

        def create
          group = Group.create!(group_params.merge(owner: current_user))
          group.group_memberships.create!(user: current_user, role: "owner")

          render json: serialize(group), status: :created
        end

        def join
          group = Group.find(params[:group_id])
          group.group_memberships.find_or_create_by!(user: current_user)

          render json: serialize(group)
        end

        private

        def group_params
          params.permit(:name, :description, :focus, :organization_id)
        end

        def serialize(group)
          {
            id: group.id,
            name: group.name,
            description: group.description,
            focus: group.focus,
            members_count: group.group_memberships.count,
            joined: group.users.exists?(current_user.id)
          }
        end
      end
    end
  end
end
