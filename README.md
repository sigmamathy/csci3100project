# CSC3100 Project

This repository is for CUHK CSCI3100 project assignment only.

**Final Membership:** MA, King Sum (SID 1155234403)

**Topic:** Option B

**AI Usage:** Google Gemini is used to assist coding.

## Version

The ruby version is set to >=3.3.0 in the Gemfile.
```
source "https://rubygems.org"
ruby '>=3.3.0'
```

## User Stories

* **Search and filter lost item.** As a student. I want to filter available lost items by item type and facility. So that I can find my lost item easier.

* **Accept or decline a claim request.** As a facility staff member. I want to review student claim requests. So that the lost items can be returned to the right owners. 

* **Upload a new lost item.** As a facility staff member. I want to upload a new lost item found in my facility. So that the item can be appeared on the search page.

## Features

* **Session-based login and logout system.** Users are divided into three roles: `student`, `staff` and `admin`, each role has different capabilities and limitations. Direct URL access without login or attempting to bypass roles are disallowed to protect security and ensure the operation work as intended.

* **Lost item search & filtering.** Every users can view all `opened` (aka not claimed) lost items in the `/search` page. Include filter and sort options for easier searching. Detail information can be viewed by clicking at the item cards.

* **Submit claim request or delete item.** Students can submit their own claims on a certain item by providing appropriate reason(s) and uploading evidence (image, optional). Staffs and admins can delete items from the item list, but a staff can only delete items uploaded by the same facility of theirs.

* **View claim request records.** Students can see all their own submitted claim requests and its status in the `/records` page. Both staffs and admins can see all request records from all students, except a staff can only see requests that involves lost items from their own facility. Filter and sort options are also included for easier navigation.

* **Accept or decline pending request.** Staffs and admins can view detail information about the request user, the requested item and the request message by clicking at the record cards. A staff or an admin can also accpet or decline a pending request, then the item will be marked as `closed` and can no longer can be viewed on the `/search` page. If the request is accepted, then any other request that involves the same item will be automatically declined to ensure only one successful claim per item. If a user decline a request, they will have to provide a reason why the request is declined and the declined user will be able to see the decline reason. Admins can also delete any request records at any moment, regardless of its status.

* **Lost item upload.** Both staffs and admins can upload a lost item and its detail information to the server in the `/upload` page. Staff can only upload lost item from their facility. The uploaded item can be then seen on the `/search` page. Students are not allowed to access the `/upload` page.

## Limitations

* Automatic notification system is not supported. Users will not be notified by claim request status updates (`accepted` or `declined`).

* The webpage is designed for laptop/desktop browser and may be broken on phone browser.

## Setup

Install ruby dependencies with `bundler`, then prepare the database schema and load the table seeds.

```
bundle install
bundle exec rails db:prepare db:seed
```
## Run

Start the Rails server using the command:

```
bundle exec bin/rails server
```

Then open `http://localhost:3000` in your browser will direct you to the login page. You can use the following test accounts to login.

### Test Accounts

Students:

* ID: `1155123456`, password: `password123`

* ID: `1155123457`, password: `password222`

Staffs:

* ID: `STF001`, password: `staff456`

* ID: `STF002`, password: `staff555`

Admin:

* ID: `ADM001`, password: `admin789`

## Testing

Run all the tests through `cucumber` at once:

```
bundle exec cucumber
```

Or run each features one by one, for example:

```
bundle exec cucumber features/filter_lost_items.feature
bundle exec cucumber features/review_cliam_request.feature
bundle exec cucumber features/upload_lost_item.feature
```

Each of these `.feature` file correspond to the user stories described in [User Stories](#user-stories), and is located in the `features/` directory. 
