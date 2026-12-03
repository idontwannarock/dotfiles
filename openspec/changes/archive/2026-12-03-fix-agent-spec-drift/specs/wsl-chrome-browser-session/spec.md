## MODIFIED Requirements

### Requirement: Separate connection setup from driver selection

The skill SHALL use `playwright-cli` attached over CDP as the default browser driver. To get a browser, it SHALL reuse a running independent Chrome if there is one; otherwise it SHALL start one with its own profile. It SHALL NOT use the user's main browser profile. It SHALL select and confirm the intended tab before it reads or acts. It SHALL end control with `detach`. It SHALL stop a Chrome only when the task started it, by its recorded PID, and no other task uses it. It SHALL NOT run `close`, `close-all`, `kill-all`, or `delete-data` on an attached session.

#### Scenario: Authenticated Windows Chrome is already running
- **WHEN** `playwright-cli` can attach to the intended Chrome endpoint
- **THEN** the agent reuses that session rather than launching an empty headless profile

#### Scenario: Task ends
- **WHEN** the agent no longer needs browser control
- **THEN** it runs `detach`; if the task started the Chrome and no other task uses it, it stops that Chrome by its recorded PID; otherwise, or on an explicit leave-open request, it leaves Chrome and its login intact

### Requirement: Diagnose execution boundaries separately

The skill SHALL distinguish a permission error in the agent shell from a broken Chrome or machine.

#### Scenario: Agent shell is restricted
- **WHEN** the agent shell reports a permission error but the user's WSL terminal reaches Chrome
- **THEN** the agent does not diagnose a broken WSL installation, reset the browser, or bypass restrictions
- **AND** it reports that `playwright-cli` cannot work from that shell
