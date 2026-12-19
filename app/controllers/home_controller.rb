# トップページを表示する

class HomeController < ApplicationController
  def index
    # ?edit=IDが付いていれば、その食材を編集するフォームを出す。見つからなければ登録フォーム
    @editing = Food.find_by(id: params[:edit])
    @food = @editing || Food.new
    @sort = params[:sort] == "newest" ? "newest" : "expiration" # sortが新しい順か期限順か
    @foods = @sort == "newest" ? Food.newest : Food.by_expiration

    # 保存場所のタブ。選択肢にない値は「すべて」として扱う
    @location = params[:location] if (Food::STORAGE_LOCATIONS + [ Food::UNSET_LOCATION ]).include?(params[:location])
    @foods = @foods.in_location(@location) if @location

    if params[:search].present?
      @foods = @foods.where("name LIKE ?", "%#{params[:search]}%")
    end
  end
end
