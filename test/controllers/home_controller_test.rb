# トップページのテスト。


require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "登録した食材がトップページに表示される" do
    get root_url
    assert_response :success
    assert_select "form[action=?] input[name=?]", foods_path, "food[name]"

    post foods_url, params: { food: { name: "牛乳" } }
    assert_redirected_to root_url
    follow_redirect!
    assert_select "td", text: "牛乳"
  end

  test "入力した数量・期限・保存場所が一覧に表示される" do
    get root_url
    %w[name quantity unit expires_on location].each do |field|
      assert_select "form [name=?]", "food[#{field}]"
    end

    post foods_url, params: { food: { name: "牛乳", quantity: "2", unit: "本", expires_on: "2026-12-20", location: "冷蔵" } }
    follow_redirect!
    assert_select "td", text: "2本"
    assert_select "td", text: "2026/12/20"
    assert_select "td", text: "冷蔵"
  end

  test "食材名が空なら登録されない" do
    assert_no_difference("Food.count") do
      post foods_url, params: { food: { name: "" } }
    end
    assert_response :unprocessable_content
  end

  test "一覧の削除ボタンから食材を削除できる" do
    food = Food.create!(name: "牛乳")

    get root_url
    assert_select "form[action=?][data-turbo-confirm]", food_path(food) do
      assert_select "input[name=_method][value=delete]"
      assert_select "button", text: "削除"
    end

    assert_difference("Food.count", -1) do
      delete food_url(food)
    end
    assert_redirected_to root_url
    follow_redirect!
    assert_select "p", text: "食材を削除しました"
    assert_select "td", text: "牛乳", count: 0
  end
end
