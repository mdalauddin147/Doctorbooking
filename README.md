# Healthcare Plus 🏥

<p center="center">
  <img src="assets/screenshots/login.png" width="250" alt="Login" />
  <img src="assets/screenshots/register.png" width="250" alt="Register" />
  <img src="assets/screenshots/dashboard.png" width="250" alt="Dashboard" />
</p>

<p center="center">
  <img src="assets/screenshots/doctor_profile.png" width="250" alt="Doctor Profile" />
  <img src="assets/screenshots/chat.png" width="250" alt="Chat" />
  <img src="assets/screenshots/call.png" width="250" alt="Call" />
</p>

A modern, full-stack Healthcare Application built with **Flutter** and **Firebase**. Healthcare Plus connects patients with doctors through a seamless, real-time interface, offering features from appointment booking to high-quality video consultations.

## ✨ Key Features

### 👤 User Roles
-   **Patient**: Book appointments, chat with doctors, and manage health profiles.
-   **Doctor**: Manage appointments (Accept/Decline), consult via chat/video, and maintain a professional profile.
-   **Admin**: System-wide management and verification (Extensible).

### 🔐 Authentication & Security
-   **Firebase Auth**: Secure login with Email/Password and **Google Sign-In**.
-   **Email Verification**: Mandatory Gmail verification for all new accounts to ensure valid users.
-   **Role-Based Access**: Automatic routing based on user type (Patient, Doctor, or Admin).

### 📅 Appointment System
-   **Seamless Booking**: Patients can browse specialist categories and book slots.
-   **Approval Workflow**: Appointments remain 'Pending' until manually accepted by the doctor.
-   **Real-time Updates**: Instant status changes across the patient and doctor dashboards.

### 💬 Communication
-   **Modern Chat UI**: Real-time messaging with gradient bubbles, "Online" status indicators, and a clean, floating interface.
-   **Video & Voice Calls**: Integrated **WebRTC** video calls with a premium "Glassmorphism" control UI.
-   **Status Badges**: Visual indicators for appointment and verification states.

## 🛠️ Tech Stack
-   **Frontend**: Flutter (Dart)
-   **Backend**: Firebase (Firestore, Authentication)
-   **Real-time Communication**: WebRTC
-   **State Management**: Provider

## 🚀 Getting Started

### Prerequisites
-   Flutter SDK
-   A Firebase Project

### Installation
1.  **Clone the repository**:
    ```bash
    git clone https://github.com/[your-username]/healthcare-plus.git
    ```
2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```
3.  **Configure Firebase**:
    -   Add your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) to the respective directories.
4.  **Run the app**:
    ```bash
    flutter run
    ```

## 🧹 Code Quality
The codebase is maintained with high standards:
-   **0 Analyze Issues**: Verified clean with `flutter analyze`.
-   **Modern Patterns**: Uses the latest Flutter 3.x features (e.g., `Color.withValues` instead of deprecated `withOpacity`).

---
Developed with ❤️ by [Alauddin Ansari]
