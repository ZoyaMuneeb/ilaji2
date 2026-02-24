# 💊 Ilaji — Medicine Scanner App

**Ilaji** (علاجي) is a mobile app that helps you understand your medicines instantly. Point your phone camera at any medicine label or packaging, and Ilaji will scan and read the text automatically, then display clear usage instructions in a language you can understand.

Built with Flutter for Android and iOS.

> 🌐 **Try the web version:** [ilaji.vercel.app](https://ilaji.vercel.app)

---

## 📱 What Does the App Do?

1. **Scan** — Point your camera at a medicine box, strip, or label
2. **Read** — The app uses OCR (Optical Character Recognition) to extract the text from the medicine
3. **Understand** — Ilaji looks up the medicine and displays clear, plain-language usage instructions
4. **Stay Safe** — Get information about dosage, warnings, and how to use the medicine correctly

---

## 🚀 Running the App on Your Android Phone

You have **two options**: run it directly from the web, or install it on your Android device.

---

### ✅ Option 1: Use the Web Version (Easiest — No Setup Required)

Just open your browser and go to:

👉 **[https://ilaji2.vercel.app](https://ilaji2.vercel.app)**

This works on any Android phone browser (Chrome recommended). No installation needed.

> ⚠️ Note: Camera scanning works best in the installed app version. The web version may have limited camera access depending on your browser settings.

---

### ✅ Option 2: Install on Android (Recommended for Full Features)

To run this app on your Android phone, you'll need to set it up from the source code. Follow these steps carefully — no technical experience needed.

---

#### 🧰 Step 1: Install the Required Tools on Your Computer

You'll need a Windows, Mac, or Linux computer for this step.

**A. Install Flutter**

Flutter is the framework the app is built with. It's free.

1. Go to [https://docs.flutter.dev/get-started/install](https://docs.flutter.dev/get-started/install)
2. Choose your operating system (Windows / macOS / Linux)
3. Follow the instructions on that page to download and install Flutter
4. Once installed, open a terminal (on Windows: search "Command Prompt"; on Mac: search "Terminal") and type:
   ```
   flutter doctor
   ```
   This checks everything is set up correctly. You should see mostly green checkmarks. Don't worry about the iOS or Chrome ones — you only need Android.

**B. Install Android Studio**

Android Studio lets you connect your phone to your computer and install the app.

1. Download it free from [https://developer.android.com/studio](https://developer.android.com/studio)
2. Install it and open it once — it will automatically install the Android tools you need
3. Inside Android Studio, go to **SDK Manager** (under the Settings/Tools menu) and make sure **Android SDK** is installed

---

#### 📥 Step 2: Download the App Code

1. Go to [https://github.com/ZoyaMuneeb/ilaji2](https://github.com/ZoyaMuneeb/ilaji2)
2. Click the green **"Code"** button
3. Click **"Download ZIP"**
4. Once downloaded, find the ZIP file on your computer and extract/unzip it
5. You'll get a folder called `ilaji2-main` — remember where you saved it

---

#### 📲 Step 3: Connect Your Android Phone

1. On your Android phone, go to **Settings → About Phone**
2. Tap **"Build Number"** 7 times in a row — this unlocks Developer Options
3. Go back to **Settings → Developer Options** (it may be under "System" or "Additional Settings" depending on your phone)
4. Turn on **USB Debugging**
5. Connect your phone to your computer with a USB cable
6. A popup will appear on your phone asking **"Allow USB Debugging?"** — tap **Allow**

---

#### ▶️ Step 4: Install and Run the App

1. Open your terminal / command prompt
2. Navigate to the project folder by typing:
   ```
   cd path/to/ilaji2-main
   ```
   Replace `path/to/ilaji2-main` with the actual location of the folder on your computer.
   For example on Windows:
   ```
   cd C:\Users\YourName\Downloads\ilaji2-main
   ```
   On Mac:
   ```
   cd /Users/YourName/Downloads/ilaji2-main
   ```
3. Install the app's dependencies by typing:
   ```
   flutter pub get
   ```
   Wait for this to finish.
4. Make sure your phone is connected, then type:
   ```
   flutter run
   ```
5. Flutter will build the app and install it directly onto your phone. This takes a few minutes the first time. Once done, the app will open automatically on your phone.

---

#### 🏠 Step 5: Keep the App on Your Phone

After running `flutter run`, the app is installed on your phone. You can now:
- Disconnect your phone from the computer
- Find the **Ilaji** app icon on your home screen or app drawer
- Open and use it any time — no computer needed going forward

---

## ❓ Troubleshooting

**The app won't install / I see errors after `flutter run`**
→ Run `flutter doctor` again and fix any issues it flags. The most common fix is making sure Android SDK is properly installed in Android Studio.

**My phone isn't being detected**
→ Make sure USB Debugging is turned on (Step 4). Try a different USB cable — some cables are charge-only and don't transfer data.

**The camera isn't scanning properly**
→ Make sure you've granted the app **camera permission** when it asks. If you accidentally denied it, go to phone Settings → Apps → Ilaji → Permissions → Camera → Allow.

**The app opens but medicine lookup isn't working**
→ Double-check your `.env` file has the correct API key with no extra spaces or quotation marks around it.

**I see a "flutter: command not found" error**
→ Flutter wasn't added to your system PATH during installation. Revisit the Flutter install guide for your operating system at [docs.flutter.dev](https://docs.flutter.dev/get-started/install).

---

## 🗂️ Project Structure (For Developers)

```
ilaji2/
├── lib/              # Main app source code (Dart)
├── android/          # Android-specific configuration
├── ios/              # iOS-specific configuration
├── assets/           # Images and static files
├── web/              # Web deployment files
├── .env              # API keys (do not share publicly)
├── pubspec.yaml      # App dependencies and configuration
└── README.md         # This file
```

---

## 🛠️ Built With

- [Flutter](https://flutter.dev/) — cross-platform mobile framework
- [Dart](https://dart.dev/) — programming language
- OCR (Optical Character Recognition) — for reading medicine labels
- Deployed on [Vercel](https://vercel.com/) (web version)

