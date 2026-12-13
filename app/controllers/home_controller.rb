# トップページを表示する

class HomeController < ApplicationController
  def index
    @food = Food.new

    if params[:search].present?
      @foods = Food.where(
        "name LIKE ?", "%#{params[:search]}%"
      ).order(created_at: :desc)
    else
      @foods = Food.order(created_at: :desc)
    end
  end
end
