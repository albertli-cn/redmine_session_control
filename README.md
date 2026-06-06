# Redmine Session Control

Redmine plugin that lets administrators control whether each user may stay logged in on multiple devices at the same time, and force a user to sign out from all active sessions.

## Requirements

- Redmine >= 5.0.0

## Features

- Per-user **single-device** or **multi-device** login
- Plugin setting: default policy for newly created users (single-device by default)
- **Administration → Users** integration:
  - Filter users by multi-device policy
  - Toggle single-device / multi-device per user
  - **Kick offline** — force logout from all browsers and devices
- User edit form field for admins
- CSV **import / export** for `allow_multi_session`
- Import validation for boolean values (`yes` / `no` / `1` / `0`, localized)

## Installation

```bash
cd /path/to/redmine/plugins
git clone https://github.com/albertli-cn/redmine_session_control.git redmine_session_control

cd /path/to/redmine
bundle exec rake redmine:plugins:migrate RAILS_ENV=production
```

Restart Redmine after migration.

## Configuration

1. Go to **Administration → Plugins → Redmine Session Control → Configure**
2. Set the default for new users: allow or disallow multi-device login
3. Open **Administration → Users** to manage individual accounts

## User list actions

On **Administration → Users**, each row has action icons in the last column:

| Icon | Action | Description |
|------|--------|-------------|
| User (single person) | Set single-device | User may only keep one active session; a new login invalidates older sessions |
| Group (multiple people) | Set multi-device | User may stay logged in on several browsers/devices at once |
| Link break | **Kick offline** | Immediately invalidate all session and “remember me” tokens for that user |

The **Allow multi-device login** column shows the current policy. Use the filter above the list to find single-device or multi-device users.

## Kick offline

Administrators can force any user (except themselves) to sign out from **all** environments without waiting for the next login.

**What it does**

- Deletes all `session` and `autologin` tokens for the target user in the database
- On the user’s **next HTTP request**, Redmine treats the session as expired and redirects to the login page
- Works for normal browsers, incognito windows, and sessions restored via “remember me”

**How to use**

1. Go to **Administration → Users**
2. Find the user
3. Click the **link break** icon (Kick offline)
4. Confirm the dialog

**Notes**

- You **cannot** kick offline the account you are currently logged in as (prevents locking yourself out accidentally)
- Kick offline is independent of single-device / multi-device policy — useful for multi-device users when you need an immediate logout
- For single-device users, changing policy to single-device or a new login also ends extra sessions; kick offline is the explicit “sign out everywhere now” action

## Single-device behavior

When a user is restricted to single-device login:

- A new login on another browser/device invalidates the previous session on the next request
- Changing a user to single-device in the admin UI cleans up extra session tokens immediately
- Admins can still use **Kick offline** to force logout without changing the policy

## Browser / cookie environments

Each independent cookie environment counts as a separate login context:

| Environment | Relation |
|-------------|----------|
| Normal window + Incognito window | Two separate environments |
| Chrome + Edge | Two separate environments |
| Two incognito windows (same incognito session) | **Same** environment (shared cookies) |

The plugin limits **the same account** across environments, not different accounts on the same machine.

## CSV import / export

- Export includes an **Allow multi-device login** column (`yes` / `no`)
- Import: map any column to **Allow multi-device login**
- Blank cell: uses plugin default
- Filled cell: must be `yes`, `no`, `1`, `0` (or localized yes/no)

## Uninstall

```bash
bundle exec rake redmine:plugins:migrate NAME=redmine_session_control VERSION=0 RAILS_ENV=production
```

Note: the `users.allow_multi_session` column remains in the database after uninstall.

## License

GPL v2 — see [LICENSE](LICENSE).
