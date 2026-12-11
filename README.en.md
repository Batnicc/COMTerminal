# COMTerminal

[Русский](README.md) | **English**

A serial port terminal (COM / USB-COM) and **Modbus RTU** device debugging utility for Windows, written in **AutoHotkey v2**.

Thanks to its **dual-process architecture** (`ASyncCOMPort`), physical COM port communication runs in a separate background process that exchanges data with the main window via shared memory. This ensures that no incoming packets are lost even while the UI is rendering or menus are open.

### Interface Screenshots

| Main Window | Modbus RTU Data Window | Modbus RTU Register Map |
| :---: | :---: | :---: |
| <img width="1219" height="886" alt="Modbus RTU Register Map" src="https://github.com/user-attachments/assets/d2ee4059-18d6-4855-a1c2-230c8c4d907d" /> | <img width="1219" height="886" alt="Modbus RTU Data Window" src="https://github.com/user-attachments/assets/6c15430f-de10-4014-9901-652fe5903b3c" /> | <img width="1363" height="879" alt="COMTerminal Main Window" src="https://github.com/user-attachments/assets/be32998b-d3db-44b0-a700-b38543f6efc2" /> |

## Key Features

### 🔌 COM Port Communication
* **Auto-detect & Connect:** Automatic discovery of USB-COM devices or manual port selection (`COM1`–`COM99`).
* **Flexible Connection Settings:** Configurable baud rate (from 50 to 3,000,000 bps), parity, stop bits, and timeouts (`ReadIntervalTimeout`).
* **Smart Packet Handling:** Automatic merging of fragmented packets and splitting of concatenated frames based on checksum verification.

### 📊 Data Analysis & Visualization
* **Dual Output:** Simultaneous display of received data as decoded text (with selectable code page, e.g., `CP1251` or `UTF-8`) and a detailed byte table.
* **Multi-format Parsing:** Automatic real-time conversion of individual bytes and byte groups into `BIN`, `HEX`, `SYM`, `DEC`, `WORD`, `INT`, `DWORD`, `DINT`, and `Float` with configurable byte orders (`3210`, `1032`, `2301`, `0123`).
* **Buffer Filtering:** Filter packets by device address, function code, byte length, and CRC validity.
* **Save & Load:** Export and import communication sessions, as well as restore cleared packets from memory.

### 📤 Data Transmission & Checksums
* **On-the-fly Converter:** Enter data in `HEX`, `DEC` (Unsigned, Signed, Float of various byte sizes), `BIN`, or `SYM` with instant conversion when switching formats.
* **CRC Generator:** Automatic appending of `CRC-8`, `CRC-16` (with customizable Polynomial, InitVal, XorOut, RevIn/RevOut), and `Modbus RTU` checksums.
* **Cyclic Transmission:** Automatic repeated packet sending at a configurable interval in milliseconds.

### 🛠 Modbus RTU Tools
* **Request Builder:** Convenient template for building commands (`01`, `02`, `03`, `04`, `05`, `06`, `0F`, `10`) with accidental write protection ("Trust data").
* **Network & Register Scanner:** Automatic device address sweeping ("Find") and register range polling ("Scan").
* **Modbus Register Map:**
  * **Scan Mode:** Automatically builds a register table by sniffing bus traffic.
  * **Master Mode:** Cyclic polling of selected registers with timeout tracking and data freshness indicators.
  * **Slave Mode:** Emulates a slave device with support for static values or signal generation (sine, square, and triangle waves with configurable period, amplitude, and noise).

### 📈 Real-time Graphing
* Built-in GDI+ plotting engine to visualize register values or raw data changes over time or by sample points.
* Supports zooming, pausing, smoothing, measurement markers, and saving graphs to a file.

## Getting Started & Building
* **Pre-built Release:** Download the compiled `.exe` file from the [Releases](../../releases) section.
* **From Source:** Install AutoHotkey v2.0.19+ and run `src/COMTerminal.ahk`.
