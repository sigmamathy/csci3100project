student1 = User.find_or_create_by!(email: "student1@example.com") do |u|
  u.role = :student
  u.first_name = "Tai Man"
  u.last_name = "Chan"
  u.student_id = "1155123456"
  u.student_year = 2
  u.sex = "M"
  u.born_date = Date.new(2005, 4, 12)
  u.password = "password123"
end

student2 = User.find_or_create_by!(email: "student2@example.com") do |u|
  u.role = :student
  u.first_name = "Mary"
  u.last_name = "Smith"
  u.student_id = "1155123457"
  u.student_year = 3
  u.sex = "F"
  u.born_date = Date.new(2006, 9, 15)
  u.password = "password222"
end

User.find_or_create_by!(email: "staff1@example.com") do |u|
  u.role = :staff
  u.first_name = "Xiao Ming"
  u.last_name = "Wong"
  u.staff_id = "STF001"
  u.sex = "M"
  u.born_date = Date.new(1988, 9, 3)
  u.password = "staff456"
  u.facility = "Science Centre"
end

User.find_or_create_by!(email: "staff2@example.com") do |u|
  u.role = :staff
  u.first_name = "Xiao Wong"
  u.last_name = "Chueng"
  u.staff_id = "STF002"
  u.sex = "M"
  u.born_date = Date.new(1977, 4, 4)
  u.password = "staff555"
  u.facility = "University Library"
end

User.find_or_create_by!(email: "admin1@example.com") do |u|
  u.role = :admin
  u.first_name = "Yi Xin"
  u.last_name = "Lee"
  u.staff_id = "ADM001"
  u.sex = "F"
  u.born_date = Date.new(1985, 1, 20)
  u.password = "admin789"
end

seed_items = [
  {
    image: "sample1.jpg",
    item_name: "CASIO calculator",
    facility: "University Library",
    item_type: "Books / Stationery",
    date: Date.new(2026, 12, 1),
    status: :opened
  },
  {
    image: "sample2.jpg",
    item_name: "Eraser with sakura pattern",
    facility: "Science Centre",
    item_type: "Books / Stationery",
    date: Date.new(2026, 11, 2),
    status: :closed
  },
  {
    image: "sample3.jpg",
    item_name: "Black pencil case",
    facility: "Science Centre",
    item_type: "Books / Stationery",
    date: Date.new(2026, 9, 7),
    status: :opened
  },
  {
    image: "sample4.jpg",
    item_name: "Purple glasses",
    facility: "Lee Shau Kee Building",
    item_type: "Clothing / Accessories",
    date: Date.new(2026, 8, 1),
    status: :opened
  },
  {
    image: "sample5.jpg",
    item_name: "Black backpack",
    facility: "Sir Run Run Shaw Hall",
    item_type: "Bag / Backpack",
    date: Date.new(2026, 3, 25),
    status: :opened
  },
  {
    image: "sample6.jpg",
    item_name: "Pink Samsung smartphone",
    facility: "University Library",
    item_type: "Electronics",
    date: Date.new(2026, 12, 6),
    status: :opened
  },
  {
    image: "sample7.jpg",
    item_name: "Gray glasses",
    facility: "Sir Run Run Shaw Hall",
    item_type: "Clothing / Accessories",
    date: Date.new(2027, 1, 19),
    status: :opened
  },
  {
    image: "sample8.jpg",
    item_name: "Black ball pen",
    facility: "Science Centre",
    item_type: "Books / Stationery",
    date: Date.new(2026, 12, 31),
    status: :opened
  }
]

created_items = {}

seed_items.each do |attrs|
  lost_item = LostItem.find_or_create_by!(
    item_name: attrs[:item_name],
    facility: attrs[:facility],
    date: attrs[:date]
  ) do |item|
    item.item_type = attrs[:item_type]
    item.status = attrs[:status]
  end

  image_path = Rails.root.join("db/seed_images", attrs[:image])
  if File.exist?(image_path) && !lost_item.item_picture.attached?
    lost_item.item_picture.attach(
      io: File.open(image_path),
      filename: attrs[:image],
      content_type: "image/jpeg"
    )
  else
    warn "Warning: #{image_path} not found" unless File.exist?(image_path)
  end
  created_items[attrs[:item_name]] = lost_item
end

seed_requests = [
  {
    user: student1,
    item: created_items["CASIO calculator"],
    message: "There is a white sticker on the back that says my name.",
    status: :pending,
    date: Date.new(2026, 12, 2),
    decline_reason: nil,
    evidence_image: "evidence1.jpg"
  },
  {
    user: student1,
    item: created_items["Black backpack"],
    message: "There is a water bottle in the backpack.",
    status: :declined,
    date: Date.new(2026, 12, 3),
    decline_reason: "Not enough evidence to prove the claim.",
    evidence_image: nil
  },
  {
    user: student1,
    item: created_items["Black ball pen"],
    message: "I dropped it on the floor.",
    status: :pending,
    date: Date.new(2026, 12, 8),
    decline_reason: nil,
    evidence_image: nil
  },
  {
    user: student2,
    item: created_items["Black ball pen"],
    message: "I left it on my desk.",
    status: :pending,
    date: Date.new(2026, 12, 9),
    decline_reason: nil,
    evidence_image: nil
  },
  {
    user: student2,
    item: created_items["Eraser with sakura pattern"],
    message: "I wrote my name under the eraser.",
    status: :accepted,
    date: Date.new(2026, 12, 9),
    decline_reason: nil,
    evidence_image: nil
  },
]

seed_requests.each do |attrs|
  next if attrs[:user].blank? || attrs[:item].blank?

  req = Request.find_or_create_by!(
    user: attrs[:user],
    item: attrs[:item],
    status: attrs[:status]
  ) do |r|
    r.message = attrs[:message]
    r.date = attrs[:date]
    r.decline_reason = attrs[:decline_reason]
  end

  if attrs[:evidence_image].present? && !req.evidence.attached?
    evidence_path = Rails.root.join("db/seed_images", attrs[:evidence_image])
    if File.exist?(evidence_path)
      req.evidence.attach(
        io: File.open(evidence_path),
        filename: attrs[:evidence_image],
        content_type: "image/jpeg"
      )
    end
  end
end
