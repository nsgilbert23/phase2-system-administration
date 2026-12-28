# Week 7: Linux CLI & BrightPath Foundations

- **Date:** December 27, 2026
- **Host:** Windows 11 (`DESKTOP-KI9L1RU`)
- **Hypervisor / Network:** Hyper-V Internal Switch `Phase2-Lab-Switch` (`172.16.1.0/24`) with NAT (`Phase2-Lab-NAT`, gateway `172.16.1.1`)
- **VM:** `Ubuntu-Admin-Lab` (`ubuntu-lab`) — Ubuntu 26.04.1 LTS (Minimal, Gen 2, 2 GB RAM, 20 GB disk)
- **IP Address:** `172.16.1.10/24` (DNS: `8.8.8.8, 1.1.1.1`)
- **Access:** OpenSSH from Windows PowerShell (`ssh gilbert@172.16.1.10`)

---

## 1. Network Configuration & SSH Access

Configured a static IPv4 address on `eth0` during installation because `Phase2-Lab-Switch` does not run DHCP:

- **Method:** Manual
- **Subnet:** `172.16.1.0/24`
- **Address:** `172.16.1.10`
- **Gateway:** `172.16.1.1`
- **Name servers:** `8.8.8.8, 1.1.1.1`

![Static Network Configuration](../evidence/Screenshot%202026-12-27%20201400.png)

Verified IPv4 connectivity (`ping -4 -c 3 8.8.8.8` and `ping -4 -c 3 archive.ubuntu.com`), updated packages, and connected from Windows PowerShell via OpenSSH:

```text
PS C:\> ssh gilbert@172.1x.x.x
gilbert@172.1x.x.x's password:
Welcome to Ubuntu 26.04.1 LTS (GNU/Linux 7.0.0-30-generic x86_64)

System information as of Sun Dec 27 06:59:02 PM UTC 2026

  System load:  0.05               Processes:             165
  Usage of /:   48.5% of 9.75GB    Users logged in:       0
  Memory usage: 20%                IPv4 address for eth0: 172.1x.x.x
  Swap usage:   0%

0 updates can be applied immediately.

Last login: Sun Dec 27 18:57:57 2026 from 172.1x.x.x
gilbert@ubuntu-lab:~$
```

![SSH Access from PowerShell](../evidence/Screenshot%202026-12-27%20205944.png)

---

## 2. BrightPath Directory Tree Setup

Created the corporate directory layout under `/opt/brightpath` and assigned ownership to `gilbert:gilbert`.

### Initial Creation & Troubleshooting
The first `mkdir` command accidentally created `shares` instead of `shared` and omitted `it`:

```bash
sudo mkdir -p /opt/brightpath/{hr,finance,shares}/{docs,logs,archive}
sudo chown -R gilbert:gilbert /opt/brightpath
find /opt/brightpath -maxdepth 2 -type d
```

```text
/opt/brightpath
/opt/brightpath/shares
/opt/brightpath/shares/logs
/opt/brightpath/shares/archive
/opt/brightpath/shares/docs
/opt/brightpath/hr
/opt/brightpath/hr/logs
/opt/brightpath/hr/archive
/opt/brightpath/hr/docs
/opt/brightpath/finance
/opt/brightpath/finance/logs
/opt/brightpath/finance/archive
/opt/brightpath/finance/docs
```

![Initial BrightPath Directory Tree](../evidence/Screenshot%202026-12-27%20211220.png)

### Remediation
Added the missing `it` subdirectories and renamed `shares` to `shared`:

```bash
mkdir -p /opt/brightpath/it/{docs,logs,archive}
mv /opt/brightpath/shares /opt/brightpath/shared
```

---

## 3. Sample Files & Log Cleanup

Populated starter log and document files across departments, then cleaned up an accidental duplicate paste on line 1 of `system.log` using a heredoc overwrite:

```bash
cat << 'EOF' > /opt/brightpath/it/logs/system.log
2026-12-27 09:00 INFO Server initialized
2026-12-27 09:15 WARN High memory usage detected
2026-12-27 09:30 ERROR Failed login attempt for guest
2026-12-27 09:45 INFO Backup completed successfully
EOF

echo "Quarterly payroll review scheduled for Jan 2027" > /opt/brightpath/finance/docs/q1-plan.txt
echo "Onboarding checklist updated" > /opt/brightpath/hr/docs/onboarding.txt
```

**Verification:**

```bash
gilbert@ubuntu-lab:~$ cat /opt/brightpath/it/logs/system.log
2026-12-27 09:00 INFO Server initialized
2026-12-27 09:15 WARN High memory usage detected
2026-12-27 09:30 ERROR Failed login attempt for guest
2026-12-27 09:45 INFO Backup completed successfully
```

![Cleaned system.log Verification](../evidence/Screenshot%202026-12-27%20214013.png)

---

## 4. File Search, Filtering, and Redirection Drills

```bash
# Find all .txt files under /opt/brightpath
gilbert@ubuntu-lab:~$ find /opt/brightpath -type f -name "*.txt"
/opt/brightpath/hr/docs/onboarding.txt
/opt/brightpath/finance/docs/q1-plan.txt
/opt/brightpath/shared/docs/alerts-report.txt

# Search case-insensitively for "error" or "warn"
gilbert@ubuntu-lab:~$ grep -iE "error|warn" /opt/brightpath/it/logs/system.log
2026-12-27 09:15 WARN High memory usage detected
2026-12-27 09:30 ERROR Failed login attempt for guest

# Count lines and inspect the last 2 lines
gilbert@ubuntu-lab:~$ wc -l /opt/brightpath/it/logs/system.log
4 /opt/brightpath/it/logs/system.log

gilbert@ubuntu-lab:~$ tail -n 2 /opt/brightpath/it/logs/system.log
2026-12-27 09:30 ERROR Failed login attempt for guest
2026-12-27 09:45 INFO Backup completed successfully

# Redirect filtered alerts to a shared report file
gilbert@ubuntu-lab:~$ grep -iE "error|warn" /opt/brightpath/it/logs/system.log > /opt/brightpath/shared/docs/alerts-report.txt
gilbert@ubuntu-lab:~$ cat /opt/brightpath/shared/docs/alerts-report.txt
2026-12-27 09:15 WARN High memory usage detected
2026-12-27 09:30 ERROR Failed login attempt for guest
```

![Search, Filtering, and Redirection Drills](../evidence/Screenshot%202026-12-27%20213441.png)
