Feature: E.128.3800 - The system shall not show the floating 'Save and then open Data Resolution Pop-up' button for the hidden monitoring status field when a monitoring query is opened from Resolve Issues in the Monitoring QR external module.

  As a REDCap end user
  I want a monitoring query opened from Resolve Issues to load the form without a stray floating button
  So that the button does not cover the page and cannot be used to reach a monitoring query the module keeps hidden

  Scenario: Enable external Module from Control Center
    Given I login to REDCap with the user "Test_Admin"
    When I click on the link labeled "Control Center"
    And I click on the link labeled "Manage"
    Then I should see "External Modules - Module Manager"
    And I click on the button labeled "Disable"
    Then I should see "Disable module?"
    When I click on the button labeled "Disable module"
    Then I should NOT see "Monitoring QR - v1.2.1"
    When I click on the button labeled "Enable a module"
    And I wait for 2 seconds
    Then I should see "Available Modules"
    And I click on the button labeled "Enable" in the row labeled "Monitoring QR"
    And I wait for 1 second
    And I click on the button labeled "Enable"
    Then I should see "Monitoring QR - v1.2.1"

  Scenario: Enable external module in project and raise a monitoring query
    Given I create a new project named "E.128.3800" by clicking on "New Project" in the menu bar, selecting "Practice / Just for fun" from the dropdown, choosing file "fixtures/cdisc_files/ProjectTypes/NonLongitudinal_NonRepeatingInstruments_noDAGs.xml", and clicking the "Create Project" button
    And I click on the second link labeled "Manage"
    Then I should see "External Modules - Project Module Manager"
    And I should NOT see "Monitoring QR - v1.2.1"
    When I click on the button labeled "Enable a module"
    And I click on the button labeled "Enable" in the row labeled "Monitoring QR - v1.2.1"
    Then I should see "Monitoring QR - v1.2.1"

    #ACTION: Enable the Data Resolution Workflow
    Given I click on the link labeled "Setup"
    And I click on the button labeled "Additional customizations"
    And I select "Data Resolution Workflow" on the dropdown field labeled "Enable:"
    Then I click on the button labeled "Save"
    Then I should see "The Data Resolution Workflow has now been enabled!"
    And I click on the button labeled "Close"

    # Adding Test_User2 to DataEntryPI role (can save the form and respond on Resolve Issues)
    Given I click on the link labeled "User Rights"
    When I enter "Test_User2" into the field with the placeholder text of "Assign new user to role"
    And I click on the button labeled "Assign to role"
    And I select "DataEntryPI" on the dropdown field labeled "Select Role" on the role selector dropdown
    When I click on the button labeled "Assign"
    Then I should see "Test User2" within the "DataEntryPI" row of the column labeled "Username" of the User Rights table

    # Adding Test_User4 to Monitor role
    When I enter "Test_User4" into the field with the placeholder text of "Assign new user to role"
    And I click on the button labeled "Assign to role"
    And I select "Monitor" on the dropdown field labeled "Select Role" on the role selector dropdown
    When I click on the button labeled "Assign"
    Then I should see "Test User4" within the "Monitor" row of the column labeled "Username" of the User Rights table

    # ACTION: Import data
    Given I click on the link labeled "Data Import Tool"
    And I upload a "csv" format file located at "fixtures/import_files/NonLongitudinal_NonRepeatingInstruments_noDAGs.csv", by clicking the button near "Select your CSV data file" to browse for the file, and clicking the button labeled "Upload File" to upload the file
    And I should see "Your document was uploaded successfully and is ready for review."
    And I click on the button labeled "Import Data"
    Then I should see "Import Successful!"

    # Configure external module in project
    And I click on the second link labeled "Manage"
    And I click on the button labeled "Configure"
    Then I should see "Configure Module"
    And I enter "_monstat" into the input field labeled "Provide the suffix used to identify the monitoring field on a form"
    And I enter "@ENDPOINT-\w+" into the textarea field labeled "Provide the regex used to identify fields that should be monitored"
    And I select "Monitor" on the dropdown field labeled "What role do monitors use?"
    And I select "DataEntryPI" on the dropdown field labeled "1. What roles do data entry users use?"
    And I select "DataManager" on the dropdown field labeled "What role do data managers use?"
    Then I enter "4" into the input field labeled "Id of monitoring status field meaning 'Not required'"
    And I enter "2" into the input field labeled "Id of monitoring status field meaning 'Requires verification'"
    And I enter "3" into the input field labeled "Id of monitoring status field meaning 'Requires verification due to data change'"
    And I enter "1" into the input field labeled "Id of monitoring status field meaning 'Verification complete'"
    And I enter "5" into the input field labeled "Id of monitoring status field meaning 'Verification in progress'"
    And I select "Always whenever any field is updated" on the dropdown field labeled "A form's monitoring status is automatically set to 'Requires verification due to data change'"
    Then I click on the button labeled "Save"
    And I should see "Monitoring QR - v1.2.1"
    And I logout

    # The monitoring query is raised on the form's monitoring status field (data_types_monstat)
    Given I login to REDCap with the user "Test_User4"
    When I click on the link labeled "My Projects"
    And I click on the link labeled "E.128.3800"
    And I click on the link labeled "Record Status Dashboard"
    Then I should see "Record Status Dashboard (all records)"
    And I click on the icon in the column labeled "Data Types" and the row labeled "2"
    Then I should see "Monitor query status: NONE"
    When I enter "Please check the name" in the column "Query to raise" for the field "ptname"
    And I click on the button labeled "Raise monitor query"
    Then I should see "Monitor query status: OPEN"
    And I logout

  # The Resolve Issues record link carries &fldfocus=data_types_monstat. REDCap focuses that field 500 ms after
  # the form loads; the module hides the field, so without the fix REDCap shows its floating
  # "Save and then open Data Resolution Pop-up" button at the top-left of the page, over the REDCap logo
  Scenario: Opening a monitoring query from Resolve Issues does not show the floating Data Resolution button
    Given I login to REDCap with the user "Test_User2"
    When I click on the link labeled "My Projects"
    And I click on the link labeled "E.128.3800"
    And I click on the link labeled "Resolve Issues"
    Then I should see "Data Resolution Dashboard"
    And I should see "data_types_monstat"
    When I open the record from the Resolve Issues row for the field "data_types_monstat"
    Then I should see "Data Types"
    And I should NOT see the floating Data Resolution save button
    And I logout

  Scenario: Disable external module
    Given I login to REDCap with the user "Test_Admin"
    When I click on the link labeled "Control Center"
    And I click on the link labeled "Manage"
    Then I should see "External Modules - Module Manager"
    And I click on the button labeled "Disable"
    Then I should see "Disable module?"
    When I click on the button labeled "Disable module"
    Then I should NOT see "Monitoring QR - v1.2.1"
    And I logout
