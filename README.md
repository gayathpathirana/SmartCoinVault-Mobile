
# Smart Coin Vault | Intelligent Digital Savings Platform

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-Cross--Platform-02569B?logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Dart-Programming%20Language-0175C2?logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/Android-Supported-3DDC84?logo=android&logoColor=white" />
  <img src="https://img.shields.io/badge/iOS-Development%20Target-000000?logo=apple&logoColor=white" />
  <img src="https://img.shields.io/badge/Project-Development-orange" />
</p>

<p align="center">
  <strong>Transforming physical coin savings into an intelligent digital experience.</strong>
</p>

---

## Overview

**Smart Coin Vault** is an IoT-oriented digital savings solution designed to modernize traditional coin collection through automated coin management and a cross-platform mobile application.

The mobile application is developed using Flutter and Dart, providing users with a centralized interface to monitor savings, track coin deposits, manage financial goals, and review transaction activity.

The long-term system vision combines a physical ESP32-based coin management device with a mobile application through wireless communication.

This repository contains the mobile application component of the Smart Coin Vault project.

## Key Features

- **User Authentication** — Account registration and login.
- **Savings Dashboard** — View total savings and account information.
- **Coin Management** — Monitor Sri Lankan Rs. 1, Rs. 2, Rs. 5 and Rs. 10 coin collections.
- **Coin Summary** — View coin quantities and their accumulated values.
- **Savings Goals** — Set a target and monitor savings progress.
- **Transaction History** — Review previous coin deposit records.
- **Profile Management** — Manage personal account information and profile settings.
- **Account Separation** — Maintain separate locally stored data for different user accounts.

## Application Screens

| Screen | Purpose |
|---|---|
| Login | User authentication |
| Registration | New account creation |
| Dashboard | Savings overview |
| Coin Summary | Coin quantities and values |
| Savings Goals | Target and progress tracking |
| Transaction History | Deposit activity |
| Settings | Account and application settings |

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application framework |
| Dart | Application programming language |
| Android Studio | Development environment |
| SharedPreferences | Local prototype data storage |
| Material Design | Mobile interface components |
| Git & GitHub | Source control and project hosting |

## System Architecture

The planned solution consists of two major components:

**1. Mobile Application**

The Flutter application provides the user interface, account management, savings information, and transaction records.

**2. Physical Smart Coin Vault Device**

The planned ESP32-based device will manage physical coin processing and collect coin information using the connected hardware components.

**Communication Layer**

Wireless communication, planned through Wi-Fi, will connect the physical device and mobile application to exchange savings and coin information.

> Note: Physical device integration and live ESP32 communication are planned development stages and are not yet implemented in this repository.

## Project Structure

```text
SmartCoinVault-Mobile/
│
├── android/                 # Android platform configuration
├── ios/                     # iOS platform configuration
├── lib/
│   ├── screens/             # Application screens
│   ├── services/            # Account and data services
│   ├── theme/               # Application theme and colours
│   └── main.dart            # Application entry point
│
├── test/                    # Application tests
├── web/                     # Web platform configuration
├── macos/                   # macOS platform configuration
├── linux/                   # Linux platform configuration
├── windows/                 # Windows platform configuration
│
├── pubspec.yaml             # Dependencies and project configuration
├── pubspec.lock             # Dependency versions
├── analysis_options.yaml    # Dart analysis settings
└── README.md                # Project documentation
```

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android Emulator or a physical Android device

### Installation

**1. Clone the repository**

```bash
git clone https://github.com/gayathpathirana/SmartCoinVault-Mobile.git
```

**2. Navigate to the project directory**

```bash
cd SmartCoinVault-Mobile
```

**3. Install dependencies**

```bash
flutter pub get
```

**4. Check connected devices**

```bash
flutter devices
```

**5. Run the application**

```bash
flutter run
```

## Current Development Status

- [x] Flutter mobile application foundation
- [x] Login and registration interfaces
- [x] Savings dashboard
- [x] Coin summary
- [x] Savings goal management
- [x] Transaction history
- [x] Local account data separation
- [x] Settings and profile management
- [ ] Physical ESP32 device integration
- [ ] Live Wi-Fi communication
- [ ] End-to-end hardware and mobile testing
- [ ] iOS build and physical-device testing

## Future Development

Future improvements include:

- Real-time coin data synchronization.
- ESP32-based device connectivity.
- Live savings updates from physical coin deposits.
- Enhanced security and account authentication.
- Cloud-based data synchronization.
- Expanded reporting and savings analytics.
- iOS deployment and device testing.

## Project Information

**Project:** Smart Coin Vault

**Component:** Cross-Platform Mobile Application

**Framework:** Flutter

**Institution:** Uva Wellassa University of Sri Lanka

**Academic Year:** 2026

## Author

**Mr. K.P.G.D.Pathirana**

Department of Computer Science & Informatics

Uva Wellassa University of Sri Lanka

---

<p align="center">
  <strong>Smart Coin Vault</strong><br/>
  Intelligent Savings. Connected Technology. Smarter Management.
</p>
