class AddFacilityToUser < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :facility, :string
  end
end
