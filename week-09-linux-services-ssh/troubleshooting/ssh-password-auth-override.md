# Troubleshooting: SSH `PasswordAuthentication no` Overridden by Drop-In Config

- **Date:** December 28, 2026
- **Host:** `Ubuntu-Admin-Lab` (`172.16.1.10`) — Ubuntu 26.04.1 LTS
- **Component:** OpenSSH Server (`sshd` / `/etc/ssh/sshd_config.d/`)

---

## Symptom
After adding `PasswordAuthentication no` to `/etc/ssh/sshd_config.d/99-hardening.conf` and testing from Windows PowerShell:

```powershell
ssh -o PubkeyAuthentication=no gilbert@172.16.1.10
```

The server still prompted for a password and allowed login instead of returning `Permission denied (publickey).`

---

## Root Cause
OpenSSH processes `Include /etc/ssh/sshd_config.d/*.conf` directives in **lexicographical (alphabetical) order**, and for most options the **first obtained value wins**. On Ubuntu images that include default drop-in files (such as `50-cloud-init.conf` setting `PasswordAuthentication yes`), a file named `99-hardening.conf` is evaluated *after* `50-cloud-init.conf`, so `PasswordAuthentication no` is ignored unless it appears earlier or the earlier file is updated.

---

## Resolution
1. Inspect the effective running `sshd` configuration and list drop-in files:
   ```bash
   sudo sshd -T | grep -E 'passwordauthentication|permitrootlogin|pubkeyauthentication'
   ls -la /etc/ssh/sshd_config.d/
   ```
2. Ensure the hardening file loads before any default `50-*.conf` drop-in (e.g., rename to `00-hardening.conf`):
   ```bash
   sudo mv /etc/ssh/sshd_config.d/99-hardening.conf /etc/ssh/sshd_config.d/00-hardening.conf
   ```
3. Validate syntax and restart `ssh`:
   ```bash
   sudo sshd -t && sudo systemctl restart ssh
   ```

---

## Verification
- `sudo sshd -T | grep passwordauthentication` returns `passwordauthentication no`.
- Running `ssh -o PubkeyAuthentication=no gilbert@172.16.1.10` from Windows PowerShell immediately fails with:
  ```text
  gilbert@172.16.1.10: Permission denied (publickey).
  ```
- `journalctl -u ssh -n 15 --no-pager` records `Accepted publickey for gilbert` for key logins and `Connection reset by authenticating user gilbert ... [preauth]` for rejected attempts.