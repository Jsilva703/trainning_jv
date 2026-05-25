ENV["RAILS_ENV"] ||= "test"

require File.expand_path("../config/environment", __dir__)
require "rspec/rails"

RSpec.configure do |config|
  config.use_transactional_fixtures = false
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!

  config.before(:each) do
    next unless defined?(ActiveRecord::Base)

    ActiveRecord::Base.connection

    [
      AuditLog,
      EventLog,
      CommunityPost,
      GroupMembership,
      Group,
      SessionLog,
      PlannedSession,
      TrainingWeek,
      DailyRecommendation,
      DailyCheckin,
      IntegrationAccount,
      OrganizationMembership,
      Organization,
      AthleteProfile,
      User
    ].each(&:delete_all)
  rescue ActiveRecord::ConnectionNotEstablished, PG::ConnectionBad
    nil
  end
end
