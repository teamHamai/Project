# 食材(Food)の一覧・詳細・登録・編集・削除を行う

class FoodsController < ApplicationController
  before_action :set_food, only: %i[ show edit update destroy ]

  # GET /foods or /foods.json
  def index
    @foods = Food.all
    if params[:search].present?
    @foods = @foods.where("name LIKE ?", "%#{params[:search]}%")
    end
  end

  # GET /foods/1 or /foods/1.json
  def show
  end

  # GET /foods/new
  def new
    @food = Food.new
  end

  # GET /foods/1/edit
  def edit
  end

  # POST /foods or /foods.json
  def create
    @food = Food.new(food_params)

    respond_to do |format|
      if @food.save
        format.html { redirect_to root_path, notice: "食材を登録しました" }
        format.json { render :show, status: :created, location: @food }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @food.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /foods/1 or /foods/1.json
  def update
    respond_to do |format|
      if @food.update(food_params)
        format.html { redirect_to @food, notice: "Food was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @food }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @food.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /foods/1 or /foods/1.json
  def destroy
    @food.destroy!

    respond_to do |format|
      format.html { redirect_to root_path, notice: "食材を削除しました", status: :see_other }
      format.json { head :no_content }
    end
  end
  def use
     @food = Food.find(params[:id])

     Rails.logger.info "使用前の数量：#{@food.quantity}"

     if @food.quantity.to_f > 1
      @food.update!(quantity: @food.quantity.to_f - 1)
      Rails.logger.info "使用後の数量：#{@food.quantity}"
      redirect_to root_path, notice: "1つ使いました！"

     elsif @food.quantity.to_f == 1
       @food.destroy!
       redirect_to root_path, notice: "食材を使い切りました！"

     else
      redirect_to root_path, notice: "数量が足りません。"
     end
  end
  def buy
   @food = Food.find(params[:id])

   @food.update!(quantity: @food.quantity.to_f + 1)

   redirect_to root_path, notice: "食材を1つ追加しました！"
  end
  private
    # Use callbacks to share common setup or constraints between actions.
    def set_food
      @food = Food.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def food_params
      params.expect(food: [ :name, :quantity, :unit, :expires_on, :location ])
    end
end
