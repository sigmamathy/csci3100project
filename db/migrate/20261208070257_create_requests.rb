class CreateRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :requests do |t|
      t.references :user, null: false, foreign_key: true
      t.references :lost_item, null: false, foreign_key: true
      t.string     :message, null: false
      t.integer    :status, null: false, default: 0
      t.date       :date, null: false
      t.string     :decline_reason

      t.timestamps
    end

    add_index :requests, [ :user_id, :lost_item_id, :status ]
  end
end
