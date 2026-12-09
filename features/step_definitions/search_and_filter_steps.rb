Given("the following lost items exist:") do |table|
  table.hashes.each do |row|
    LostItem.create!(
      item_name: row["item_name"],
      facility: row["facility"],
      item_type: row["item_type"],
      status: row["status"],
      date: Date.parse(row["date"])
    )
  end
end

Given("I am logged in as {string} with role {string} and password {string}") do |id, role, password|
  visit login_path
  choose role
  fill_in "Student ID or Staff ID", with: id
  fill_in "Password", with: password
  click_button "Log In"
end

Given("I am on the search page") do
  visit search_path
end

When("I select {string} from {string}") do |option, field|
  select option, from: field
end

When("I click {string}") do |button_text|
  click_button button_text
end

Then(/(.*) seed items should exist/) do |n_seeds|
  expect(LostItem.count).to eq n_seeds.to_i
end

Then("I should see {string}") do |text|
  expect(page).to have_content(text)
end

Then("I should not see {string}") do |text|
  expect(page).not_to have_content(text)
end
