# Skill: Write Tests — Robot Framework

## Purpose

Produce a complete Robot Framework test suite for an implemented feature, covering acceptance criteria and edge cases using keyword-driven test design with SeleniumLibrary.

Output consists of:
- A `.robot` suite file (test cases)
- A `.resource` file (reusable keywords, locators, variables)

**Coverage target:** Every PRD acceptance criterion must have at least one covering test case. Gaps must be documented with explicit justification.

---

## When to Use

Invoked by the QA agent when:
- A `.robot` or `.resource` file is detected in the repository, **or**
- `robotframework` is listed as a dependency (`requirements.txt`, `pyproject.toml`, `setup.cfg`), **or**
- The user explicitly requests Robot Framework tests.

Do not use this skill when:
- No RF infrastructure exists in the project and the user has not requested RF tests — use `write-tests.md` or `write-tests-atdd.md` instead.
- Implementation is not yet complete.

---

## Mode Selection: Mode A vs. Mode B

| Signal | Mode |
|---|---|
| Test framework / locators unknown | **Mode A** — markdown test-case specification only |
| RF infrastructure confirmed, locators available | **Mode B** — executable `.robot` + `.resource` files + Mode A spec |

> Mode B always produces Mode A as well. Mode A output location: `docs/design/` or inline in test summary. Mode B: `.robot` file in project-standard test folder, `.resource` file alongside or in shared `resources/` directory.

---

## Steps

0. **Phase Entry Gate.** Before writing Robot Framework tests, invoke
`.core/skills/shared/resolve-approval.md` for `phase-entry`.

1. **Read the PRD.** Identify all acceptance criteria. Each criterion maps to one or more Robot Framework test cases.

2. **Read the implemented code and/or UI.** Identify:
   - Entry points and pages under test
   - Actions available (clicks, form submissions, navigations)
   - Observable outcomes (page title, element visibility, alert text, URL change)

3. **Detect RF context.** Check for existing `.robot`/`.resource` files in the repository. If found, adapt their naming conventions, folder structure, and resource import patterns — do not invent new conventions when existing ones are present.

4. **Design keyword hierarchy.**
   - **High-level keywords** (test case layer): business-readable, one action per line — e.g., `User Submits Login Form With Valid Credentials`
   - **Low-level keywords** (resource layer): SeleniumLibrary calls, locators, wait strategies
   - Keep test cases readable without knowing the implementation details

5. **Write `.resource` file first.**

   Structure:
   ```robot
   *** Settings ***
   Library    SeleniumLibrary

   *** Variables ***
   ${BROWSER}         chrome
   ${BASE_URL}        http://localhost:8080
   ${TIMEOUT}         10s
   # Locators
   ${LOGIN_USERNAME}  id:username
   ${LOGIN_PASSWORD}  id:password
   ${LOGIN_BUTTON}    id:login-btn

   *** Keywords ***
   Open Application
       Open Browser    ${BASE_URL}    ${BROWSER}
       Set Selenium Timeout    ${TIMEOUT}

   Close Application
       Close All Browsers

   User Enters Username
       [Arguments]    ${username}
       Input Text    ${LOGIN_USERNAME}    ${username}

   User Enters Password
       [Arguments]    ${password}
       Input Password    ${LOGIN_PASSWORD}    ${password}

   User Clicks Login
       Click Button    ${LOGIN_BUTTON}

   User Submits Login Form
       [Arguments]    ${username}    ${password}
       User Enters Username    ${username}
       User Enters Password    ${password}
       User Clicks Login

   Page Should Show Error Message
       [Arguments]    ${message}
       Element Should Be Visible    css:.error-message
       Element Text Should Be       css:.error-message    ${message}
   ```

   **SeleniumLibrary locator strategy (priority order):**
   1. `id:` — most stable, prefer when available
   2. `css:` — for elements without stable IDs
   3. `xpath:` — last resort, only for complex traversal
   4. Avoid positional XPath (`//div[3]`) — fragile

   **Wait strategy:** Always use explicit waits, never `Sleep`:
   - `Wait Until Element Is Visible`
   - `Wait Until Page Contains`
   - `Wait Until Element Contains`

6. **Write `.robot` suite file.**

   Structure:
   ```robot
   *** Settings ***
   Resource          ../resources/common.resource
   Suite Setup       Open Application
   Suite Teardown    Close Application
   Test Setup        Go To    ${BASE_URL}

   *** Variables ***
   ${VALID_USER}     testuser@example.com
   ${VALID_PASS}     TestPass123!
   ${INVALID_PASS}   wrongpassword

   *** Test Cases ***
   TC-SMOKE: Application Opens Without Error
       Page Should Contain    Welcome

   TC-01: Successful Login With Valid Credentials
       [Documentation]    AC-01: User with valid credentials can log in
       [Tags]    smoke    login    happy-path
       User Submits Login Form    ${VALID_USER}    ${VALID_PASS}
       Wait Until Page Contains    Dashboard
       Location Should Contain     /dashboard

   TC-02: Login Fails With Invalid Password
       [Documentation]    AC-02: Invalid password shows error message
       [Tags]    login    negative
       User Submits Login Form    ${VALID_USER}    ${INVALID_PASS}
       Page Should Show Error Message    Invalid username or password

   TC-03: Login Fails With Empty Username
       [Documentation]    AC-03: Empty username prevents submission
       [Tags]    login    boundary
       User Enters Password    ${VALID_PASS}
       User Clicks Login
       Page Should Show Error Message    Username is required
   ```

   **Tagging convention:**
   - `smoke` — must pass in every build
   - `happy-path` — primary success flow
   - `negative` — error/rejection scenarios
   - `boundary` — edge/boundary inputs
   - `regression` — previously fixed bugs

   **Given-When-Then mapping to RF keywords:**
   | Given-When-Then | RF equivalent |
   |---|---|
   | Given | Setup keywords or `[Setup]` tag |
   | When | Action keywords in test body |
   | Then | Assertion keywords (`Should Be`, `Should Contain`, `Element Should Be Visible`) |

7. **Smoke test is mandatory** for all executable artifacts. The first test case must be `TC-SMOKE` verifying the application opens and a key element is visible or a known page title is present.

8. **Verify Mode B output is syntactically correct** — check indentation (Robot Framework requires consistent 4-space or tab separation), verify all keywords referenced in `.robot` are defined in `.resource` or imported library.

9. **Produce a test summary** listing:
   - Suite file path
   - Resource file path
   - Test case count and IDs
   - PRD acceptance criterion coverage table
   - Any non-coverable items with justification

---

## SeleniumLibrary Key Keywords Reference

| Keyword | Purpose |
|---|---|
| `Open Browser` | Launch browser |
| `Close All Browsers` | Teardown cleanup |
| `Go To` | Navigate to URL |
| `Input Text` | Type into text field |
| `Input Password` | Type into password field (masked in logs) |
| `Click Button` / `Click Element` | Trigger click |
| `Wait Until Element Is Visible` | Explicit wait for element |
| `Wait Until Page Contains` | Wait for text on page |
| `Element Should Be Visible` | Assert element visible |
| `Element Should Not Be Visible` | Assert element hidden |
| `Element Text Should Be` | Assert exact element text |
| `Page Should Contain` | Assert text anywhere on page |
| `Location Should Contain` | Assert URL fragment |
| `Select From List By Value` | Dropdown selection |
| `Checkbox Should Be Selected` | Assert checkbox state |

---

## Non-Coverable Boundaries

Some scenarios cannot be covered by Selenium-based RF tests. Document explicitly:

```
[NON-COVERABLE] <description> — Reason: <no-UI/backend-only/hardware> — Manual verification: <procedure>
```

---

## Expected Output

### Mode A — Markdown Test-Case Specification

```markdown
## RF Test Cases: [Feature Name]

| ID | Test Case | Given | When | Then | Tag |
|---|---|---|---|---|---|
| TC-SMOKE | App opens | Browser starts | Navigate to base URL | Page contains expected element | smoke |
| TC-01 | Successful login | Valid user exists | Submit valid credentials | Dashboard visible, URL = /dashboard | happy-path |
| TC-02 | Invalid password | User exists | Submit wrong password | Error message shown | negative |
```

### Mode B — Executable Files

- `tests/<feature-name>.robot`
- `resources/<feature-name>.resource`
- Mode A spec (inline in summary)
