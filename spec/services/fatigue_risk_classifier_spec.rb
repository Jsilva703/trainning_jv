require "rails_helper"

RSpec.describe FatigueRiskClassifier do
  it "classifies high fatigue risk" do
    risk = described_class.new(
      energy_level: 1,
      sleep_quality: 1,
      stress_level: 5,
      muscle_soreness: 5
    ).call

    expect(risk).to eq("high")
  end
end
