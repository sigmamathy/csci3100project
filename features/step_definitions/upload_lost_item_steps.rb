Given("I am on the upload page") do
  visit upload_path
end

Then("the {string} field should be disabled and set to {string}") do |field_label, expected_value|
  field = find_field(field_label, disabled: true)
  assert_equal expected_value, field.value
end

When("I attach a valid image file to {string}") do |field_label|
  image_path = Rails.root.join("db/seed_images/sample1.jpg")
  attach_file(field_label, image_path)
end

When("I attach a non-image file to {string}") do |field_label|
  tmp_file = Tempfile.new(["invalid_upload", ".txt"])
  tmp_file.write("This is plain text, not an image.")
  tmp_file.rewind

  attach_file(field_label, tmp_file.path)
end
