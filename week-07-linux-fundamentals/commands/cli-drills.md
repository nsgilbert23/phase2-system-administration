# Week 7 Command Reference — Linux CLI & BrightPath Foundations

# 1. Directory tree setup & remediation
sudo mkdir -p /opt/brightpath/{hr,finance,shares}/{docs,logs,archive}
sudo chown -R gilbert:gilbert /opt/brightpath
mkdir -p /opt/brightpath/it/{docs,logs,archive}
mv /opt/brightpath/shares /opt/brightpath/shared

# 2. Sample files & log creation
cat << 'EOF' > /opt/brightpath/it/logs/system.log
2026-12-27 09:00 INFO Server initialized
2026-12-27 09:15 WARN High memory usage detected
2026-12-27 09:30 ERROR Failed login attempt for guest
2026-12-27 09:45 INFO Backup completed successfully
EOF
echo "Quarterly payroll review scheduled for Jan 2027" > /opt/brightpath/finance/docs/q1-plan.txt
echo "Onboarding checklist updated" > /opt/brightpath/hr/docs/onboarding.txt

# 3. Search, filtering & redirection
find /opt/brightpath -type f -name "*.txt"
grep -iE "error|warn" /opt/brightpath/it/logs/system.log
wc -l /opt/brightpath/it/logs/system.log
tail -n 2 /opt/brightpath/it/logs/system.log
grep -iE "error|warn" /opt/brightpath/it/logs/system.log > /opt/brightpath/shared/docs/alerts-report.txt
