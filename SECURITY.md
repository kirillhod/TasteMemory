# Security policy

TasteMemory runs locally on the phone, has no server or account, and sends no
telemetry. Group data is shared only through files, LAN exchange or invite
links chosen by the user; group keys and personal backups are sensitive app
data.

## Reporting a vulnerability

Please **do not** open a public issue with exploit details. Use GitHub's
private vulnerability reporting on the repository's **Security** tab
("Report a vulnerability"), or contact the maintainer privately through GitHub.

Include the affected version (Settings → About), steps to reproduce, and what
an attacker could do. We aim to acknowledge reports within a few days and will
credit reporters who want it.

## Supported versions

Security fixes target the latest 1.0.x release. Older pre-1.0 builds are not
supported.

## In scope

- Bypassing the Personal/Group isolation or exporting personal data accidentally
- Import/export validation bypasses (broken bundles, newer schema files)
- LAN sync authentication or group-key checks
- Invite-link parsing and Android App Links handling
- Local data storage or backup handling on the device

Out of scope: physical access to an unlocked device, a rooted device, and users
sharing their group key or invite link with strangers (the group key is an open
capability by design).
