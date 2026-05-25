module Api
  module V1
    module Admin
      class BaseController < ApplicationController
        before_action :authorize_admin_platform!

        private

        attr_reader :current_organization

        def authorize_admin_platform!
          @current_organization = resolve_organization
          return if tenant_access.admin_platform?

          render_error("forbidden", "Forbidden", :forbidden)
        end

        def tenant_access
          @tenant_access ||= TenantAccess.new(user: current_user, organization: current_organization)
        end

        def admin_athlete_scope
          tenant_access.athlete_scope.where(role: "athlete")
        end

        def resolve_organization
          organization_id = params[:organization_id].presence || request.headers["X-Organization-Id"].presence
          return nil if organization_id.blank?

          Organization.find(organization_id)
        end
      end
    end
  end
end
