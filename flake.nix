{
  description = "ESP32-C6 BLE Development Environment with Rust and probe-rs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, flake-utils, rust-overlay }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        overlays = [ (import rust-overlay) ];
        pkgs = import nixpkgs {
          inherit system overlays;
        };

        # Rust toolchain with RISC-V support for ESP32-C6
        rustToolchain = pkgs.rust-bin.stable.latest.default.override {
          extensions = [ "rust-src" "rust-analyzer" "clippy" ];
          targets = [ "riscv32imac-unknown-none-elf" ];
        };

      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            # Rust toolchain
            rustToolchain

            # probe-rs tools for flashing and debugging
            probe-rs-tools

            # ESP32 project generation
            esp-generate        # ESP-specific template tool
            cargo-generate      # General template tool (backup)

            # Build dependencies
            pkg-config
            openssl
            libudev-zero
            systemd

            # Serial communication (for logging)
            picocom
            minicom

            # USB tools for device detection
            usbutils

            # Git for cloning examples
            git
          ];

          shellHook = ''
            echo "ESP32-C6 BLE Development Environment (probe-rs)"
            echo "=============================================="
            echo "Rust version: $(rustc --version)"
            echo "Cargo version: $(cargo --version)"
            echo "probe-rs version: $(probe-rs --version 2>/dev/null || echo 'not found')"
            echo "esp-generate version: $(esp-generate --version 2>/dev/null || echo 'not found')"
            echo ""
            echo "Available tools:"
            echo "  - esp-generate: Create ESP32 projects (recommended)"
            echo "  - cargo-generate: Alternative template tool"
            echo "  - probe-rs: Flash and debug ESP32-C6 via USB-JTAG"
            echo "  - cargo run: Build, flash, and run (with probe-rs)"
            echo ""
            echo "Quick start:"
            echo "  1. Generate project: esp-generate --chip esp32c6 my-ble-project"
            echo "  2. Build and flash: cargo run --release"
            echo "  3. Monitor logs: probe-rs attach --chip esp32c6"
            echo ""
            echo "USB devices:"
            lsusb 2>/dev/null | grep -i "espressif\|serial\|usb\|jtag" || echo "  No ESP32 device detected"
            echo ""

            # Set environment variables for ESP development
            export RUST_TARGET="riscv32imac-unknown-none-elf"
          '';

          # Fix for linking issues with USB libraries
          LD_LIBRARY_PATH = "${pkgs.lib.makeLibraryPath [ pkgs.libudev-zero pkgs.systemd ]}";
        };
      }
    );
}
