User.find_or_create_by!(email: "student1@example.com") do |u|
  u.role = :student
  u.first_name = "Alice"
  u.last_name = "Chan"
  u.student_id = "1155123456"
  u.student_year = 2
  u.sex = "F"
  u.born_date = Date.new(2005, 4, 12)
  u.password = "password123"
end

User.find_or_create_by!(email: "staff1@example.com") do |u|
  u.role = :staff
  u.first_name = "Bob"
  u.last_name = "Wong"
  u.staff_id = "STF001"
  u.sex = "M"
  u.born_date = Date.new(1988, 9, 3)
  u.password = "password123"
end

User.find_or_create_by!(email: "admin1@example.com") do |u|
  u.role = :admin
  u.first_name = "Grace"
  u.last_name = "Lee"
  u.staff_id = "ADM001"
  u.sex = "F"
  u.born_date = Date.new(1985, 1, 20)
  u.password = "password123"
end
