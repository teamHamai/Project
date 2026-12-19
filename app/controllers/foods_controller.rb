# 食材(Food)の一覧・詳細・登録・編集・削除を行う

class FoodsController < ApplicationController
  # 各アクションの前に、対象の食材を@foodに入れる
  before_action :set_food, only: %i[ show edit update destroy use buy ]
  # 「使った」「買った」の前に、入力された数を@amountに入れる
  before_action :set_amount, only: %i[ use buy ]

  # GET /foods or /foods.json
  # 画面はトップページに集約したので、HTMLではトップページへ移す
  def index
    @foods = Food.all
    respond_to do |format|
      format.html { redirect_to root_path }
      format.json
    end
  end

  # GET /foods/1 or /foods/1.json
  def show
    respond_to do |format|
      format.html { redirect_to root_path }
      format.json
    end
  end

  # GET /foods/new
  def new
    @food = Food.new
  end

  # GET /foods/1/edit
  # 編集フォームはトップページの一覧の上に出す
  def edit
    redirect_to root_path(edit: @food)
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
        format.html { redirect_to root_path, notice: "食材を更新しました", status: :see_other }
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
      format.html { redirect_back_or_to root_path, notice: "食材を削除しました", status: :see_other }
      format.json { head :no_content }
    end
  end

  # 「使った」ボタン。入力された数だけ数量を減らす
  # PATCH /foods/1/use
  def use
    quantity = @food.quantity || 0 # 数量が未入力の食材は0として扱う

    if quantity < @amount
      # 在庫より多く使おうとしたときは、数量を変えずに知らせる
      redirect_back_or_to root_path, alert: "数量が足りません。"
    elsif quantity == @amount
      # ちょうど使い切ったときは、一覧から食材を消す
      @food.destroy!
      redirect_back_or_to root_path, notice: "食材を使い切りました！"
    else
      @food.update!(quantity: quantity - @amount)
      redirect_back_or_to root_path, notice: "食材を使いました！"
    end
  end

  # 「買った」ボタン。入力された数だけ数量を増やす
  # PATCH /foods/1/buy
  def buy
    @food.update!(quantity: (@food.quantity || 0) + @amount)
    redirect_back_or_to root_path, notice: "食材を追加しました！"
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_food
      @food = Food.find(params.expect(:id))
    end

    # 画面の数字入力欄(params[:amount])を、計算できる数にして@amountに入れる
    def set_amount
      # 空欄なら1にする。to_dは小数を誤差なく計算できる形(BigDecimal)への変換
      @amount = (params[:amount].presence || 1).to_d

      # 0以下、数字以外(to_dで0になる)、無限大は受け付けない。ここでredirectするとuse・buyは実行されない
      redirect_back_or_to root_path, alert: "0より大きい数を入力してください。" unless @amount.positive? && @amount.finite?
    end

    # Only allow a list of trusted parameters through.
    def food_params
      params.expect(food: [ :name, :quantity, :unit, :expires_on, :location ])
    end
end
