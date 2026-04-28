# Aegis-Grid Hackathon Setup Guide

Quick setup instructions for running the demo at the hackathon.

---

## ⚡ Quick Start (5 minutes)

### Option A: Run Demo Scripts Only (Recommended for Judges)

If you just want to demonstrate the concept without running the full app:

```bash
# 1. Mesh network simulation
python demo/test_mesh.py

# 2. AI debiasing demonstration
python ai/triage_engine/debiasing.py

# 3. Generate sample data
python demo/seed_data.py
```

---

## 📱 Full App Setup (15 minutes)

### Prerequisites Checklist

- [ ] Flutter SDK installed (`flutter --version`)
- [ ] Python 3.9+ installed (`python --version`)
- [ ] Node.js 18+ installed (`node --version`)
- [ ] Firebase CLI installed (`firebase --version`)
- [ ] Android Studio / VS Code with Flutter extensions

### Step 1: Firebase Project Setup

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create new project: `aegis-grid-demo`
3. Enable **Realtime Database** (start in test mode)
4. Enable **Cloud Functions** (Blaze plan required)
5. Download `google-services.json` for Android

### Step 2: Mobile App Configuration

```bash
cd mobile

# Install dependencies
flutter pub get

# Place firebase config
cp /path/to/google-services.json android/app/

# Run on device/emulator
flutter run
```

### Step 3: Web App Configuration

```bash
cd web

# Install dependencies
flutter pub get

# Create firebase_options.dart
# Visit: https://console.firebase.google.com/project/YOUR_PROJECT/settings/general
# Download Web SDK config and create lib/firebase_options.dart

# Run on Chrome
flutter run -d chrome
```

### Step 4: Deploy Cloud Functions

```bash
cd functions

# Install dependencies
npm install

# Build TypeScript
npm run build

# Deploy
firebase login
firebase deploy --only functions
```

### Step 5: Test the Demo

1. **Open mobile app** on Phone A (set to Victim Mode)
2. **Open mobile app** on Phone B (set to Victim Mode)
3. **Open mobile app** on Phone C (set to Bridge Mode - enable WiFi/data)
4. **Open web app** on laptop (Command Center)
5. **Tap SOS** on Phone A
6. **Watch it propagate** through Phone B to Phone C
7. **See update** on Command Center map

---

## 🎤 Presentation Checklist

### Before Presentation

- [ ] Test all 3 phones have the app installed
- [ ] Command Center laptop connected to projector
- [ ] Demo scripts tested and working
- [ ] Firebase project has test data

### During Presentation

1. **Intro (30 sec)**: Explain the problem - networks fail in disasters
2. **Demo Mesh (2 min)**: Run `demo/test_mesh.py` or show live with phones
3. **Demo AI (1 min)**: Run `ai/triage_engine/debiasing.py`
4. **Show Command Center (1 min)**: Display live map
5. **Conclusion (30 sec)**: Emphasize unbiased, offline-first architecture

---

## 🔧 Troubleshooting

### "No Firebase projects found"
```bash
firebase login
firebase projects:list
```

### "Flutter devices not found"
```bash
flutter devices
# For Android: enable USB debugging on device
# For Chrome: flutter run -d chrome
```

### "Mesh not connecting"
- Ensure Bluetooth and WiFi are enabled (even in airplane mode)
- Devices must be within 5-10 meters
- Android 12+ requires location permission for Bluetooth scanning

### "Cloud Functions deploy failed"
- Ensure Blaze plan is active
- Check `functions/package.json` dependencies
- Run `firebase functions:log` for errors

---

## 📞 Emergency Contacts

If you run into issues during the hackathon:

1. **Flutter issues**: `flutter doctor -v`
2. **Firebase issues**: Check Firebase Console > Functions > Logs
3. **Mesh issues**: Try the Python demo script instead

---

## 🏆 Judge Demo Script

**Narration for live demo:**

> "When disaster strikes, cellular networks are often the first infrastructure to fail. Aegis-Grid solves this by creating a mesh network using devices already in people's pockets.
>
> [Show Phone A - offline]
> This victim has no cell signal, but they can still send an SOS via Bluetooth...
>
> [Tap SOS button]
>
> The signal hops through nearby devices until it reaches a bridge with internet connectivity, which syncs to Firebase.
>
> [Show Phone C - online]
>
> Our Vertex AI engine calculates a severity score - and critically, this calculation is mathematically proven to be unbiased. It considers only medical need, not demographics.
>
> [Show Command Center]
>
> Emergency responders see real-time distress locations on the map, with optimized supply routes calculated via Google Maps.
>
> This is decentralized emergency response - saving lives when networks fail."

---

Good luck at the hackathon! 🚀
