# Smart Hearing Assistant 🎧
## 📸 Application Screenshots

### Login
![Login](login.png)

### Signup
![Signup](signup.png)

### Dashboard
![Dashboard](dashboard.png)

### Hearing Test
![Hearing Test](hearing-test.png)

### History
![History](history.png)

### Profile Settings
![Profile Settings](profile-settings.png)

A state-of-the-art Flutter mobile and web application designed to act as an intelligent, age-adaptive hearing test companion. Engineered around advanced Human-Computer Interaction (HCI) concepts, the application prioritizes accessibility, real-time error prevention, and clean aesthetic feedback.
---

## 🌟 Core System Features

### 1. Frontend-Only Demo Mode
- **Zero-Crash Evaluation**: All backend operations, Firebase authentication, Firestore logs, and ML diagnostic API pipelines are fully decoupled and beautifully mocked at the service layer.
- **Chrome Web Ready**: Allows seamless, instantaneous execution on the web (`flutter run -d chrome`) or local device emulators without requiring complex Google Cloud credentials or server setup.

### 2. Adaptive HCI Hearing Test
- **Early-Termination Flow**: Initiates Tone Screening with an age-calibrated starting frequency.
  - If the user selects **"Heard"**, the system registers normal hearing, skips detailed testing, and navigates immediately to the results page to save testing time.
  - If the user selects **"Not Heard"**, the test branches into a detailed diagnostic loop, assessing the auditory response across 6 distinct lower fallback frequencies.
- **Age-Adaptive Frequencies**: The starting frequency and the 6 lower fallbacks are loaded dynamically from an age-calibrated lookup matrix stretching from **3 to 122 years** (e.g. `20000 Hz` for adolescents down to `6000 Hz` for seniors).

### 3. Dynamic UI Theme Adaptation
The interface dynamically transforms its entire user experience structure to suit the user's specific age group:
- **Child Mode (Ages 3–10)**: Pastel warm theme, colorful bubble elements, cartoon character emojis (🧸, 🐱, 🔊, 👂), playful inquiries (*“Can you hear this sound?”*), and massive bubbly tap buttons (*"Yes! 👂" / "No 🚫"*).
- **Adult Mode (Ages 11–50)**: Standard clean, highly modern professional medical-themed aesthetic.
- **Elderly Mode (Ages 51–122)**: Pure high-contrast layout, bold oversized typography (up to 38px) for low-vision support, clear sequential progress markers (*"Step X of Y"*), and robust tall accessibility tap targets (button height: 72px) for easy touch interaction.

### 4. Interactive Security & Validation Portals
- **HCI Registration Validation**: Rejects empty inputs, ensures standard name constraints, and validates Gmail accounts strictly against authorized patterns (`[name]@gmail.com`).
- **Keystroke Password Checklist**: Visual verification checklist (length, uppercase, lowercase, numbers, and special characters) that shifts dynamically from red cancels to green checkmarks upon meeting complexity criteria.
- **Password Obscure Toggles**: Eye icons integrated at the textfield suffix layer to obscure or reveal passwords dynamically.
- **Disable-Until-Valid finalizers**: Buttons (such as in Signup and Change Password settings) remain completely disabled until the form is error-free, preventing premature form submissions.

---

## 💻 Installation & Setup

To open, run, and explore the Smart Hearing Assistant project on any workspace, install the following core SDKs and IDE plugins.

### Required Software
1. **Flutter SDK**: Install stable Flutter version `^3.10.8` or newer. [Get Flutter SDK](https://docs.flutter.dev/get-started/install).
2. **Android Studio**: Download and install Android Studio (Giraffe or newer). [Get Android Studio](https://developer.android.com/studio).
3. **IDE Plugins**:
   - Open Android Studio -> Settings/Preferences -> **Plugins**.
   - Search for and install the **Flutter** plugin.
   - Search for and install the **Dart** plugin.

---

## 🚀 Commands to Run

To run the application locally or in web browsers, open a terminal (or the terminal panel in Android Studio) inside the project root folder and execute:

### 1. Fetch Dependencies
Installs all required package dependencies locally:
```bash
flutter pub get
```

### 2. Run the Application (Desktop/Emulator)
Launches the application on a connected Android phone, iOS device, or emulator:
```bash
flutter run
```

### 3. Run the Application (Web/Chrome)
Launches the application instantly inside a Google Chrome web window (highly portable and recommended for quick demos):
```bash
flutter run -d chrome
```

---

## 📁 Project Portability & Clean Architecture

- **Android Studio Compatibility**: The project contains all necessary configuration hooks. It can be opened directly inside Android Studio (`File -> Open` and select the repository root directory). Once opened, the IDE will automatically read the `.iml` and package descriptors, allowing you to select your target emulator and click the green **Run** button directly.
- **Pre-Cleaned Assets**: Generative cache directories (`build/`, `.dart_tool/`, `.idea/`, `.flutter-plugins`, and `.flutter-plugins-dependencies`) have been pre-excluded via a strict `.gitignore` rule, ensuring that copying the project to another laptop results in a swift, clean compilation without stale configurations.
