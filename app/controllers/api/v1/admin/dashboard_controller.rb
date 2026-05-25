module Api
  module V1
    module Admin
      class DashboardController < BaseController
        def show
          athletes = admin_athlete_scope.includes(:athlete_profile, :daily_checkins, :integration_accounts)
          today = Date.current
          active_since = today - 7.days

          AuditLogger.log(
            "admin.dashboard.viewed",
            actor: current_user,
            organization: current_organization,
            request: request
          )

          render json: {
            data: {
              athletes_active: athletes.joins(:daily_checkins).where(daily_checkins: { checked_on: active_since..today }).distinct.count,
              average_streak: average_streak(athletes),
              checkins_today: DailyCheckin.where(user_id: athletes.select(:id), checked_on: today).count,
              onboarding_completion: onboarding_completion(athletes),
              athletes_without_activity: athletes.where.not(id: DailyCheckin.where(checked_on: active_since..today).select(:user_id)).count,
              strava_connected_accounts: IntegrationAccount.strava.where(user_id: athletes.select(:id)).count
            }
          }
        end

        private

        def average_streak(athletes)
          ids = athletes.limit(200).pluck(:id)
          return 0 if ids.empty?

          streaks = User.where(id: ids).map do |user|
            DailyLoop::WeeklyContextBuilder.new(user: user, date: Date.current).call[:checkin_streak]
          end

          (streaks.sum.to_f / streaks.size).round(1)
        end

        def onboarding_completion(athletes)
          total = athletes.count
          return { completed: 0, total: 0, percentage: 0 } if total.zero?

          completed = athletes.joins(:athlete_profile).where.not(
            athlete_profiles: {
              primary_sport: [nil, ""],
              experience_level: [nil, ""],
              main_goal: [nil, ""],
              main_obstacle: [nil, ""]
            }
          ).count

          { completed: completed, total: total, percentage: ((completed.to_f / total) * 100).round }
        end
      end
    end
  end
end
