#  CIS Audit Tool for AlmaLinux

##  Overview

CIS Audit Tool is a **modular, phase-based security auditing framework** for AlmaLinux that checks system compliance against **CIS Benchmarks**.

The tool performs **audit-only checks (no remediation)** and generates **detailed reports in multiple formats** such as TXT, HTML, PDF, CSV, JSON, XML, and Excel.

---

##  Features

*  Phase-based CIS audit execution
*  Interactive mode (Run full audit or selected modules)
*  Modular architecture (easy to extend)
*  Audit-only (safe, no system changes)
*  Multi-format reporting:

  * TXT
  * HTML (Styled)
  * PDF (Professional)
  * CSV
  * Excel
  * JSON
  * XML
*  Real-time audit summary (Compliance %)
*  Enterprise-style banners and logging

---

##  CIS Audit Phases Covered

1. System Security Audit
2. Service Audit
3. Network Audit
4. Firewall Audit
5. Access Control Audit
6. Logging & Monitoring Audit
7. System Integrity Audit

---

##  Project Structure

```
cis-audit-almalinux/
├── cis_audit.sh
├── config/
├── modules/
├── utils/
├── reports/
└── README.md
```

---

##  Installation

### 1. Clone Repository

```
git clone https://github.com/<your-username>/cis-audit-almalinux.git
cd cis-audit-almalinux
```

---

### 2. Give Execute Permission

```
chmod +x cis_audit.sh
chmod +x modules/*.sh
chmod +x utils/*.sh
```

---

## Usage

Run the tool:

```
./cis_audit.sh
```

You will see options:

```
1) Run Full Audit
2) Select Modules
3) Exit
```

---

##  Report Generation

After audit completion, you can select report format:

```
1) PDF
2) HTML
3) CSV
4) EXCEL
5) JSON
6) XML
```

---

##  PDF Report Setup (IMPORTANT)

To generate PDF reports, install required packages:

```
sudo dnf install -y epel-release pandoc python3-pip cairo pango gdk-pixbuf2 libffi
pip3 install weasyprint
sudo dnf install -y libffi-devel cairo-devel pango-devel gdk-pixbuf2-devel
```

---

###  If PDF is not generating

Check:

```
which weasyprint
```

If not found, run:

```
export PATH=$PATH:/usr/local/bin
which weasyprint
```

---

##  Report Location

All reports are stored in:

```
reports/
```

---

##  Safety

* ✔ No system changes (Audit-only mode)
* ✔ Safe to run multiple times
* ✔ No configuration modifications

---

##  Design Highlights

* Modular architecture (each CIS section as a module)
* Idempotent execution (safe re-run)
* Centralized logging & reporting
* Interactive execution control
* Enterprise-style audit flow

---

##  Author

**Akash Sonawane**

---

##  Future Improvements

* CLI arguments (`--full`, `--module`)
* Remediation mode
* Severity-based filtering
* Dashboard-style HTML reports

---

##  License

This project is for educational and security auditing purposes.
