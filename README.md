# Zephyr Multi-DUT: One Test, Two Boards, Endless Scenarios

A hands-on collection of multi-device hardware tests using Zephyr, Twister and pytest.

## About

The goal of this project is to demonstrate Zephyr's Multi-DUT capabilities through small, reproducible examples that can be run on a desk without a dedicated test lab.

The examples reuse existing Zephyr applications wherever possible, focusing on test orchestration rather than embedded application development.

## Examples

| Interface | DUT 0 | DUT 1 | Test | Status |
| --- | --- | --- | --- | --- |
| USB | Host | Device | Enumeration and device descriptors | Implemented |

## Hardware

For the USB enumeration example, my setup is:

- Two [Freenove ESP32-S3-WROOM](https://store.freenove.com/products/fnk0085) development boards.
- One USB Type-C cable to connect the boards.
- Two USB cables to connect the boards to the PC.

The boards use the following upstream Zephyr board target:

`esp32s3_devkitc/esp32s3/procpu`

```text
                  PC (Twister + pytest)
                     /             \
          /dev/ttyACM0           /dev/ttyACM1
                   /                 \
         +----------------+    +----------------+
         | DUT 0          |    | DUT 1          |
         | ESP32-S3       |    | ESP32-S3       |
         | USB host       |----| USB device     |
         +----------------+    +----------------+
                  USB connection under test
```

## Getting started

The following instructions assume a Linux environment.

### 1. Prerequisites

Install the required host tools, Python and a compatible Zephyr SDK according to the [Zephyr Getting Started Guide](https://docs.zephyrproject.org/latest/develop/getting_started/index.html).

### 2. Prepare the environment

Create a workspace and clone this repository:

```bash
mkdir zephyr-multidut
cd zephyr-multidut

git clone https://github.com/roma-jam-lab/zephyr-multidut-hands-on.git
```

Run the setup script:

```bash
./zephyr-multidut-hands-on/scripts/setup.sh
```

> **Note:**
> This will take a while...

The script:

- Creates a Python virtual environment.
- Installs West.
- Initializes the West workspace.
- Fetches Zephyr and its modules.
- Installs Python dependencies and `esptool`.
- Fetches the Espressif binary blobs.
- Exports the Zephyr CMake package.
- Prepares the environment activation script.

The upstream Zephyr revision is specified in [west.yml](west.yml).
The manifest imports only the modules required for the current examples, reducing the workspace size and setup time.

### 3. Activate the environment

From the workspace root:

```bash
source activate.sh
cd zephyr-multidut-hands-on
```

### 4. Prepare the hardware map

Connect both boards to the PC and connect their native USB ports together.

Create a local hardware map from the provided example:

```bash
cp hardware/hardware-map.example.yaml hardware/hardware-map.yaml
```

Adjust the serial ports and device IDs according to your hardware setup.

The following fixtures are used for the USB enumeration test:

| DUT | Fixture | Serial port in my setup |
| --- | --- | --- |
| USB host | `usb_host` | `/dev/ttyACM0` |
| USB device | `usb_device` | `/dev/ttyACM1` |

The local hardware map is excluded from version control.

### 5. Run the USB enumeration test

From the hands-on repository directory:

```bash
west twister \
    -T tests/usb/enumeration \
    -s multidut.usb.enumeration \
    -p esp32s3_devkitc/esp32s3/procpu \
    --device-testing \
    --hardware-map hardware/hardware-map.yaml \
    --log-level debug \
    -j 1
```

Twister builds both USB shell applications, assigns the boards, flashes them and runs the pytest scenario.

The test verifies USB enumeration and checks the vendor and product IDs of the connected USB device.

## Useful links

- [Zephyr Project](https://github.com/zephyrproject-rtos/zephyr)
- [Zephyr Twister documentation](https://docs.zephyrproject.org/latest/develop/test/twister.html)
- [Zephyr USB shell sample](https://github.com/zephyrproject-rtos/zephyr/tree/main/samples/subsys/usb/shell)
- [Freenove ESP32-S3-WROOM](https://store.freenove.com/products/fnk0085)

## License

Licensed under the [Apache License, Version 2.0](LICENSE).
