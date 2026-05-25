class TenantAccess
  STAFF_ROLES = %w[owner coach support].freeze

  def initialize(user:, organization: nil)
    @user = user
    @organization = organization
  end

  def global_admin?
    user&.admin?
  end

  def organization_staff?
    organization_membership&.role.in?(STAFF_ROLES)
  end

  def admin_platform?
    global_admin? || organization_staff?
  end

  def athlete_scope
    return User.all if global_admin?
    return organization.users if organization_staff?

    User.where(id: user.id)
  end

  def can_access_user?(target_user)
    return true if global_admin?
    return true if target_user.id == user.id
    return false unless organization_staff?

    organization.users.exists?(id: target_user.id)
  end

  private

  attr_reader :user, :organization

  def organization_membership
    return nil unless user && organization

    @organization_membership ||= user.organization_memberships.find_by(organization: organization)
  end
end
