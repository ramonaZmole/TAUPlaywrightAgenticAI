Feature: Contact form validation
  The contact form accepts only values that meet the stated field rules.

  Background:
    Given I am using the contact form in an approved test environment

  # Scenario-001
  @P0 @needs-PO
  Scenario: Submit a valid contact request
    Given I enter a valid name, email, phone number, subject, and message
    When I select "Submit"
    Then the contact request is accepted
    And I see the product-approved success confirmation

  # Scenario-002
  @P1
  Scenario Outline: Enforce inclusive Phone length boundaries
    Given all other contact fields contain valid values
    And I enter a Phone value containing <length> characters
    When I submit the contact form
    Then the Phone value is <outcome>

    Examples:
      | length | outcome  |
      | 10     | rejected |
      | 11     | accepted |
      | 21     | accepted |
      | 22     | rejected |

  # Scenario-003
  @P1
  Scenario Outline: Enforce inclusive Subject length boundaries
    Given all other contact fields contain valid values
    And I enter a Subject containing <length> characters
    When I submit the contact form
    Then the Subject value is <outcome>

    Examples:
      | length | outcome  |
      | 4      | rejected |
      | 5      | accepted |
      | 100    | accepted |
      | 101    | rejected |

  # Scenario-004
  @P1
  Scenario Outline: Enforce inclusive Message length boundaries
    Given all other contact fields contain valid values
    And I enter a Message containing <length> characters
    When I submit the contact form
    Then the Message value is <outcome>

    Examples:
      | length | outcome  |
      | 19     | rejected |
      | 20     | accepted |
      | 2000   | accepted |
      | 2001   | rejected |

  # Scenario-005
  @P1
  Scenario Outline: Accept well-formed Email and reject malformed Email
    Given all other contact fields contain valid values
    And I enter "<email>" as the Email
    When I submit the contact form
    Then the Email value is <outcome>

    Examples:
      | email                    | outcome  |
      | alex+booking@example.com | accepted |
      | alex@example.co.uk       | accepted |
      | alex                     | rejected |
      | alex@                    | rejected |
      | alex@@example.com        | rejected |

  # Scenario-006
  @P2 @needs-PO
  Scenario: Apply the approved required-field policy
    Given I leave each contact field blank in turn
    When I submit the contact form
    Then each field is accepted or rejected according to the product-approved required-field policy

  # Scenario-007
  @P2 @needs-PO
  Scenario: Apply the approved whitespace and trimming policy
    Given I enter whitespace-only and padded values in the contact fields
    When I submit the contact form
    Then values are validated according to the product-approved trimming and whitespace policy

  # Scenario-008
  @P2 @needs-PO
  Scenario: Apply the approved Phone character policy
    Given I enter phone values containing international prefixes, spaces, and punctuation
    When I submit the contact form
    Then each Phone value is handled according to the product-approved character and normalization policy

  # Scenario-009
  @P1 @needs-PO
  Scenario: Expose an accessible name for Message
    Given I navigate the contact form using a keyboard or assistive technology
    When I reach the Message textarea
    Then its accessible name identifies it as the Message field

  # Scenario-010
  @P2 @needs-PO
  Scenario: Count Unicode characters and message line breaks consistently
    Given I enter Message values containing multi-code-point characters and line breaks
    When I submit values at the agreed length boundaries
    Then character counts follow the product-approved counting policy
