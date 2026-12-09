Feature: Accept or decline a claim request

  As a facility staff member
  So that the lost items can be returned to the right owners
  I want to review student claim requests

Background:

    Given the following users exist:
      | role    | email                | password    | first_name	| last_name | student_id | staff_id | facility            |
      | staff   | staff1@example.com   | password123 | Xiao Ming	| Wong      |            | STF001   | University Library  |
      | student | student1@example.com | password456 | Tai Man      | Chan      | 1155123456 |          |                     |
	  | student | student2@example.com | password789 | David		| Lau       | 1155654321 |          |                     |

    And the following lost items exist:
      | item_name            | facility             | item_type         | status | date       |
      | Black Umbrella       | University Library   | Bottle / Umbrella | opened | 2026-12-01 |
      | USB-C Laptop Charger | Engineering Building | Electronics       | opened | 2026-12-03 |

    And the following claim requests exist:
      | student_email        | item_name            | message                                     | status  | date       |
      | student1@example.com | Black Umbrella       | White sticker on the curved handle.         | pending | 2026-12-02 |
      | student2@example.com | Black Umbrella       | Left near the 2nd floor printer yesterday.  | pending | 2026-12-02 |
      | student1@example.com | USB-C Laptop Charger | 65W Lenovo USB-C adapter with grey tape.    | pending | 2026-12-04 |

    And I am logged in as "STF001" with role "Staff" and password "password123"
	Then 2 seed items should exist
	And 3 seed requests should exist

  Scenario: Viewing only claim requests for the staff member's assigned facility
    When I visit the records page
    Then I should see "Black Umbrella"
    And I should not see "USB-C Laptop Charger"

  Scenario: Accepting a student's claim request closes the item and declines competing requests
    When I open the claim request by "student1@example.com" for "Black Umbrella"
    Then I should see "White sticker on the curved handle."
    When I click "Accept"
    Then I should see "accepted"
    And the lost item "Black Umbrella" should be "closed"
    And the claim request by "student1@example.com" for "Black Umbrella" should be "accepted"
    And the claim request by "student2@example.com" for "Black Umbrella" should be "declined"

  Scenario: Declining a student's claim request
    When I open the claim request by "student1@example.com" for "Black Umbrella"
    And I fill in "Decline Reason" with "Handle sticker does not match the found item."
    And I click "Decline"
    Then I should see "declined"
    And the claim request by "student1@example.com" for "Black Umbrella" should be "declined"
    And the lost item "Black Umbrella" should be "opened"
