class User < ApplicationRecord
  has_many :requests, dependent: :destroy
  has_secure_password

  enum :role, { student: 0, staff: 1, admin: 2 }, validate: true

  normalizes :email, with: ->(e) { e.strip.downcase }
  normalizes :student_id, :staff_id, with: ->(v) { v.presence&.strip }

  validates :first_name, :last_name, :email, :sex, :born_date, presence: true
  validates :email, uniqueness: { case_sensitive: false }
  validates :password, length: { minimum: 6 }, if: -> { new_record? || !password.nil? }

  validates :student_id, presence: true, uniqueness: true, if: :student?
  validates :student_year, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true

  validates :staff_id, presence: true, uniqueness: true, if: -> { staff? || admin? }
  validates :facility, presence: true, if: :staff?
end
