# DEEN Billing — Windows 7 Compatibility Guide

DEEN Billing is fully optimized and configured to run on **Windows 7** (SP1 32-bit or 64-bit).

---

## 1. Requirements for Windows 7

1. **Windows 7 Service Pack 1 (SP1)**
2. **Node.js Runtime**:
   - **Recommended for Windows 7**: **Node.js v14.21.3**
   - Download the official installer from nodejs.org:
     - **64-bit (x64)**: [node-v14.21.3-x64.msi](https://nodejs.org/dist/v14.21.3/node-v14.21.3-x64.msi)
     - **32-bit (x86)**: [node-v14.21.3-x86.msi](https://nodejs.org/dist/v14.21.3/node-v14.21.3-x86.msi)
   - *Note: If using Node 16 or 18, our launcher automatically applies `set NODE_SKIP_PLATFORM_CHECK=1`.*
3. **Web Browser**:
   - Any modern browser for Windows 7:
     - **Google Chrome** (v109 or earlier)
     - **Mozilla Firefox ESR** (v115 ESR)
     - **Microsoft Edge** (v109 or earlier)

---

## 2. How to Start on Windows 7

Double-click either:
- **`start_deen_billing.bat`** OR
- The **DEEN Billing** desktop shortcut

The launcher will:
1. Bypass platform checks automatically (`NODE_SKIP_PLATFORM_CHECK=1`).
2. Start the local server on `http://localhost:5000`.
3. Open Chrome or Edge in standalone **POS App Mode** (without browser URL bars or tabs).

---

## 3. Why It Works on Windows 7

- **No Visual Studio / C++ compiler needed**: The database uses pure WebAssembly (`sql.js`) and pure JavaScript libraries (`bcryptjs`, `express`, `pdfkit`).
- **ES2015 Frontend Target**: The client interface is pre-compiled to ES2015, ensuring compatibility with older browser engines running on Windows 7.
- **80mm Thermal Receipt Printing**: Works seamlessly with the TVS RP45 printer driver installed via Windows 7 Devices and Printers.

---

## 4. Default Login Credentials

- **URL**: `http://localhost:5000`
- **Username**: `admin`
- **Password**: `admin123`

