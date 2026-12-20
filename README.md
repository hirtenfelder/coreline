# Coreline

Coreline is an embedded speedometer project written in C for the Raspberry Pi Pico 2 W. It reads speed and time from a u-blox NEO-6M GPS receiver and temperature and relative humidity from a DHT22 sensor. The readings are shown on a 160 × 128 pixel ST7735S color LCD mounted in landscape orientation.

## Dashboard

The dashboard is designed to make the current speed the easiest value to read. It displays:

* GPS speed as large digits from 00 to 99 km/h, with a horizontal bar that grows with speed
* GPS time in hours, minutes, and seconds
* GPS status in the top left: green when a valid GPS fix is available and red otherwise
* Temperature and relative humidity along the bottom, each with a small icon
* Placeholders while the GPS fix or the first successful sensor reading is not yet available

The image below is an illustrative mockup with example values, not a photograph of a live device.

![Example dashboard display](assets/dashboard-example.png)

## 3D-Printable Enclosure

A first-fit parametric enclosure model is available at [`enclosure/coreline_case.scad`](enclosure/coreline_case.scad). The 85 × 60 mm [Waveshare Pico-to-HAT GPIO Expander](https://www.berrybase.ch/gpio-expander-fuer-raspberry-pi-pico-1x-raspberry-pi-standard-40pin-1x-pico-2-20pin) sits above the 3×AA holder and is retained by four corner clips. The LCD, Pico and extension-pin area are rotated 90° clockwise on the expander board. From left to right they are the extension-pin connectors for GPS and DHT22, the Pico, then the Pico-LCD-1.8. The LCD PCB is 52 × 34.5 mm and extends about 1 mm past the right edge of the expander board. Its active display area is 35.04 × 28.03 mm. The lid has a shallow 5 mm raised strip over the extension-pin connectors. The GPS receiver and DHT22 sit beside the expander; the GPS antenna has a 27 × 27 mm lid opening. Measure the connector height and adjust the raised-strip parameters near the top of the SCAD file before printing. The GPS receiver is the [BerryBase u-blox NEO-6M](https://www.berrybase.ch/u-blox-neo-6m-gps-ttl-empfaenger-inkl.-antenne), whose PCB measures 36 × 26 × 5 mm and ceramic antenna 25 × 25 × 9 mm. The DHT22 breakout with female-female jumper wires is from [BerryBase](https://www.berrybase.ch/dht22-digitaler-temperatur-und-luftfeuchtessensor-mit-breakout-board-jumperkabeln-f-f).

The current enclosure footprint is 140 × 66 mm with a 40 mm base; both printed pieces fit together on a 180 × 180 mm build plate. The LCD/Pico/expander assembly must be lifted to replace the AA cells. The BerryBase listing does not give the DHT22 breakout dimensions, so measure your board and adjust the DHT22 mount parameters near the top of the SCAD file before printing. Check the real fit of the battery holder and stacked electronics too. Keep the GPS ceramic antenna facing outward through the lid opening and avoid covering it with metal.

![Updated enclosure layout with the Pico-to-HAT expander](enclosure/coreline_layout.png)

To prepare a print for Bambu Studio, open the SCAD file in OpenSCAD, select `part = "print"`, render with **F6**, and export the result as STL. Import the STL into Bambu Studio and check the placement of both pieces on the build plate. PETG is a good starting material for a portable case. The antenna opening can be covered with a thin non-metallic plastic window; the sensor vents should remain open.

## Features

* Temperature and humidity measurement using a DHT22 sensor
* GPS time and speed parsing from a u-blox NEO-6M module
* Dashboard output on an ST7735S SPI LCD
* Multicore operation: GPS processing runs on the second Pico core
* Lightweight embedded C implementation

## Hardware Requirements
* Raspberry Pi Pico 2 microcontroller (RP2350 or compatible)
* DHT22 temperature and humidity sensor
* u-blox NEO-6M GPS module
* ST7735S 1.8" SPI LCD (Waveshare or compatible)
* Breadboard and jumper wires

## Build Instructions

Requirements:

* CMake (version 3.13 or newer)
* ARM GCC toolchain (arm-none-eabi-gcc)
* Raspberry Pi Pico 2 SDK

Build steps:

```
git clone https://github.com/hirtenfelder/coreline.git

cd coreline

export PICO_SDK_PATH=/path/to/pico-sdk

mkdir build
cd build
cmake ..
make
```

## Flashing
* Hold the BOOTSEL button on the Pico
* Connect it to your computer via USB
* Copy the generated .uf2 file to the mounted device

## Notes
* The DHT22 sensor requires at least 2 seconds between readings
* GPS modules may take time to acquire a signal
* The current implementation uses a blocking loop
* Error handling is minimal and can be improved

## Future Improvements
* Non-blocking sensor and GPS handling
* Improved error recovery
* Power optimization
* Configurable display layout
* Support for additional sensors
