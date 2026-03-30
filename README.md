# ✈️ Airman Mobile App - Pilot Logbook
A robust, offline-first Flutter application designed for pilots to log flight details seamlessly across Windows and Mobile platforms. This project addresses the Level 1 Assessment requirements by implementing a synchronized local-to-cloud data architecture.

---

## 📑 Project Overview

  This application allows pilots to maintain a digital logbook that works reliably regardless of internet connectivity. It utilizes a "Local-First" approach, ensuring that critical flight data is never lost due to network instability.

### ✅ Assessment Requirements Met:

    1. Offline-First Persistence: Powered by the Brick library with a local SQLite database.
    
    2. Cloud Synchronization: Full integration with Supabase (PostgreSQL) for remote storage.
    
    3. 3-Step Logging Wizard: A guided Stepper interface for structured data entry.
    
    4. User Authentication: Secure Login/Signup using Supabase Auth.

---
## 🚀 Key Features
### 1. 3-Step Flight Wizard
  The app features a mandatory 3-step wizard to guide the user through logging a flight:
    
    Step 1: Route Details - Input Departure (From) and Arrival (To) ICAO codes.
    
    Step 2: Aircraft & Timing - Log the Aircraft Registration and the calculated Flight Hours.
    
    Step 3: Review & Submit - Final summary check before persisting data.

### 2. Intelligent Syncing
    1. Local Write: Data is saved immediately to a local .sqlite file.
    
    2. Background Sync: The app attempts to "hydrate" and "upsert" data to Supabase. If the network is blocked (e.g., restricted School/Office Wi-Fi), the app queues the data and syncs once a connection is detected.

---

## 🛠️ Technical Implementation

### Data Architecture
The app follows a strict Model-Adapter-Repository pattern.
    
    Model: FlightDetails class with @ConnectOfflineFirstWithSupabase.
    
    Adapter: Generated code that translates Dart objects into both SQL rows and JSON payloads.
    
    Repository: A singleton that manages the flow between SqliteProvider and SupabaseProvider.
### Database Schema (Supabase)

    The flight_data table in Supabase is configured with the following structure:
    | Column | Type | Description |
    | :--- | :--- | :--- |
    | id | uuid | Primary Key (Generated) |
    | user_id | uuid | Foreign Key (Auth UID) |
    | aircraftReg | varchar | Aircraft Registration |
    | TotalHours | float8 | Decimal Flight Hours |
    | startTime | timestamptz | Flight Commencement |

---
## ⚙️ Installation & Setup

### Prerequisites
  Flutter SDK (Stable)
  
  Supabase Account and Project
### Steps

#### Clone the Repository:
    git clone https://github.com/hava-114/airman-mobile-app.git
    
#### Install Dependencies:

    flutter pub get
#### Generate Brick Adapters:
    dart run build_runner build --delete-conflicting-outputs

#### Run the App:
    flutter run

---

## 🎥 Demo Video Highlights

  1. Authentication: Secure login flow.
  
  2. Offline Log: Saving a flight entry while simulating a network disconnection.
  
  3. Wizard UI: Seamless transition through the 3-step Stepper widget.
  
  4. Data Persistence: The logged flight appearing in the dashboard list immediately after entry.
### Video Link
    https://drive.google.com/file/d/13mv_p9iW2Fs7IHQtpJXoIqB0sIHPWhlK/view?usp=sharing

---
