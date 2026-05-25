require "rails_helper"

RSpec.describe DailyLoop::FatigueScoreCalculator do
  it "classifies a recovered athlete as low risk" do
    checkin = build_checkin(energy_level: 5, sleep_quality: 5, fatigue_level: 1, muscle_soreness: 1, stress_level: 1, motivation_level: 5)

    calculator = described_class.new(checkin)

    expect(calculator.call).to be_between(0, 34)
    expect(calculator.risk_level).to eq("low")
  end

  it "classifies poor recovery and high fatigue as high risk" do
    checkin = build_checkin(energy_level: 1, sleep_quality: 1, fatigue_level: 5, muscle_soreness: 5, stress_level: 5, motivation_level: 1)

    calculator = described_class.new(checkin)

    expect(calculator.call).to be_between(65, 100)
    expect(calculator.risk_level).to eq("high")
  end

  def build_checkin(attributes)
    Struct.new(
      :energy_level,
      :sleep_quality,
      :fatigue_level,
      :muscle_soreness,
      :stress_level,
      :motivation_level,
      keyword_init: true
    ).new(attributes)
  end
end
