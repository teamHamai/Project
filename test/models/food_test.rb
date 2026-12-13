# Foodモデルのテスト。

require "test_helper"

class FoodTest < ActiveSupport::TestCase
  # 日本時間の午前8時(UTCではまだ前日)に固定し、「今日」が日本の日付で判定されることも確認する
  setup do
    travel_to Time.find_zone("Tokyo").local(2026, 12, 13, 8, 0)
  end

  test "期限が昨日なら期限切れ" do
    food = Food.new(expires_on: "2026-12-12")
    assert food.expired?
    assert_not food.expiring_soon?
  end

  test "期限が今日から3日後までなら期限間近" do
    %w[2026-12-13 2026-12-16].each do |date|
      food = Food.new(expires_on: date)
      assert_not food.expired?, date
      assert food.expiring_soon?, date
    end
  end

  test "期限が4日後ならどちらでもない" do
    food = Food.new(expires_on: "2026-12-17")
    assert_not food.expired?
    assert_not food.expiring_soon?
  end

  test "期限が未入力ならどちらでもない" do
    food = Food.new(expires_on: nil)
    assert_not food.expired?
    assert_not food.expiring_soon?
  end
end
