class CreateLostItems < ActiveRecord::Migration[8.1]
  def change
    create_table :lost_items do |t|
      t.string  :facility,  null: false
      t.string  :item_name, null: false
      t.string  :item_type, null: false
      t.date    :date,      null: false
      t.integer :status,    null: false, default: 0

      t.timestamps
    end

    add_index :lost_items, :status
  end
end
