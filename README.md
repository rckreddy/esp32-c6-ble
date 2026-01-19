# ESP32-C6 BLE Development with Rust

A complete development environment for building Bluetooth Low Energy (BLE) applications on the ESP32-C6 using Rust, Nix, and probe-rs in WSL.

---

## Table of Contents

- [Overview](#overview)
- [Hardware Requirements](#hardware-requirements)
- [Software Architecture](#software-architecture)
- [Project Structure](#project-structure)
- [Development Environment](#development-environment)
- [Building and Flashing](#building-and-flashing)
- [Code Explanation](#code-explanation)
- [BLE Stack Details](#ble-stack-details)
- [Next Steps](#next-steps)
- [Troubleshooting](#troubleshooting)
- [References](#references)

---

## Overview

This project demonstrates embedded Rust development for the ESP32-C6 microcontroller with BLE capabilities. It uses:

- **Rust** for safe, efficient embedded programming
- **Nix** for reproducible development environment
- **probe-rs** for flashing and debugging via USB-JTAG
- **Trouble** BLE host stack for Bluetooth Low Energy
- **Embassy** async runtime for concurrent task execution

### Key Features

- ✅ Reproducible build environment using Nix flakes
- ✅ Native RISC-V support (ESP32-C6)
- ✅ USB-JTAG debugging and flashing (no external debugger needed)
- ✅ Real-time logging via RTT (defmt)
- ✅ BLE host stack ready for advertising and GATT services
- ✅ WSL2 compatible with USB passthrough

---

## Hardware Requirements

### ESP32-C6 DevKitC-1

- **Architecture**: 32-bit RISC-V (160 MHz)
- **Flash**: 4MB (typically)
- **RAM**: 512KB SRAM
- **Wireless**: Wi-Fi 6 (802.11ax), Bluetooth 5.3 (LE)
- **USB**: Built-in USB-JTAG for programming and debugging
- **GPIO**: 30 programmable GPIOs

### Connections

Simply connect the ESP32-C6 to your computer via USB-C. The built-in USB-JTAG interface provides:
- Power
- Programming/flashing
- Debugging
- Serial communication

---

## Software Architecture

### Technology Stack

```
┌─────────────────────────────────────────┐
│         Your Application Code           │
├─────────────────────────────────────────┤
│   Embassy Async Runtime (async/await)   │
├─────────────────────────────────────────┤
│  Trouble BLE Host Stack (GATT/GAP)      │
├─────────────────────────────────────────┤
│     esp-radio (Radio Driver)            │
├─────────────────────────────────────────┤
│     esp-hal (Hardware Abstraction)      │
├─────────────────────────────────────────┤
│         ESP32-C6 Hardware               │
└─────────────────────────────────────────┘
```

### Key Components

| Component | Version | Purpose |
|-----------|---------|---------|
| **esp-hal** | ~1.0 | Hardware Abstraction Layer for ESP32-C6 |
| **esp-radio** | 0.17.0 | Radio driver (BLE/WiFi controller) |
| **trouble-host** | 0.5.0+ | BLE host stack (GAP, GATT, L2CAP) |
| **embassy-executor** | 0.9.1 | Async task executor |
| **embassy-time** | 0.5.0 | Async timers and delays |
| **bt-hci** | 0.6.0 | Bluetooth HCI protocol implementation |
| **defmt** | 1.0.1 | Efficient logging framework |
| **rtt-target** | 0.6.2 | Real-Time Transfer for logging |

---

## Project Structure

```
esp32-c6-ble/
├── flake.nix              # Nix development environment definition
├── flake.lock             # Locked dependency versions
├── README.md              # This file
└── ble-demo/              # BLE demo project
    ├── Cargo.toml         # Rust project manifest
    ├── build.rs           # Build script
    ├── rust-toolchain.toml # Rust toolchain configuration
    ├── .cargo/
    │   └── config.toml    # Cargo build configuration
    └── src/
        ├── lib.rs         # Library (currently empty)
        └── bin/
            └── main.rs    # Main application entry point
```

### Important Files

#### `flake.nix`

Defines the reproducible development environment with:
- Rust stable toolchain with RISC-V target (`riscv32imac-unknown-none-elf`)
- probe-rs tools for flashing
- esp-generate for project templates
- USB libraries for device communication
- Development tools (git, minicom, usbutils)

#### `Cargo.toml`

Rust project configuration with:
- BLE dependencies (trouble-host, esp-radio)
- Embassy async runtime
- Hardware abstraction layers
- Logging infrastructure

#### `rust-toolchain.toml`

Specifies:
- Stable Rust channel
- `rust-src` component (for no_std)
- Target: `riscv32imac-unknown-none-elf`

**RISC-V Target Breakdown:**
- `riscv32` - 32-bit RISC-V architecture
- `i` - Base integer instruction set
- `m` - Multiply/divide extension
- `a` - Atomic instructions extension
- `c` - Compressed instructions extension
- `unknown-none-elf` - No OS, bare metal ELF binary

---

## Development Environment

### Nix Flake Overview

The `flake.nix` provides a hermetic development environment. When you run `nix develop`, you get:

**Rust Toolchain:**
- Rust 1.92.0 (stable)
- rust-src for embedded development
- rust-analyzer for IDE support
- clippy for linting
- RISC-V target support

**ESP32 Tools:**
- probe-rs 0.30.0 (flashing, debugging)
- esp-generate 1.2.0 (project templates)

**System Libraries:**
- libudev for USB device access
- openssl, pkg-config for builds

### Entering the Environment

```bash
cd ~/code/esp32-c6-ble
nix develop
```

You'll see:
```
ESP32-C6 BLE Development Environment (probe-rs)
==============================================
Rust version: rustc 1.92.0
probe-rs version: 0.30.0
esp-generate version: 1.2.0

Quick start:
  1. Generate project: esp-generate --chip esp32c6 my-ble-project
  2. Build and flash: cargo run --release
  3. Monitor logs: probe-rs attach --chip esp32c6
```

All tools are now in your PATH, isolated from your system.

---

## Building and Flashing

### USB Setup (WSL Only)

If using WSL, you need USB passthrough:

**Windows PowerShell (as Administrator):**
```powershell
# Install usbipd-win
winget install --interactive --exact dorssel.usbipd-win

# List devices
usbipd list

# Find your ESP32-C6 (VID:PID = 303a:1001)
# Bind and attach (replace 2-3 with your BUSID)
usbipd bind --busid 2-3
usbipd attach --wsl --busid 2-3
```

**WSL Terminal:**
```bash
# Verify device is visible
lsusb | grep Espressif
# Should show: Bus 001 Device 002: ID 303a:1001 Espressif USB JTAG/serial debug unit

# Fix permissions (temporary)
sudo chmod 666 /dev/bus/usb/001/002

# Or permanent fix
sudo sh -c 'echo "SUBSYSTEM==\"usb\", ATTR{idVendor}==\"303a\", MODE=\"0666\"" > /etc/udev/rules.d/99-esp32.rules'
sudo udevadm control --reload-rules
sudo udevadm trigger
```

### Build Process

```bash
cd ~/code/esp32-c6-ble
nix develop

cd ble-demo
cargo build --release
```

**Build Configuration:**
- Optimization level: `s` (optimize for size)
- LTO: `fat` (Link-Time Optimization)
- Debug info included for debugging

**Output:**
```
target/riscv32imac-unknown-none-elf/release/ble-demo
```

### Flashing to ESP32-C6

**Method 1: probe-rs run (flash + monitor)**
```bash
probe-rs run --chip esp32c6 target/riscv32imac-unknown-none-elf/release/ble-demo
```

This will:
1. Connect to ESP32-C6
2. Erase flash
3. Program the binary
4. Reset and start execution
5. Attach debugger and show logs

**Method 2: probe-rs flash (flash only)**
```bash
probe-rs flash --chip esp32c6 target/riscv32imac-unknown-none-elf/release/ble-demo
```

**Method 3: cargo run (from project directory)**
```bash
cargo run --release
```
(Uses `.cargo/config.toml` settings)

### Monitoring Logs

If you flashed without monitoring:
```bash
probe-rs attach --chip esp32c6
```

This connects to the running device and displays RTT logs in real-time.

---

## Code Explanation

### Main Application Flow

**File:** `ble-demo/src/bin/main.rs`

#### 1. Initial Setup (Lines 1-37)

```rust
#![no_std]
#![no_main]
```
- `no_std`: No standard library (bare metal)
- `no_main`: Custom entry point (not `fn main()`)

```rust
extern crate alloc;
```
- Enables heap allocation (dynamic memory)

```rust
const CONNECTIONS_MAX: usize = 1;
const L2CAP_CHANNELS_MAX: usize = 1;
```
- BLE configuration: 1 connection, 1 L2CAP channel

#### 2. Hardware Initialization (Lines 41-51)

```rust
rtt_target::rtt_init_defmt!();
```
- Initialize RTT (Real-Time Transfer) for logging via JTAG

```rust
let config = esp_hal::Config::default().with_cpu_clock(CpuClock::max());
let peripherals = esp_hal::init(config);
```
- Set CPU to max speed (160MHz)
- Get access to all hardware peripherals

```rust
esp_alloc::heap_allocator!(#[esp_hal::ram(reclaimed)] size: 65536);
```
- Allocate 64KB heap for dynamic allocations
- Uses reclaimed RAM from bootloader

```rust
let timg0 = TimerGroup::new(peripherals.TIMG0);
let sw_interrupt = esp_hal::interrupt::software::SoftwareInterruptControl::new(peripherals.SW_INTERRUPT);
esp_rtos::start(timg0.timer0, sw_interrupt.software_interrupt0);
```
- Configure Embassy async executor
- Set up timer and software interrupt for task scheduling

#### 3. BLE Initialization (Lines 55-61)

```rust
let radio_init = esp_radio::init().expect("Failed to initialize Wi-Fi/BLE controller");
```
- Initialize radio hardware (shared WiFi/BLE controller)
- Configures PHY, MAC, and baseband

```rust
let transport = BleConnector::new(&radio_init, peripherals.BT, Default::default()).unwrap();
```
- Create BLE transport layer
- Connects radio to Bluetooth peripheral

```rust
let ble_controller = ExternalController::<_, 1>::new(transport);
```
- Wrap transport in HCI controller
- `1` = max 1 concurrent HCI command

```rust
let mut resources: HostResources<DefaultPacketPool, CONNECTIONS_MAX, L2CAP_CHANNELS_MAX> = HostResources::new();
let _stack = trouble_host::new(ble_controller, &mut resources);
```
- Allocate BLE stack resources
- Create Trouble host stack
- Ready for BLE operations!

#### 4. Main Loop (Lines 66-69)

```rust
loop {
    info!("Hello world!");
    Timer::after(Duration::from_secs(1)).await;
}
```
- Async loop running forever
- Logs message every second via RTT
- Embassy scheduler handles other tasks

### Current Behavior

When flashed, you'll see:
```
[INFO] Embassy initialized!
[INFO] Hello world!
[INFO] Hello world!
[INFO] Hello world!
...
```

The BLE stack is initialized but not actively doing anything yet (no advertising, no services).

---

## BLE Stack Details

### Trouble Host Stack

**Trouble** is a pure-Rust BLE host implementation with goals:
- ✅ Bluetooth qualification
- ✅ no_std/no_alloc compatible
- ✅ Async-first design
- ✅ Modular architecture

**Architecture:**
```
Application Layer (Your Code)
    ↓
GATT (Generic Attribute Profile)
    ↓
ATT (Attribute Protocol)
    ↓
L2CAP (Logical Link Control)
    ↓
HCI (Host Controller Interface)
    ↓
Controller (esp-radio)
    ↓
Hardware (ESP32-C6 Radio)
```

### Key BLE Concepts

#### GAP (Generic Access Profile)

Controls device discovery and connection:
- **Broadcaster**: Sends advertisements (connectionless)
- **Observer**: Scans for advertisements (connectionless)
- **Peripheral**: Advertises and accepts connections
- **Central**: Scans and initiates connections

#### GATT (Generic Attribute Profile)

Defines data exchange structure:
- **Profile**: Collection of services (e.g., Heart Rate Profile)
- **Service**: Group of characteristics (e.g., Heart Rate Service)
- **Characteristic**: Single data point (e.g., Heart Rate Measurement)
- **Descriptor**: Metadata about characteristic

**Example Structure:**
```
Heart Rate Profile
└── Heart Rate Service (UUID: 0x180D)
    ├── Heart Rate Measurement Characteristic (UUID: 0x2A37)
    │   ├── Properties: Notify
    │   └── Value: <heart rate in bpm>
    └── Body Sensor Location Characteristic (UUID: 0x2A38)
        ├── Properties: Read
        └── Value: <sensor location>
```

---

## Next Steps

### 1. Add BLE Advertising

Make your device discoverable by nearby Bluetooth devices.

**Example goals:**
- Advertise with device name "ESP32-C6-BLE"
- Include service UUIDs
- Set advertising interval
- Handle connections

**Resources:**
- [Trouble examples: advertising](https://github.com/embassy-rs/trouble/tree/main/examples)
- [ESP32 Rust Book: BLE GAP](https://esp32.implrust.com/bluetooth/ble/gap.html)

### 2. Create GATT Services

Define characteristics that expose functionality.

**Example ideas:**
- **LED Control**: Write characteristic to toggle LED
- **Button State**: Notify characteristic for button presses
- **Sensor Data**: Read characteristic for temperature/humidity
- **Battery Level**: Standard battery service (UUID: 0x180F)

**Resources:**
- [Trouble examples: GATT server](https://github.com/embassy-rs/trouble/tree/main/examples)
- [ESP32 Rust Book: BLE GATT](https://esp32.implrust.com/bluetooth/ble/gatt.html)
- [Bluetooth SIG Assigned Numbers](https://www.bluetooth.com/specifications/assigned-numbers/)

### 3. Handle BLE Events

Respond to connections, disconnections, reads, writes.

**Tasks to spawn:**
- Advertising task
- Connection handler task
- GATT server task
- Application logic task

### 4. Test with Mobile Apps

**iOS:**
- LightBlue (free)

**Android:**
- nRF Connect (free)

**Desktop:**
- bluetoothctl (Linux)
- Bluetooth Explorer (Windows)

### 5. Add More Features

- **Security**: Pairing, bonding, encryption
- **Multiple connections**: Increase CONNECTIONS_MAX
- **Notifications**: Push data to connected devices
- **WiFi integration**: Combine BLE provisioning with WiFi
- **Low power modes**: Deep sleep between advertisements

---

## Troubleshooting

### Build Issues

**Error: can't find crate for `core`**
```
= note: the `riscv32imac-unknown-none-elf` target may not be installed
```

**Solution:** Update `flake.nix` target to match `rust-toolchain.toml`:
```nix
targets = [ "riscv32imac-unknown-none-elf" ];
```

### Flash Issues

**Error: Permission denied (os error 13)**

**Solution:** Grant USB permissions:
```bash
sudo chmod 666 /dev/bus/usb/001/002
```

**Error: The debug probe could not be created**

**Solution:** Check USB device is attached:
```bash
lsusb | grep Espressif
probe-rs list
```

### Runtime Issues

**No logs appearing:**
- Ensure `rtt_target::rtt_init_defmt!()` is called
- Use `probe-rs run` or `probe-rs attach`, not just `flash`
- Check RTT buffer size in build

**Device not responding:**
- Reset ESP32-C6 (press RESET button)
- Re-flash the firmware
- Check power supply (use USB 2.0 port if USB 3.0 has issues)

### WSL-Specific Issues

**USB device not visible in WSL:**
```bash
# Windows PowerShell (Admin)
usbipd attach --wsl --busid 2-3
```

**Device detaches randomly:**
- Use `usbipd attach --wsl --busid 2-3 --auto-attach` for persistence
- Avoid USB hubs if possible

---

## References

### Official Documentation

- [ESP32-C6 Technical Reference](https://www.espressif.com/sites/default/files/documentation/esp32-c6_technical_reference_manual_en.pdf)
- [esp-rs Book](https://docs.esp-rs.org/book/)
- [Embassy Book](https://embassy.dev/book/)
- [Trouble Documentation](https://embassy.dev/trouble/)
- [probe-rs Documentation](https://probe.rs/)

### Learning Resources

- [impl Rust for ESP32](https://esp32.implrust.com/) - Comprehensive tutorial book
- [Bluetooth Low Energy Primer](https://www.bluetooth.com/bluetooth-resources/the-bluetooth-low-energy-primer/)
- [Nordic BLE Fundamentals Course](https://academy.nordicsemi.com/courses/bluetooth-low-energy-fundamentals/)

### Code Examples

- [Trouble Examples](https://github.com/embassy-rs/trouble/tree/main/examples/esp32)
- [esp-hal Examples](https://github.com/esp-rs/esp-hal/tree/main/examples)
- [ESP32 Rust Projects](https://github.com/ImplFerris/esp32-projects)

### Community

- [esp-rs Matrix Chat](https://matrix.to/#/#esp-rs:matrix.org)
- [Embassy Matrix Chat](https://matrix.to/#/#embassy-rs:matrix.org)
- [Rust Embedded Matrix](https://matrix.to/#/#rust-embedded:matrix.org)

---

## Project Status

**Current State:** ✅ Basic BLE stack initialized

**Working:**
- ✅ Build and flash pipeline
- ✅ USB-JTAG debugging
- ✅ RTT logging
- ✅ Embassy async runtime
- ✅ BLE controller and host initialization

**To Do:**
- ⬜ BLE advertising
- ⬜ GATT service definitions
- ⬜ Connection handling
- ⬜ Characteristic read/write/notify
- ⬜ Example application (LED control, sensor data, etc.)

---

## License

This project is for educational purposes. Individual components have their own licenses:
- esp-hal: Apache-2.0 / MIT
- trouble-host: Apache-2.0 / MIT
- Embassy: Apache-2.0 / MIT

---

**Happy Hacking! 🦀🔵**

For questions or issues, refer to the [esp-rs documentation](https://docs.esp-rs.org/) or join the [Matrix chat](https://matrix.to/#/#esp-rs:matrix.org).
