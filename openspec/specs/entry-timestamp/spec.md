# entry-timestamp Specification

## Purpose

Refresh the datetime in the header of a changes entry to the current UTC time, in the format
used by changes files, with a single command users can bind to any key.

## Requirements

### Requirement: Update entry datetime
The package SHALL provide an interactive command `obschanges-ts-mode-now` that replaces the
datetime in the header of the change entry containing point with the current date and time. The
rest of the header, including the author, and the rest of the buffer SHALL remain unchanged.

#### Scenario: Refreshing a stale header
- **WHEN** point is inside an entry whose header is
  `Tue Dec  1 10:00:00 UTC 2026 - John Roe <john@example.com>` and the current UTC time is
  `2026-12-02 07:06:28`
- **THEN** the header becomes `Wed Dec  2 07:06:28 UTC 2026 - John Roe <john@example.com>`

#### Scenario: Only the entry at point changes
- **WHEN** the buffer has several entries and point is in the second one
- **THEN** only the second entry's datetime changes

#### Scenario: Point is preserved
- **WHEN** the command runs with point in the entry's text
- **THEN** point stays at the same position relative to the text

### Requirement: Datetime format
The new datetime SHALL be expressed in UTC and use the format of changes files: abbreviated
English weekday, abbreviated English month, day of month padded with a space to two characters,
`HH:MM:SS`, the literal `UTC`, and the four-digit year (for example `Wed Dec  2 07:06:28 UTC 2026`).
The format SHALL NOT depend on the user's locale.

#### Scenario: Locale independence
- **WHEN** the user's locale is not English
- **THEN** the weekday and month in the new datetime are still the English abbreviations

#### Scenario: Space-padded day
- **WHEN** the current UTC day of month is below 10
- **THEN** the day is padded with a space, giving two spaces before it after the month

### Requirement: Not on an entry
When point is not inside a change entry, or the entry has no datetime, the command SHALL signal a
`user-error` and SHALL NOT modify the buffer.

#### Scenario: Point before the first entry
- **WHEN** point is in text that is not part of any change entry and the user runs the command
- **THEN** a `user-error` is signalled and the buffer is unchanged

### Requirement: User-chosen key binding
The command SHALL be unbound by default so that users can bind it to any key.

#### Scenario: No default binding
- **WHEN** the mode is enabled
- **THEN** no key in `obschanges-ts-mode-map` runs `obschanges-ts-mode-now`
