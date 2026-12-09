# Desktop 2D Ultrasonic Radar Scanner

A real-time 2D proximity radar built with an Arduino UNO R3, an SG90 servo, an HC-SR04 ultrasonic sensor, and a live MATLAB polar-plot GUI. Designed as a benchtop proof-of-concept for ADAS obstacle detection and factory-floor AGV safety zones.

## Hardware & Pinout
| Component | Pin / Connection | Notes |
| :--- | :--- | :--- |
| **SG90 Servo** | Signal: Pin 9 (PWM) | Powered via isolated MB102 5V rail with common `GND` to UNO R3 |
| **HC-SR04 Ultrasonic** | `Trig`: Pin 10, `Echo`: Pin 11 | Powered via UNO R3 `5V` and `GND` |
| **Active Buzzer** | `+`: Pin 8, `-`: `GND` | Triggers audible proximity alert under 20 cm |

## Key Engineering Features
* **Power Isolation:** Separated motor actuation onto an external 5V breadboard supply sharing a common ground with the microcontroller to prevent current-spike brownouts.
* **Non-Blocking Rangefinding:** Applied a 30 ms `pulseIn()` timeout (~5 m max range) to prevent sweep stuttering when no echo returns.
* **Time-of-Flight Calculation:** Converted round-trip microsecond echo duration to one-way distance using `d = (t * 0.0343) / 2`.
* **Live MATLAB Telemetry:** Streamed comma-separated `angle,distance` CSV packets over 9600-baud Serial into a live polar radar display.

## How to Run
1. Upload `arduino/radar_code.ino` to the Arduino UNO R3.
2. Power on the MB102 5V breadboard supply.
3. Close the Arduino Serial Monitor, update the `port` variable in `matlab/ultrasonic_radar.m`, and run the script.
