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
    assert_select ".food-name", text: "牛乳"
  end

  test "入力した数量・期限・保存場所が一覧に表示される" do
    get root_url
    %w[name quantity unit expires_on location].each do |field|
      assert_select "form [name=?]", "food[#{field}]"
    end

    post foods_url, params: { food: { name: "牛乳", quantity: "2", unit: "本", expires_on: "2026-12-20", location: "冷蔵" } }
    follow_redirect!
    assert_select ".food-quantity", text: "2本"
    assert_select ".food-date", text: "2026/12/20"
    assert_select ".food-location", text: "冷蔵"
  end

  test "にんじんは登録時に本がデフォルト単位になる" do
    assert_difference("Food.count", 1) do
      post foods_url, params: { food: { name: "にんじん" } }
    end

    assert_equal "本", Food.order(created_at: :desc).first.unit
  end

  test "にんじんでも登録時に指定した単位を優先する" do
    assert_difference("Food.count", 1) do
      post foods_url, params: { food: { name: "にんじん", unit: "個" } }
    end

    assert_equal "個", Food.order(created_at: :desc).first.unit
  end

  test "食材名ごとのデフォルト単位で登録できる" do
    {
      "牛乳" => "mL",
      "卵" => "個",
      "豚肉" => "g",
      "牛肉" => "g",
      "鶏肉" => "g",
      "玉ねぎ" => "個"
    }.each do |name, unit|
      post foods_url, params: { food: { name: name } }

      assert_equal unit, Food.order(created_at: :desc).first.unit
    end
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
      assert_select "button[title=?][aria-label=?]", "削除", "牛乳を削除", text: "×"
    end

    assert_difference("Food.count", -1) do
      delete food_url(food)
    end
    assert_redirected_to root_url
    follow_redirect!
    assert_select "p", text: "食材を削除しました"
    assert_select ".food-name", text: "牛乳", count: 0
  end

  test "一覧に数字入力欄と買った・使ったボタンがある" do
    food = Food.create!(name: "牛乳", quantity: 2, unit: "本")

    get root_url
    assert_select "form[action=?]", buy_food_path(food) do
      assert_select "input[type=number][name=amount][value='1'] + span", text: "本"
      assert_select "button", text: "買った"
      assert_select "button[formaction=?]", use_food_path(food), text: "使った"
    end
  end

  test "並び替えの指定に応じて一覧の順番が変わる" do
    Food.delete_all
    Food.create!(name: "期限が近い", expires_on: Date.current + 1, created_at: 3.days.ago)
    Food.create!(name: "期限なし", expires_on: nil, created_at: 2.days.ago)
    Food.create!(name: "期限が遠い", expires_on: Date.current + 10, created_at: 1.day.ago)

    by_expiration = %w[期限が近い 期限が遠い 期限なし]
    newest = %w[期限が遠い 期限なし 期限が近い]

    get root_url
    assert_equal by_expiration, listed_food_names
    assert_select "nav a[href=?]", root_path(sort: "newest"), text: "追加が新しい順"

    get root_url(sort: "newest")
    assert_equal newest, listed_food_names
    assert_select "nav a[href=?]", root_path(sort: "expiration"), text: "期限が近い順"

    # 想定外の値は期限が近い順として扱う
    get root_url(sort: "abc")
    assert_equal by_expiration, listed_food_names
  end

  test "期限に応じてカードの色分けと文字表示が変わる" do
    Food.delete_all
    Food.create!(name: "期限切れ", expires_on: Date.current - 1)
    Food.create!(name: "期限間近", expires_on: Date.current)
    Food.create!(name: "余裕あり", expires_on: Date.current + 4)
    Food.create!(name: "未入力", expires_on: nil)

    get root_url
    cards = css_select(".food-card").to_h { |card| [ card.at_css(".food-name").text, card ] }

    assert_equal "food-card expired", cards["期限切れ"]["class"]
    assert_equal "期限切れ", cards["期限切れ"].at_css(".food-days").text
    assert_equal "food-card expiring-soon", cards["期限間近"]["class"]
    assert_equal "今日まで", cards["期限間近"].at_css(".food-days").text
    assert_equal "food-card", cards["余裕あり"]["class"]
    assert_equal "あと4日", cards["余裕あり"].at_css(".food-days").text
    assert_equal "food-card no-expiration", cards["未入力"]["class"]
    assert_equal "期限なし", cards["未入力"].at_css(".food-days").text
  end

  test "保存場所のタブで一覧を絞り込める" do
    Food.delete_all
    Food.create!(name: "牛乳", location: "冷蔵")
    Food.create!(name: "アイス", location: "冷凍")

    get root_url
    assert_select ".food-name", count: 2
    assert_select ".location-tab", count: 5

    get root_url(location: "冷凍")
    assert_select ".food-name", count: 1, text: "アイス"
    assert_select ".location-tab.active", text: "冷凍"

    get root_url(location: "でたらめ")
    assert_select ".food-name", count: 2
    assert_select ".location-tab.active", text: "すべて"
  end

  test "未設定のタブで保存場所が空の食材だけを表示する" do
    Food.delete_all
    Food.create!(name: "牛乳", location: "冷蔵")
    Food.create!(name: "場所なし")
    Food.create!(name: "空文字", location: "")

    get root_url(location: "未設定")
    assert_select ".location-tab.active", text: "未設定"
    assert_equal %w[場所なし 空文字].sort, listed_food_names.sort
  end

  test "カードの編集リンクから編集ページを開ける" do
    food = Food.create!(name: "卵", quantity: 5, unit: "個", expires_on: Date.current + 5, location: "冷蔵")

    get root_url
    assert_select ".food-card a.edit-link[href=?]", edit_food_path(food)

    # 編集リンクを開くと、一覧の上に編集フォームが出て、一覧も見える
    get root_url(edit: food)
    assert_select "form[action=?] input[name=?][value=?]", food_path(food), "food[name]", "卵"
    assert_select "form[action=?] select[name=?] option[selected]", food_path(food), "food[location]", text: "冷蔵"
    assert_select ".food-card.editing .food-name", text: "卵"

    # 更新するとトップページに戻る
    patch food_url(food), params: { food: { name: "たまご" } }
    assert_redirected_to root_url
    assert_equal "たまご", food.reload.name
  end

  test "使った・買ったの後は、開いていた絞り込み・並び順の画面に戻る" do
    food = Food.create!(name: "卵", quantity: 5, unit: "個", location: "冷蔵")
    back = root_url(sort: "newest", location: "冷蔵")

    patch use_food_url(food), params: { amount: 1 }, headers: { "Referer" => back }
    assert_redirected_to back

    patch buy_food_url(food), params: { amount: 1 }, headers: { "Referer" => back }
    assert_redirected_to back
  end

  test "ページ更新はスクロール位置を保つ設定になっている" do
    get root_url
    assert_select "meta[name=?][content=?]", "turbo-refresh-method", "morph"
    assert_select "meta[name=?][content=?]", "turbo-refresh-scroll", "preserve"
  end

  test "保存場所に応じてカードのクラスと位置が設定される" do
    Food.delete_all
    Food.create!(name: "牛乳", location: "冷蔵")
    Food.create!(name: "冷凍庫の肉", location: "冷凍")
    Food.create!(name: "野菜室の玉ねぎ", location: "野菜室")
    Food.create!(name: "保存場所未入力")

    get root_url

    cards = css_select(".food-card").to_h { |card| [ card.at_css(".food-name").text, card ] }
    assert_includes cards["牛乳"]["class"], "location-refrigerated"
    assert_equal "冷蔵", cards["牛乳"]["data-location"]
    assert_includes cards["冷凍庫の肉"]["class"], "location-frozen"
    assert_equal "冷凍", cards["冷凍庫の肉"]["data-location"]
    assert_includes cards["野菜室の玉ねぎ"]["class"], "location-vegetable"
    assert_equal "野菜室", cards["野菜室の玉ねぎ"]["data-location"]
    assert_equal "", cards["保存場所未入力"]["data-location"]
  end

  private
    # 一覧に並んでいる食材名を上から順に返す
    def listed_food_names
      css_select(".food-card .food-name").map(&:text)
    end
end
