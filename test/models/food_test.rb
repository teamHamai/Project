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

  test "にんじんには本をデフォルト単位として設定する" do
    food = Food.new(name: "にんじん")

    assert food.valid?
    assert_equal "本", food.unit
  end

  test "にんじんでも明示した単位は変更しない" do
    food = Food.new(name: "にんじん", unit: "個")

    assert food.valid?
    assert_equal "個", food.unit
  end

  test "食材名ごとのデフォルト単位を設定する" do
    {
      "牛乳" => "mL",
      "卵" => "個",
      "豚肉" => "g",
      "牛肉" => "g",
      "鶏肉" => "g",
      "玉ねぎ" => "個"
    }.each do |name, unit|
      food = Food.new(name: name)

      assert food.valid?
      assert_equal unit, food.unit, name
    end
  end
end
