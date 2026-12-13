# トップページを表示する

class HomeController < ApplicationController
  def index
    @food = Food.new
    @foods = Food.order(created_at: :desc)
  end
end
