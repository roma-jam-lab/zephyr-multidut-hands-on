# SPDX-License-Identifier: Apache-2.0

import logging
import re
import time

from twister_harness import Shell

logger = logging.getLogger(__name__)


def test_usb_enumeration(shells: list[Shell]):
    assert len(shells) == 2

    host, device = shells

    logger.info("Initialize USB device")
    lines = device.exec_command("usbd defcfg")
    assert any("USB initialized" in line for line in lines)

    logger.info("Initialize USB host")
    lines = host.exec_command("usbh init")
    assert any("USB host initialized" in line for line in lines)

    logger.info("Enable USB host")
    lines = host.exec_command("usbh enable")
    assert any("USB host enabled" in line for line in lines)

    logger.info("Enable USB device")
    lines = device.exec_command("usbd enable")
    assert any("USB enabled" in line for line in lines)

    logger.info("Wait for USB enumeration")

    addresses = []
    deadline = time.monotonic() + 10

    while time.monotonic() < deadline:
        time.sleep(1)

        lines = host.exec_command("usbh device list")

        addresses = [
            int(line.strip())
            for line in host.get_filtered_output(lines)
            if line.strip().isdigit()
        ]

        if addresses:
            break

    assert len(addresses) == 1, "USB enumeration failed"

    address = addresses[0]
    logger.info("USB device discovered: address %d", address)

    lines = host.exec_command(
        f"usbh device descriptor device {address}"
    )

    descriptor = "\n".join(lines)

    assert re.search(
        r"idVendor\s+0x2fe3\b", descriptor, re.IGNORECASE
    )
    assert re.search(
        r"idProduct\s+0xffff\b", descriptor, re.IGNORECASE
    )

    logger.info("USB enumeration successful")