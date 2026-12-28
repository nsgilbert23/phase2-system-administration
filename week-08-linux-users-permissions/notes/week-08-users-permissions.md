# Week 8: Linux Users, Groups, Permissions & Archives

- **Date:** December 28, 2026
- **Host:** Windows 11 (`DESKTOP-KI9L1RU`)
- **Hypervisor / Network:** Hyper-V Internal Switch `Phase2-Lab-Switch` (`172.16.1.0/24`) with NAT (`Phase2-Lab-NAT`, gateway `172.16.1.1`)
- **VM:** `Ubuntu-Admin-Lab` (`ubuntu-lab`) — Ubuntu 26.04.1 LTS (`172.16.1.10`)
- **Access:** OpenSSH from Windows PowerShell (`ssh gilbert@172.16.1.10`)

---

## 1. Users & Groups Management

Created department groups (`hr`, `finance`) and a test user account (`alice`) assigned to the `hr` secondary group:

```bash
sudo groupadd hr
sudo groupadd finance
sudo useradd -m -s /bin/bash -G hr alice
id alice
```

**Verification:**

```text
uid=1001(alice) gid=1003(alice) groups=1003(alice),1001(hr)
```

![Users and Groups Verification](../evidence/Screenshot%202026-12-28%20131322.png)

---

## 2. Ownership & Permissions (`chown` / `chmod`)

Restricted `/opt/brightpath/hr` to owner `gilbert` and group `hr` with `770` (`rwxrwx---`) permissions so non-HR users have no access:

```bash
sudo chown -R gilbert:hr /opt/brightpath/hr
sudo chmod -R 770 /opt/brightpath/hr
ls -ld /opt/brightpath/hr
ls -la /opt/brightpath/hr/docs
```

**Verification:**

```text
drwxrwx--- 5 gilbert hr 4096 Dec 27 19:09 /opt/brightpath/hr
total 12
drwxrwx--- 2 gilbert hr 4096 Dec 27 19:26 .
drwxrwx--- 5 gilbert hr 4096 Dec 27 19:09 ..
-rwxrwx--- 1 gilbert hr   29 Dec 27 19:26 onboarding.txt
```

![Ownership and Permissions Verification](../evidence/Screenshot%202026-12-28%20131927.png)

---

## 3. Archives & Compression (`tar`)

Created a gzip-compressed backup archive of `/opt/brightpath/it/logs` into `/opt/brightpath/it/archive/logs-backup.tar.gz`.

### Initial Archive & Cleanup
The first archive accidentally included a leftover editor swap file (`logs/.system.log.swp`). After verifying the swap file was no longer present on disk, the archive was rebuilt cleanly:

```bash
tar -czvf /opt/brightpath/it/archive/logs-backup.tar.gz -C /opt/brightpath/it logs
tar -tzvf /opt/brightpath/it/archive/logs-backup.tar.gz
```

**Verification:**

```text
logs/
logs/system.log
drwxrwxr-x gilbert/gilbert   0 2026-12-28 11:49 logs/
-rw-rw-r-- gilbert/gilbert 196 2026-12-27 19:39 logs/system.log
```

![Clean Tar Archive Verification](../evidence/Screenshot%202026-12-28%20135129.png)