# 🛡️ macOS Security & System Audit Automation
A macOS security and system health automation toolkit built for IT Support & Help Desk roles.

## 📌 Overview
This project automates common macOS security and system checks:
- Encryption validation (FileVault)
- Firewall status
- Gatekeeper verification
- SIP status
- Update and patch check
- Disk usage
- Logged-in users
- Uptime and load averages

It generates a timestamped audit log every time it runs, just like a real IT workflow.
## 🚀 Features

### ✔️ Security Hardening Checks
- FileVault encryption validation  
- Firewall status (Off / On / Essential)  
- Gatekeeper verification  
- System Integrity Protection (SIP) status  

### ✔️ Update & Patch Management
- Automated software update scan  
- Lists all available OS and app updates  

### ✔️ System Diagnostics
- Disk space usage  
- Logged-in users  
- Uptime and load averages  

### ✔️ Audit Logging
Automatically saves a detailed log file to:


with a timestamp so you can track changes over time.
## 📂 Project Structure

mac-security-automation/
├── scripts/
│ └── system_audit.sh # Main automation script
├── logs/ # Auto-generated audit logs
├── project-docs/ # Documentation, screenshots, notes (optional)
└── README.md
## ▶️ How to Run the Audit Script

1. Make the script able to run:
```bash
chmod +x ~/Documents/macITproject/scripts/system_audit.sh
~/Documents/macITproject/scripts/system_audit.sh
ls ~/Documents/macITproject/logs/
## 🎯 Why This Project Matters

This project shows real IT Support skills that employers look for:

- ✔ Automating common support tasks  
- ✔ Understanding macOS security settings  
- ✔ Producing clean documentation and logs  
- ✔ Running system diagnostics  
- ✔ Following real IT workflows  

These are the exact responsibilities of:

- IT Support Technician  
- Help Desk Analyst  
- Desktop Support  
- IT Specialist  
- Year Up IT Internship roles
## 👨‍💻 Author

**Abdul Hamza**  
IT Support | Help Desk | Aspiring SysAdmin  
📧 abdulhamza510@gmail.com
## 🖼️ Screenshots

Here are examples of the audit output generated from the script:

### System Audit Output
![Audit Screenshot](project-docs/audit-sample.png)

### Logs Folder Example
![Logs Screenshot](project-docs/logs-folder.png)


