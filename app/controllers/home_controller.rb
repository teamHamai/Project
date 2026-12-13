# トップページを表示する

class HomeController < ApplicationController
  def index
    @sort = params[:sort] == "newest" ? "newest" : "expiration" #sortが新しい順か期限順か
    @foods = @sort == "newest" ? Food.newest : Food.by_expiration
    @foods = Food.order(created_at: :desc) 
  end
end
