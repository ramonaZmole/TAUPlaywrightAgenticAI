# Contact Form Testing Strategy

## Scope and evidence

Target: `https://automationintesting.online/`, homepage contact form, inspected with Playwright MCP on 17 December 2026. This is a requirements-based test plan, not a result of submitting a message. Do not execute submission scenarios against production; use an approved test environment or a stubbed contact endpoint.

The supplied validation requirements are treated as inclusive character-count limits. The plan does not assume whether other fields are mandatory or what success/error UX should look like.

## Confirmed requirements

| Field | Stated rule | Boundary interpretation |
|---|---|---|
| Phone | Between 11 and 21 characters | 11 and 21 accepted; 10 and 22 rejected |
| Subject | Between 5 and 100 characters | 5 and 100 accepted; 4 and 101 rejected |
| Email | Must be a well-formed email address | A valid address is accepted; malformed addresses are rejected |
| Message | Between 20 and 2000 characters | 20 and 2000 accepted; 19 and 2001 rejected |

## Live DOM observations

- The homepage contains a single-column contact form below the location section and above the footer. At a 1280 × 720 browser viewport, its rendered box is approximately 686 × 570 CSS pixels; reaching it requires scrolling. The page navigation includes a Contact link (`/#contact`).
- Visual order is **Name**, **Email**, **Phone**, **Subject**, **Message**, **Submit**. The first four controls are `input` elements; Email is `type=email`, Phone is `type=tel`, and the others are text inputs. Message is a `textarea` with `id=description`.
- Name, Email, Phone, and Subject are associated with labels. The Message text is rendered separately and the textarea has no associated label in the DOM (`labels` is empty), which is an accessibility gap to resolve.
- No field is marked `required`; no `minlength`, `maxlength`, or `pattern` is present on the contact inputs. Email's `type=email` provides a native syntax hint, but does not make the field required.
- Submit is a `button` with `type=button`, rather than a native submit button. The form has no explicit method and an empty action. Therefore browser-native form submission/constraint validation cannot be assumed; custom client-side or server-side behavior needs verification in a safe test environment.
- The contact controls have IDs but no `name` attributes. Confirm that the application's submit handler sends all intended values; native form serialization would not include unnamed controls.
- The page was inspected in a pristine state. No validation messages, loading state, confirmation, network request, or submit behavior was exercised.

## Requirements gaps and PO/BA questions

Resolve these before treating the affected cases as release acceptance criteria:

1. **Requiredness (P0):** Which fields are mandatory? Is at least one of Email or Phone required, or are both independently optional? Is Name required?
2. **Successful submission (P0):** What constitutes success: API acceptance, email delivery, or both? What confirmation text/state is expected, and should the form clear after success?
3. **Validation feedback (P0):** Should errors appear on blur, on submit, or both? Where should each error appear? Should focus move to the first invalid field, and should valid values remain after rejection?
4. **Phone acceptance (P1):** Does “characters” count spaces, `+`, hyphens, parentheses, and leading/trailing whitespace? Are digits-only, international numbers, and non-ASCII digits supported? Is input trimmed or normalized before counting?
5. **Length semantics (P1):** Are limits applied before or after trimming? How are whitespace-only values treated? Does “character” mean UTF-16 code units, Unicode code points, or user-perceived grapheme clusters? How are newlines counted in Message?
6. **Email definition (P1):** Which formats must be accepted (plus tags, subdomains, internationalized addresses/domains)? Is there an email length limit? Should whitespace be trimmed? “Well-formed” needs a product-approved validation policy.
7. **Over-limit UX (P1):** Should users be prevented from typing beyond a limit, or may they type freely and receive an error on submit? Must over-limit content be rejected rather than silently truncated?
8. **Operational behavior (P2):** What should happen on timeout/server failure, double-click/retry, or duplicate submissions? Should entered data be retained?
9. **Accessibility (P1):** Should Message be programmatically labeled (recommended), and what keyboard, screen-reader, and error-announcement behavior is required?
10. **Data handling (P2):** What are the privacy, retention, and logging rules for submitted contact details and message content?

## Prioritized regression structure

| Priority | Scenario IDs | Coverage | Readiness |
|---|---|---|---|
| **P0 — critical paths** | Scenario-001 | Submit a valid contact request through the real test integration and observe success | Blocked on the success contract in question 2 |
| **P1 — functional variations** | Scenario-002–005 | Inclusive/exclusive Phone, Subject, and Message limits; valid and malformed Email examples | Rules are supplied; execute on test environment |
| **P1 — accessibility** | Scenario-009 | Message has an accessible name and can be reached/used by keyboard | Confirm acceptance standard with PO/BA |
| **P2 — edge/negative paths** | Scenario-006–008 | Requiredness, whitespace, phone formatting, Unicode/newline counting | Pending product decisions 1, 4, and 5 |
| **P2 — resilience** | Not yet specified | Network failure, duplicate click/retry, and data retention | Pending product decision 8 |

### Execution notes

- Keep all non-target fields populated with valid baseline data when testing one field's range, unless testing requiredness.
- Test boundary values exactly, and verify over-limit input is rejected rather than truncated. Assert both UI feedback and that invalid requests are not sent once the error contract is agreed.
- Use a controlled test endpoint to verify submitted payload values and exactly-once behavior. No live message was sent during this inspection.
- The executable, concise BDD scenarios and their matching IDs are in [`contact-form.feature`](./contact-form.feature).
