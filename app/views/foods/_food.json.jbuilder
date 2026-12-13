json.extract! food, :id, :name, :quantity, :unit, :expires_on, :location, :created_at, :updated_at
json.url food_url(food, format: :json)
