# Users

The Users tab is only visible to admins. It manages the accounts that can log
in to the web UI and the REST API.

## Roles

| Role | May |
|---|---|
| `viewer` | Read the configuration, status, live debug views, MIBs; use the SNMP tools; export the configuration; change their own password |
| `admin` | Everything a viewer may, plus: change, import and activate the configuration, upload and delete MIBs, manage users |

There must always be at least one admin: the last admin cannot be deleted or
made a viewer.

## User list

| Column | Meaning |
|---|---|
| User | Login name; *(you)* marks your own account |
| Role | Drop-down to change the role. Takes effect immediately, also in open sessions |
| Password | `set`, or *must change*: the user must choose a new password on the next login |
| Changed | Last change of the account |
| reset password | Sets a new password. Ends all sessions of that user; they must change the password on the next login. Not available for your own account (use *Account*) |
| delete | Deletes the user and ends their sessions. Not available for your own account |

## New user

| Field | Meaning |
|---|---|
| name | Login name |
| role | `viewer` (default) or `admin` |
| initial password | At least 8 characters. The user must change it on the first login |
| Create | Creates the user |

## Example: add a read-only user for the control room

1. *Users* → *New user*: name `controlroom`, role `viewer`, initial password
   e.g. `Welcome-2026`.
2. *Create*.
3. Give the user the name and initial password. On the first login they are
   asked for a new password before they can continue.

## Account page

Every user can open the *Account* page by clicking their name at the top
right. It shows the name and role and lets you change your password:

| Field | Meaning |
|---|---|
| Current password | Your current password |
| New password | At least 8 characters |
| Repeat new password | Must be the same as *New password* |

Changing your password ends your other sessions (e.g. in another browser).

## Sessions and first login

- A session ends after 30 minutes without activity, and after 12 hours at
  the latest. An open Live debug page does not keep a session alive.
- On the very first start, the gateway creates the user `admin`. In the Docker
  setup its password is `changeme`; otherwise it is taken from
  `S2I_ADMIN_PASSWORD`, or a random one is written to
  `data/initial_admin_password`. It must be changed on the first login.
