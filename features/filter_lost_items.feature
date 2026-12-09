Feature: Search and filter lost item

  As a student
  So that I can find my lost item easier
  I want to filter available lost items by item type and facility

Background:

    Given the following users exist:
      | role    | email                | password    | first_name	| last_name | student_id | staff_id | facility |
      | student | student1@example.com | password123 | Tai Man      | Chan      | 1155123456 |          |          |

    And the following lost items exist:
      | item_name             | facility            | item_type         | status | date       |
      | Black Umbrella        | University Library  | Bottle / Umbrella | opened | 2026-12-01 |
      | USB-C Laptop Charger  | Science Centre      | Electronics       | opened | 2026-12-03 |
      | Wireless Earbuds Case | University Library  | Electronics       | opened | 2026-12-06 |
	  | Hardcover Notebook    | Science Centre      | Books / Stationery| closed | 2026-12-08 |

    And I am logged in as "1155123456" with role "Student" and password "password123"
    And I am on the search page
	Then 4 seed items should exist

  Scenario: Viewing all available lost items by default
    Then I should see "Black Umbrella"
    And I should see "USB-C Laptop Charger"
    And I should see "Wireless Earbuds Case"
    And I should not see "Hardcover Notebook"

  Scenario: Filtering lost items by facility
    When I select "University Library" from "Facility"
    And I click "Apply"
    Then I should see "Black Umbrella"
    And I should see "Wireless Earbuds Case"
    And I should not see "USB-C Laptop Charger"

  Scenario: Filtering lost items by item type
    When I select "Electronics" from "Item Type"
    And I click "Apply"
    Then I should see "USB-C Laptop Charger"
    And I should see "Wireless Earbuds Case"
    And I should not see "Black Umbrella"

  Scenario: Filtering lost items by both facility and item type
    When I select "University Library" from "Facility"
    And I select "Electronics" from "Item Type"
    And I click "Apply"
    Then I should see "Wireless Earbuds Case"
    And I should not see "Black Umbrella"
    And I should not see "USB-C Laptop Charger"
