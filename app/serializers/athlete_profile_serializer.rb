class AthleteProfileSerializer
  def initialize(profile)
    @profile = profile
  end

  def as_json(*)
    @profile.as_json(except: %i[created_at updated_at])
  end
end
