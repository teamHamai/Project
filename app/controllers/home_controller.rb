# トップページを表示する

class HomeController < ApplicationController
  def index
    @food = Food.new
    @sort = params[:sort] == "newest" ? "newest" : "expiration" # sortが新しい順か期限順か
    @foods = @sort == "newest" ? Food.newest : Food.by_expiration

    # 保存場所のタブ。選択肢にない値は「すべて」として扱う
    @location = params[:location] if Food::LOCATIONS.include?(params[:location])
    @foods = @foods.where(location: @location) if @location

    if params[:search].present?
      @foods = @foods.where("name LIKE ?", "%#{params[:search]}%")
    end
  end
end
