class CreateFoods < ActiveRecord::Migration[8.1]
  def change
    create_table :foods do |t|
      t.string :name
      t.decimal :quantity
      t.string :unit
      t.date :expires_on
      t.string :location

      t.timestamps
    end
  end
end
