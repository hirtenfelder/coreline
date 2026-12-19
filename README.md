# Coreline

Coreline is an embedded speedometer project written in C for the Raspberry Pi Pico 2 W. It reads speed and time from a u-blox NEO-6M GPS receiver and temperature and relative humidity from a DHT22 sensor. The readings are shown on a 160 × 130 pixel ST7735S color LCD mounted in landscape orientation.

## Dashboard

The dashboard is designed to make the current speed the easiest value to read. It displays:

* GPS speed as large digits from 00 to 99 km/h, with a horizontal bar that grows with speed
* GPS time in hours, minutes, and seconds
* GPS status in the top left: green when a valid GPS fix is available and red otherwise
* Temperature and relative humidity along the bottom, each with a small icon
* Placeholders while the GPS fix or the first successful sensor reading is not yet available

The image below is an illustrative mockup with example values, not a photograph of a live device.

![Example dashboard display](assets/dashboard-example.png)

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
