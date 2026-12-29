# PortraLock

A small pixel e-ink artifact, made in the shape of a padlock. Wear it as a badge or an amulet, hang it from your keys, or carry it as a totem.

Display your words, art, pictures, QR codes, sigils and more, held without any power at all.

**Load your art here: [0xjuaner.github.io/portralock](https://0xjuaner.github.io/portralock/)**

**Sold out at CCC, thank you! 🖤** I'm planning about 20 more kits. [Message me](https://github.com/0xJuaner) if you'd like one.

<img src="images/portralock.jpg" alt="Finished PortraLock with a yellow frame, showing a QR code" width="400">

- [How it works](#how-it-works)
- [What's in the kit](#whats-in-the-kit)
- [Build your kit](#build-your-kit)
- [Load your art](#load-your-art)
- [Flash the firmware](#flash-the-firmware)
- [Troubleshooting](#troubleshooting)
- [Contact and feedback](#contact-and-feedback)
- [Technical details](#technical-details)
- [Make one from scratch](#make-one-from-scratch)
- [License](#license)

## How it works

An RP2040 drives a 200 × 200 black and white e-ink screen. You plug the keychain in over USB-C, send it an image from your browser, and unplug it. E-ink only needs power to change the picture, so there is no battery and nothing to charge.

The last image is also saved on the chip and redrawn each time you plug it in.

## What's in the kit

| Part | Qty | Notes |
|---|---|---|
| PortraLock board | 1 | All the tiny parts are already soldered |
| RP2040-Zero | 1 | Already flashed. This is the part you solder |
| 1.54" e-ink screen (GDEY0154D67) | 1 | Thin glass, handle with care |
| 3D-printed frame | 1 | |
| Acrylic window | 2 | Front and back |
| Acrylic cap | 1 | |
| Foam pads | 2 | Go on the back of the screen |
| M2 × 8 mm self-tapping screw | 2 | |

**You also need:** a soldering iron with a fine tip, solder, a small Phillips screwdriver and a USB-C **data** cable. Flux helps a lot.

## Build your kit

> **⚠️ The board finish contains lead.** Solder in a ventilated room, don't eat or drink while you work, and wash your hands afterwards. Keep the parts away from children.

> **⚠️ Keep USB unplugged** while you solder and while you connect or remove the screen. The board makes about ±20 V when the screen refreshes, so don't touch the parts while it is plugged in.

### 1. Check the chip

Plug the RP2040-Zero into your computer on its own. It should show up as a USB serial device. Unplug it again.

If you are using your own RP2040-Zero, [flash the firmware](#flash-the-firmware) first.

### 2. Solder the RP2040-Zero

| Before | After |
|---|---|
| ![Bare board with the small parts and the cutout](images/board-front.jpg) | ![RP2040-Zero soldered over the cutout, USB-C at the bottom](images/chip-soldered.jpg) |

1. Place the module flat on the side of the board that has the small parts, over the rectangular cutout. The buttons and the USB-C connector face **you**, and the USB-C connector points to the **bottom edge**, opposite the keyring hole.
2. Line up the pads and solder **one** of the pads listed below.
3. Check that the module is flat and straight. If it isn't, reheat that pad and adjust.
4. Solder the other pads on the list. The solder should join the gold edge of the module to the silver pad on the board.
5. Look for bridges between neighbouring pads.

Only these eight pads are needed. The names are printed on the module:

- **Left side**, with the keyring hole at the top: **8, 7, 6, 5, 3, 2** (skip 4)
- **Right side:** **3V3** and **GND**
- ⚠️ Leave the two bottom pads empty: 0 and 5V. These are the first pads on each side of the USB-C connector. Excessive solder there might prevent the board from fitting properly in the case.

Take care with **8**. It sits in the corner, and its pad on the board points up towards the keyring hole instead of to the side.

You can solder the remaining pads too, for a stronger hold.

### 3. Attach the screen

![Ribbon in the closed connector, with the back of the screen visible](images/ribbon-connected.jpg)

1. Turn the board over. The ribbon connector is white with a black flap.
2. Gently flip the black flap **up** to open it.
3. Hold the screen above the board with its **back facing you**. Slide the ribbon straight into the white side of the connector, from the keyring side, as far as it goes.
4. Press the black flap **down flat** to lock the ribbon, as in the photo.

### 4. Test it before you close the case

Hold the board and screen so that nothing metal touches them, and plug it in. Look at the **front** of the screen. It flashes for a moment and then shows **PLUG ME IN!**, or the last image that was stored.

If it doesn't, go to [Troubleshooting](#troubleshooting). It is much easier to fix now. Unplug it before you continue.

### 5. Close the case

![Two foam pads on the back of the screen, at the end away from the ribbon](images/foam-on-screen.jpg)

1. Stick the two foam pads to the back of the screen, in the corners **away from the ribbon**. They press the screen against the front window.
2. Fold the screen down over the board, so that it faces outwards. Let the ribbon bend in a soft curve and never crease it.
3. Slide the **back window** into the rear slot of the frame.
4. Slide the **board with the screen** into the middle slot, with the USB-C connector towards the hole in the bottom.
5. Slide the **front window** into the front slot.
6. Put the **cap** on, with the keyring loop through its slot.
7. Drive in the two screws. Stop as soon as they are snug, because too much force can crack the acrylic.

Peel any protective film off the acrylic before you slide it in.

## Load your art

1. Plug the keychain into a computer with a USB-C data cable.
2. Open **[0xjuaner.github.io/portralock](https://0xjuaner.github.io/portralock/)** in Chrome or Edge. Firefox has also worked on a Mac, after allowing access to the serial port.
3. Click **Connect keychain** and pick the device.
4. Choose a tab:
   - **Import image:** crop, adjust and dither a picture
   - **Pixel board:** draw on a 100 × 100 grid
   - **QR code:** a link, text, contact card or PGP fingerprint
5. Click **Send to keychain**, wait for the screen to finish, and unplug.

Everything is generated in your browser and nothing is uploaded. iPhones are not supported.

## Flash the firmware

Kits come already flashed. You only need this for a blank RP2040-Zero, or to update or change the firmware.

### Option A: drag and drop

1. Download [`Portralock_receiver.uf2`](https://github.com/0xJuaner/portralock/raw/main/Firmware/Portralock_receiver.uf2).
2. Hold the **BOOT** button on the RP2040-Zero while you plug it in.
3. A drive called `RPI-RP2` appears. Copy the `.uf2` file onto it.
4. The drive disappears and the chip restarts with the new firmware.

### Option B: Arduino IDE

1. In **Settings → Additional boards manager URLs**, add:

   ```
   https://github.com/earlephilhower/arduino-pico/releases/download/global/package_rp2040_index.json
   ```

2. In the **Boards Manager**, install **Raspberry Pi Pico/RP2040** by Earle F. Philhower, III.
3. In the **Library Manager**, install **GxEPD2** and its dependencies.
4. Open [`Firmware/Portralock_receiver/Portralock_receiver.ino`](Firmware/Portralock_receiver/Portralock_receiver.ino).
5. Select the board **Waveshare RP2040 Zero**.
6. Under **Tools → Flash Size**, pick an option **with a filesystem**, for example `2MB (Sketch: 1984KB, FS: 64KB)`. Without it, images are not saved.
7. Click **Upload**. If no port shows up, hold **BOOT** while you plug the board in and try again.

**Check it:** open the Serial Monitor and send `PING`. The answer should be `EINK 1 200x200 fs=1`. Close the Serial Monitor afterwards, because only one program can use the port at a time.

## Troubleshooting

| Problem | Try this |
|---|---|
| Screen doesn't change | Unplug, open the flap, push the ribbon fully in and close it again. Then reheat the eight pads listed in [step 2](#2-solder-the-rp2040-zero), with some flux |
| Computer doesn't see the keychain | Use another cable, as many only charge. If that doesn't help, flash the firmware again |
| The web page can't connect | Close the Arduino Serial Monitor and any other tab that uses the keychain |
| Image is gone after replugging | Send `PING`. If it says `fs=0`, flash again with a Flash Size that has a filesystem |
| Image is upside down | Change `ROTATION` (0 to 3) at the top of the sketch and upload again |

## Contact and feedback

- **Problem with your kit?** [Open an issue](https://github.com/0xJuaner/portralock/issues)
- **Built one?** I'd love to see it and hear what you think: [get in touch](https://github.com/0xJuaner)

## Technical details

- **Microcontroller:** RP2040-Zero module, USB-C
- **Screen:** Good Display GDEY0154D67, 1.54", 200 × 200, 1 bit, SSD1681 controller, 24-pin 0.5 mm ribbon
- **Screen supply:** boost circuit on the board that makes about ±20 V from 3.3 V, based on Good Display's DESPI-C02 adapter
- **Board:** 2 layers, 1.6 mm, designed in KiCad
- **Size with case:** about 41 × 66 × 18 mm
- **Firmware:** Arduino, with GxEPD2 and LittleFS

### Pinout

| Screen signal | Ribbon pin | RP2040-Zero |
|---|---|---|
| BUSY | 9 | GP8 |
| RES# | 10 | GP7 |
| D/C# | 11 | GP6 |
| CS# | 12 | GP5 |
| SCL | 13 | GP2 |
| SDA | 14 | GP3 |
| VDDIO, VCI | 15, 16 | 3V3 |
| VSS | 17 | GND |

BS1 (ribbon pin 8) is tied to GND, which selects 4-wire SPI.

### Components on the board

| Reference | Part | Package | LCSC |
|---|---|---|---|
| C1, C6, C12 | 1 µF / 50 V | 0805 | C28323 |
| C2, C3, C4, C5, C9, C10, C11 | 4.7 µF / 25 V | 0805 | C1779 |
| D1, D2, D3 | MBR0530 | SOD-123 | C77336 |
| L1 | 10 µH | FNR4018S | C167808 |
| Q1 | Si1308EDL | SOT-323 | C469327 |
| R1 | 10 kΩ | 0603 | C25804 |
| R2 | 0.47 Ω | 0805 | C491238 or C25040 |
| FPC1 | HC-FPC-05-09-24RLTAG | 24-pin, 0.5 mm | C5213757 |
| U2 | RP2040-Zero | Module | Soldered by hand |

### USB protocol

You can write your own tools for it. The commands go over USB serial:

| Send | Answer |
|---|---|
| `PING` | `EINK 1 200x200 fs=1` |
| `IMG1` + 5000 bytes of image + 2 bytes of CRC16 | `ACK`, then `OK saved` or `OK unsaved`. On failure, `ERR crc` or `ERR timeout` |

The image is 1 bit per pixel, row by row, leftmost pixel in the highest bit, 1 = black. The checksum is CRC16-CCITT (polynomial `0x1021`, start value `0xFFFF`), high byte first. Don't open the port at 1200 baud, because that restarts the chip into its bootloader.

## Make one from scratch

- **Board:** the files for JLCPCB are in [`KiCad/production`](KiCad/production): Gerbers (`.zip`), parts list (`_bom.csv`) and placement (`_positions.csv`). Parts sit on both sides, so choose **Standard** assembly. Deselect U2, and check the rotation of Q1 in the preview, as it came in turned by 180° on our order.
- **Frame:** 3D print [`Case/u_frame_v4.stl`](Case/u_frame_v4.stl).
- **Windows:** cut [`Case/acrylic_window_outline_v4.dxf`](Case/acrylic_window_outline_v4.dxf) **twice** from 3 mm acrylic.
- **Cap:** cut [`Case/acrylic_cap_outline_v4.dxf`](Case/acrylic_cap_outline_v4.dxf) once from 3 mm acrylic.
- **Changes to the case:** edit [`Case/Portralock.scad`](Case/Portralock.scad) in OpenSCAD. Measure your acrylic first, because sheets are often a little thinner or thicker than 3 mm.

### What's in this repo

```
docs/       Web app, served by GitHub Pages
Firmware/   Arduino sketch
KiCad/      Schematic, board and production files
Case/       Frame, windows and cap
images/     Photos for this README
LICENSES/   Full licence texts
```

## License

Copyright © 2026 [0xJuaner](https://github.com/0xJuaner)

- **Hardware** (`KiCad/`, `Case/` and `images/`): [CERN-OHL-S v2](LICENSES/CERN-OHL-S-2.0.txt)
- **Software** (`Firmware/` and `docs/`): [GPL-3.0](LICENSES/GPL-3.0.txt)

You can build, change and share PortraLock. If you distribute a modified version, or products made from it, share your source files under the same licences. The design files and code come without any warranty. The licence texts have the full terms.

Source: <https://github.com/0xJuaner/portralock>

**A friendly request, not a licence condition:** if you sell these, please use your own name for them and link back here.
