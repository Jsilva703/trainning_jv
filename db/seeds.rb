user = User.find_or_create_by!(email: "founder@example.com") do |u|
  u.name = "Founder Athlete"
  u.password = "password123"
end

user.create_athlete_profile!(
  primary_sport: "running",
  experience_level: "intermediate",
  main_goal: "Build sustainable consistency",
  main_obstacle: "work",
  available_days_per_week: 4,
  preferred_training_windows: ["morning", "evening"],
  work_schedule: { weekdays: "09:00-18:00" },
  typical_sleep_hours: 7.0
) unless user.athlete_profile

group = Group.find_or_create_by!(name: "Consistency Reset", owner: user) do |g|
  g.description = "Grupo inicial para atletas amadores manterem a rotina por 28 dias."
  g.focus = "consistency"
end

group.group_memberships.find_or_create_by!(user: user) do |membership|
  membership.role = "owner"
end
