# nameは必須
class Food < ApplicationRecord
  # 保存場所の選択肢(登録フォームと一覧のタブで使う)
  STORAGE_LOCATIONS = %w[冷蔵 冷凍 野菜室].freeze

  DEFAULT_UNITS = {
    "にんじん" => "本",
    "牛乳" => "mL",
    "卵" => "個",
    "豚肉" => "g",
    "牛肉" => "g",
    "鶏肉" => "g",
    "玉ねぎ" => "個"
  }.freeze

  # 保存場所が空の食材を絞り込むタブの名前(保存される値ではない)
  UNSET_LOCATION = "未設定".freeze

  validates :name, presence: true  # nameは必須
  before_validation :set_default_unit

  # 期限が近い順。期限が未入力の食材は最後に並べる
  scope :by_expiration, -> { order(arel_table[:expires_on].asc.nulls_last, created_at: :desc) }
  # 保存場所で絞り込む。UNSET_LOCATIONなら保存場所が空(NULLか空文字)の食材
  scope :in_location, ->(location) {
    location == UNSET_LOCATION ? where(location: [ nil, "" ]) : where(location: location)
  }
  # 追加が新しい順
  scope :newest, -> { order(created_at: :desc) }

  # 期限切れか(期限当日はまだ期限内)
  def expired?
    expires_on.present? && expires_on < Date.current
  end

  # 期限が今日から3日以内か
  def expiring_soon?
    expires_on.present? && expires_on.between?(Date.current, Date.current + 3)
  end

  private

    def set_default_unit
      return if unit.present?

      self.unit = DEFAULT_UNITS[name.to_s.strip]
    end
end
