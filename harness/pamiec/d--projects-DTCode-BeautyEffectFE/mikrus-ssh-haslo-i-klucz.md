---
name: mikrus-ssh-haslo-i-klucz
description: "New Mikrus VPS shows PasswordAuthentication no, yet root password works via keyboard-interactive; deploy with a per-repo SSH key"
metadata:
  node_type: memory
  type: project
  originSessionId: 7fc86f10-2057-47bf-bcff-a41e7769f6a7
  modified: 2026-10-12T14:09:48.088Z
---

On a fresh Mikrus VPS (seen on lee234, 2026-10-12) `sshd -T` reports `passwordauthentication no` (from
`/etc/ssh/sshd_config.d/60-cloudimg-settings.conf`), but `kbdinteractiveauthentication yes` + PAM still accepts the
root password — the server offers `publickey,keyboard-interactive`. Do not document "password login disabled".

**Why:** the owner pastes the root password in chat and Mikrus says to change it; a password-based GitHub deploy
breaks on every password change.

**How to apply:** when moving a DTCode app to a Mikrus server, generate a per-repo ed25519 key in the scratchpad,
append the public half to `/root/.ssh/authorized_keys` via Mikrus MCP, pipe the private half into
`gh secret set MIKRUS_SSH_KEY --env Prod`, delete the local files, and use `key:` in `appleboy/ssh-action`.
BeautyEffectFE did this on 2026-10-12. Related: [[brief-zakaz-wypisywania-sekretow]].
