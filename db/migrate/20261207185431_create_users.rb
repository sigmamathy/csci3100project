class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.integer :role, null: false, default: 0
      t.string  :first_name, null: false
      t.string  :last_name, null: false
      t.string  :email, null: false
      t.string  :student_id
      t.string  :staff_id
      t.string  :sex, null: false
      t.date    :born_date, null: false
      t.integer :student_year
      t.string  :password_digest, null: false

      t.timestamps
    end

    add_index :users, :email, unique: true
    add_index :users, :student_id, unique: true, where: "student_id IS NOT NULL"
    add_index :users, :staff_id, unique: true, where: "staff_id IS NOT NULL"
  end
end
