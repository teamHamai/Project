# FoodsControllerのテスト。

require "test_helper"

class FoodsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @food = foods(:one)
  end

  test "一覧ページはトップページへ移る" do
    get foods_url
    assert_redirected_to root_url
  end

  test "should get new" do
    get new_food_url
    assert_response :success
  end

  test "should create food" do
    assert_difference("Food.count") do
      post foods_url, params: { food: { expires_on: @food.expires_on, location: @food.location, name: @food.name, quantity: @food.quantity, unit: @food.unit } }
    end

    assert_redirected_to root_url
  end

  test "詳細ページはトップページへ移る" do
    get food_url(@food)
    assert_redirected_to root_url
  end

  test "編集ページはトップページの編集フォームへ移る" do
    get edit_food_url(@food)
    assert_redirected_to root_url(edit: @food)
  end

  test "should update food" do
    patch food_url(@food), params: { food: { expires_on: @food.expires_on, location: @food.location, name: @food.name, quantity: @food.quantity, unit: @food.unit } }
    assert_redirected_to root_url
  end

  test "should destroy food" do
    assert_difference("Food.count", -1) do
      delete food_url(@food)
    end

    assert_redirected_to root_url
  end

  test "使った数だけ数量が減る" do
    @food.update!(quantity: 300)

    patch use_food_url(@food), params: { amount: "200" }

    assert_redirected_to root_url
    assert_equal 100, @food.reload.quantity
  end

  test "小数でも誤差なく数量が減る" do
    @food.update!(quantity: 0.3)

    patch use_food_url(@food), params: { amount: "0.1" }

    assert_equal BigDecimal("0.2"), @food.reload.quantity
  end

  test "ちょうど使い切ると食材が削除される" do
    @food.update!(quantity: 300)

    assert_difference("Food.count", -1) do
      patch use_food_url(@food), params: { amount: "300" }
    end
    assert_equal "食材を使い切りました！", flash[:notice]
  end

  test "在庫より多く使おうとすると数量は変わらない" do
    @food.update!(quantity: 300)

    patch use_food_url(@food), params: { amount: "400" }

    assert_equal 300, @food.reload.quantity
    follow_redirect!
    assert_select "p", text: "数量が足りません。"
  end

  test "買った数だけ数量が増える" do
    @food.update!(quantity: 3)

    patch buy_food_url(@food), params: { amount: "2.5" }

    assert_redirected_to root_url
    assert_equal 5.5, @food.reload.quantity
  end

  test "数量が未入力の食材は0として扱う" do
    @food.update!(quantity: nil)

    patch use_food_url(@food), params: { amount: "1" }
    assert_nil @food.reload.quantity
    assert_equal "数量が足りません。", flash[:alert]

    patch buy_food_url(@food), params: { amount: "2" }
    assert_equal 2, @food.reload.quantity
  end

  test "増減する数が空欄なら1として扱う" do
    @food.update!(quantity: 3)

    patch use_food_url(@food), params: { amount: "" }
    assert_equal 2, @food.reload.quantity

    patch buy_food_url(@food), params: { amount: "" }
    assert_equal 3, @food.reload.quantity
  end

  test "0以下や数字以外は受け付けない" do
    @food.update!(quantity: 3)

    %w[0 -1 abc Infinity].each do |amount|
      [ use_food_url(@food), buy_food_url(@food) ].each do |url|
        patch url, params: { amount: amount }

        assert_equal 3, @food.reload.quantity, "#{amount}で数量が変わった"
        assert_equal "0より大きい数を入力してください。", flash[:alert]
      end
    end
  end
end
