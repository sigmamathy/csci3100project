Given("the following users exist:") do |table|
  table.hashes.each do |row|
    attrs = {
      role: row["role"],
      email: row["email"],
      password: row["password"],
      first_name: row["first_name"],
      last_name: row["last_name"],
      sex: row["role"] == "staff" ? "M" : "F",
      born_date: row["role"] == "staff" ? Date.new(1988, 9, 3) : Date.new(2005, 4, 12)
    }

    if row["role"] == "student"
      attrs[:student_id] = row["student_id"]
      attrs[:student_year] = 2
    else
      attrs[:staff_id] = row["staff_id"]
      attrs[:facility] = row["facility"].presence
    end

    User.create!(attrs)
  end
end

Given("the following claim requests exist:") do |table|
  table.hashes.each do |row|
    student = User.find_by!(email: row["student_email"])
    item = LostItem.find_by!(item_name: row["item_name"])

    Request.create!(
      user: student,
      item: item,
      message: row["message"],
      status: row["status"],
      date: Date.parse(row["date"])
    )
  end
end

When("I visit the records page") do
  visit records_path
end

When("I open the claim request by {string} for {string}") do |student_email, item_name|
  student = User.find_by!(email: student_email)
  item = LostItem.find_by!(item_name: item_name)
  request = Request.find_by!(user: student, item: item)

  visit review_request_path(request)
end

When("I fill in {string} with {string}") do |field, value|
  fill_in field, with: value
end

Then(/(.*) seed requests should exist/) do |n_seeds|
  expect(Request.count).to eq n_seeds.to_i
end

Then("the lost item {string} should be {string}") do |item_name, expected_status|
  item = LostItem.find_by!(item_name: item_name)
  assert_equal expected_status, item.status
end

Then("the claim request by {string} for {string} should be {string}") do |student_email, item_name, expected_status|
  student = User.find_by!(email: student_email)
  item = LostItem.find_by!(item_name: item_name)
  request = Request.find_by!(user: student, item: item)

  assert_equal expected_status, request.status
end
