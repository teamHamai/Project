# トップページを表示する

class HomeController < ApplicationController
  def index
    @food = Food.new
    @sort = params[:sort] == "newest" ? "newest" : "expiration" # sortが新しい順か期限順か
    @foods = @sort == "newest" ? Food.newest : Food.by_expiration

    if params[:search].present?
      @foods = @foods.where("name LIKE ?", "%#{params[:search]}%")
    end
  end
end
