# Week 9: Linux Services, `systemd`, and SSH Hardening

- **Date:** December 28, 2026
- **Host:** Windows 11 (`DESKTOP-KI9L1RU`)
- **Hypervisor / Network:** Hyper-V Internal Switch `Phase2-Lab-Switch` (`172.16.1.0/24`) with NAT (`Phase2-Lab-NAT`, gateway `172.16.1.1`)
- **VM:** `Ubuntu-Admin-Lab` (`ubuntu-lab`) — Ubuntu 26.04.1 LTS (`172.16.1.10`)
- **Access:** OpenSSH with Ed25519 key authentication (`ssh gilbert@172.16.1.10`)

---

## 1. Service Inspection & Listening Ports (`systemctl` & `ss`)

Audited active `systemd` services, checked the `ssh.service` daemon state, and verified listening TCP/UDP sockets:

```bash
systemctl list-units --type=service --state=running --no-pager
systemctl status ssh --no-pager
ss -tulp
```

**Verification:**
- `systemctl list-units` reported **20 running services**, including `ssh.service`, `systemd-journald.service`, `systemd-networkd.service`, and `systemd-resolved.service`.
- `systemctl status ssh` confirmed `ssh.service` is **`active (running)`** (Main PID `1387`, triggered by `ssh.socket`, listening on `0.0.0.0:22` and `[::]:22`).
- `ss -tulp` confirmed TCP listeners on `0.0.0.0:ssh` and `[::]:ssh`, local DNS (`127.0.0.53` / `127.0.0.54`), and `chrony` (`323`).

![Running Services List](../evidence/Screenshot%202026-12-28%20142655.png)

![SSH Service Status](../evidence/Screenshot%202026-12-28%20142721.png)

![Listening Ports with ss](../evidence/Screenshot%202026-12-28%20142810.png)

---

## 2. SSH Key-Based Authentication (Windows Host → `ubuntu-lab`)

Generated an Ed25519 key pair on the Windows 11 host (`DESKTOP-KI9L1RU`) and copied the public key into `~/.ssh/authorized_keys` on `ubuntu-lab`:

```powershell
# Run in Windows PowerShell (not inside the SSH session)
ssh-keygen -t ed25519 -C "gilbert-win11-lab"
type "$env:USERPROFILE\.ssh\id_ed25519.pub" | ssh gilbert@172.16.1.10 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

**Verification:**
Connecting from Windows PowerShell (`ssh gilbert@172.16.1.10`) logged directly into `gilbert@ubuntu-lab:~$` without prompting for a password.

![Ed25519 Key Generation and Copy](../evidence/Screenshot%202026-12-28%20144511.png)

![Passwordless SSH Login Verification](../evidence/Screenshot%202026-12-28%20144541.png)

---

## 3. OpenSSH Daemon Hardening

Created a dedicated drop-in configuration file to disable root login, disable password authentication, enforce public-key authentication, limit authentication attempts, and disable X11 forwarding:

```bash
sudo tee /etc/ssh/sshd_config.d/99-hardening.conf > /dev/null << 'EOF'
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
X11Forwarding no
EOF

# Validate syntax before restarting
sudo sshd -t

# Restart SSH service
sudo systemctl restart ssh
systemctl status ssh --no-pager
```

**Verification:**
`sudo sshd -t` returned zero syntax errors, and `systemctl status ssh` confirmed `ssh.service` restarted cleanly as **`active (running)`** (Main PID `2589`).

![SSH Hardening Config and Restart](../evidence/Screenshot%202026-12-28%20145745.png)

---

## 4. Hardening Validation & Auth Log Review

Tested password-only authentication from Windows PowerShell and reviewed `journalctl` logs on `ubuntu-lab`:

```powershell
# Password-only test from Windows PowerShell
ssh -o PubkeyAuthentication=no gilbert@172.16.1.10
```

**Output:**

```text
gilbert@172.16.1.10: Permission denied (publickey).
```

![Password Login Denied Verification](../evidence/Screenshot%202026-12-28%20151140.png)

**Auth Log Check (`journalctl`):**

```bash
journalctl -u ssh -n 15 --no-pager
```

**Verification:**
Logs confirmed the pre-hardening password login (`13:06:27`), clean `sshd` restart (`13:08:44`), accepted Ed25519 public-key login (`13:10:40`), and rejected pre-auth password-only connection attempts (`13:10:47` and `13:11:30`).

![SSH Journalctl Auth Log Verification](../evidence/Screenshot%202026-12-28%20151343.png)