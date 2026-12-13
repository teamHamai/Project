#nameは必須
class Food < ApplicationRecord
  validates :name, presence: true  #nameは必須
    # 期限が近い順。期限が未入力の食材は最後に並べる
  scope :by_expiration, -> { order(arel_table[:expires_on].asc.nulls_last, created_at: :desc) }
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
end
