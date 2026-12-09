Feature: Upload a new lost item

  As a facility staff member
  I want to upload a new lost item found in my facility
  So that the item can appear on the search page

Background:

    Given the following users exist:
      | role  | email              | password    | first_name | last_name | student_id | staff_id | facility           |
      | staff | staff1@example.com | password123 | Bob        | Wong      |            | STF001   | University Library |

    And I am logged in as "STF001" with role "Staff" and password "password123"
    And I am on the upload page

  Scenario: Facility dropdown is locked to the staff member's assigned facility
    Then the "Facility" field should be disabled and set to "University Library"

  Scenario: Uploading a valid lost item makes it appear on the search page
    When I fill in "Item Name" with "Blue Hydro Flask"
    And I select "Bottle / Umbrella" from "Item Type"
    And I attach a valid image file to "Item Picture"
    And I click "Upload"
    Then I should see "Lost item uploaded successfully."
    When I am on the search page
    Then I should see "Blue Hydro Flask"
    And I should see "University Library"

  Scenario: Rejecting a non-image file upload
    When I fill in "Item Name" with "Red Scarf"
    And I select "Clothing / Accessories" from "Item Type"
    And I attach a non-image file to "Item Picture"
    And I click "Upload"
    Then I should see "must be a valid image file"
    When I am on the search page
    Then I should not see "Red Scarf"
