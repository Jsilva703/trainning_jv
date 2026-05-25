module Api
  module V1
    module Admin
      class IntegrationsController < BaseController
        def index
          accounts = IntegrationAccount.where(user_id: admin_athlete_scope.select(:id)).includes(:user)
          accounts = accounts.where(provider: params[:provider]) if params[:provider].present?
          accounts = accounts.where(sync_status: params[:sync_status]) if params[:sync_status].present?
          accounts = accounts.where("token_expires_at < ?", Time.current) if params[:status] == "expired_tokens"
          accounts = accounts.where("webhook_failures_count > 0") if params[:status] == "webhook_failures"

          render json: {
            data: accounts.order(updated_at: :desc).limit(limit).map { |account| AdminIntegrationAccountSerializer.new(account).as_json }
          }
        end

        private

        def limit
          [[params.fetch(:limit, 50).to_i, 1].max, 100].min
        end
      end
    end
  end
end
