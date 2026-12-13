module FoodsHelper
  # カードに出す期限の文字(「あと2日」など)を返す
  def expiration_label(food)
    return "期限なし" if food.expires_on.blank?
    return "期限切れ" if food.expired?

    days = (food.expires_on - Date.current).to_i
    days.zero? ? "今日まで" : "あと#{days}日"
  end
end
