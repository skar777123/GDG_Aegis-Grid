# Aegis-Grid

> **Decentralized Emergency Response Network**
> 
> Offline-first mesh networking for disaster relief when cellular infrastructure fails.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Enabled-FFCA28?logo=firebase)](https://firebase.google.com)
[![Vertex AI](https://img.shields.io/badge/Vertex_AI-Powered-4285F4?logo=google-cloud)](https://cloud.google.com/vertex-ai)

---

## 🚀 Overview

Aegis-Grid enables emergency communication through a decentralized mesh network. When disasters strike and cellular networks fail, victims can broadcast SOS signals via Bluetooth/WiFi Direct to nearby devices. These signals hop through the mesh until reaching a "bridge" device with internet connectivity, which syncs to Firebase for AI-powered triage and dispatch coordination.

### Key Features

- **📡 Mesh Networking** - Google Nearby Connections API for offline P2P communication
- **🤖 Unbiased AI Triage** - Vertex AI calculates severity scores without demographic bias
- **🗺️ Real-time Command Center** - Live heatmap of distress signals with route optimization
- **🔒 Privacy-Preserving** - Zero-knowledge proof architecture (mocked for demo)

---

## 🏗️ Architecture

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│  Victim Device  │────▶│  Relay Device   │────▶│  Bridge Device  │
│   (Offline)     │ BT  │   (Offline)     │ BT  │   (Online)      │
└─────────────────┘     └─────────────────┘     └────────┬────────┘
                                                         │
                                                         ▼
                                                  ┌──────────────┐
                                                  │   Firebase   │
                                                  │  Realtime DB │
                                                  └──────┬───────┘
                                                         │
                                                         ▼
                                                  ┌──────────────┐
                                                  │   Vertex AI  │
                                                  │  Triage Engine│
                                                  └──────┬───────┘
                                                         │
                                                         ▼
                                                  ┌──────────────┐
                                                  │  Command     │
                                                  │  Center      │
                                                  └──────────────┘
```

---

## 📦 Project Structure

```
aegis-grid/
├── mobile/                 # Flutter Android/iOS app
│   ├── lib/
│   │   ├── main.dart
│   │   ├── screens/
│   │   │   ├── victim_screen.dart
│   │   │   └── command_center_screen.dart
│   │   ├── services/
│   │   │   ├── mesh_service.dart
│   │   │   └── offline_storage_service.dart
│   │   └── widgets/
│   │       ├── zkp_animation.dart
│   │       ├── vitals_checker.dart
│   │       └── supply_selector.dart
│   └── pubspec.yaml
├── web/                    # Flutter Web command center
│   ├── lib/
│   │   ├── main.dart
│   │   ├── screens/
│   │   │   └── dashboard_screen.dart
│   │   ├── services/
│   │   │   └── firebase_service.dart
│   │   └── widgets/
│   │       ├── stats_panel.dart
│   │       └── route_overlay.dart
│   └── pubspec.yaml
├── ai/                     # Vertex AI triage engine
│   └── triage_engine/
│       ├── main.py
│       ├── severity_model.py
│       ├── debiasing.py
│       └── requirements.txt
├── functions/              # Firebase Cloud Functions
│   ├── src/
│   │   ├── index.ts
│   │   ├── triggers/
│   │   └── services/
│   └── package.json
├── demo/                   # Hackathon demo scripts
│   ├── test_mesh.py
│   └── seed_data.py
├── shared/                 # Shared models
│   └── models.dart
├── firebase.json
└── database.rules.json
```

---

## 🔧 Technology Stack

| Component | Technology | Purpose |
|-----------|------------|---------|
| Frontend | Flutter 3.x | Cross-platform mobile + web |
| Mesh Networking | Google Nearby Connections | P2P_CLUSTER topology |
| Backend | Firebase Realtime DB | Real-time sync |
| Cloud Functions | Firebase Functions | Serverless processing |
| AI/ML | Vertex AI | Unbiased triage calculation |
| Maps | Google Maps Platform | Heatmap + route optimization |
| State Management | Provider | Simple reactive state |
| Offline Storage | Hive | Local persistence |

---

## 🧮 Mathematical Model

The Severity Index is calculated using:

$$S = \alpha(V) + \beta(R) + \gamma\left(\frac{1}{T_{survive}}\right)$$

Where:
- **V** = Vital Sign Criticality (0-10)
- **R** = Resource Scarcity penalty
- **T_survive** = Hours until resource depletion
- **α, β, γ** = Tunable weights (default: 0.5, 0.3, 0.2)

### Unbiased Guarantee

$$P(S \mid Demographic Data) = P(S)$$

The system explicitly drops all demographic fields before calculation:
- Income level
- Race/ethnicity
- Neighborhood status
- ZIP code

---

## 🚀 Quick Start

### Prerequisites

- Flutter SDK 3.0+
- Python 3.9+
- Node.js 18+
- Firebase project with:
  - Realtime Database enabled
  - Cloud Functions configured

### 1. Clone & Install

```bash
# Mobile app
cd mobile
flutter pub get

# Web app
cd web
flutter pub get

# AI service
cd ai/triage_engine
pip install -r requirements.txt

# Cloud functions
cd functions
npm install
```

### 2. Configure Firebase

Update `mobile/lib/main.dart` and `web/lib/main.dart` with your Firebase config:

```dart
await Firebase.initializeApp(
  options: FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    projectId: 'YOUR_PROJECT_ID',
  ),
);
```

### 3. Deploy Cloud Functions

```bash
cd functions
npm run build
firebase deploy --only functions
```

### 4. Run the Apps

**Mobile (Victim View):**
```bash
cd mobile
flutter run
```

**Web (Command Center):**
```bash
cd web
flutter run -d chrome
```

---

## 🎯 Demo Mode

### Mesh Network Demo

Run the mesh simulation script to demonstrate offline communication:

```bash
python demo/test_mesh.py
```

This simulates:
1. Phone A (victim, offline) sends SOS
2. Phone B (relay, offline) receives and forwards
3. Phone C (bridge, online) syncs to Firebase

### Generate Demo Data

```bash
python demo/seed_data.py
```

Creates 50 sample distress payloads with realistic severity distribution.

---

## 📊 Command Center Views

### Victim Screen (Mobile)
- Large SOS button
- Injury assessment checklist
- Supply needs selector
- Mesh status indicator
- ZKP animation (demo)

### Command Center (Web)
- Google Maps heatmap
- Real-time distress signals
- Severity-based color coding
- Active route overlay
- Statistics panel

---

## 🔐 Security Considerations

This hackathon implementation includes:

1. **Mocked ZKP** - Animation demonstrates architectural intent
2. **Demographic Stripping** - Explicit column removal before triage
3. **Anonymized Device IDs** - UUID-based, no PII
4. **Firebase Rules** - Basic read/write permissions

For production:
- Implement actual zero-knowledge proofs
- Add end-to-end encryption
- Enable Firebase App Check
- Implement proper authentication

---

## 🏆 Hackathon Demo Script

**For Judges:**

1. **Show Victim View** - Open mobile app, tap SOS
2. **Demonstrate Mesh** - Run `demo/test_mesh.py` with 3 devices
3. **Show Command Center** - Display web dashboard with live updates
4. **Prove Unbiased AI** - Run `ai/triage_engine/debiasing.py`
5. **Show Route Optimization** - Click "Optimize Route" on dashboard

---

## 📝 Implementation Checklist

- [x] Flutter mobile app (Victim view)
- [x] Flutter web app (Command Center)
- [x] Mesh networking service
- [x] Vertex AI triage engine
- [x] Firebase Cloud Functions
- [x] Google Maps integration
- [x] Demo scripts
- [ ] Production ZKP implementation
- [ ] End-to-end encryption
- [ ] Accessibility improvements

---

## 🤝 Team

Built for Google Developer Groups Hackathon

---

## 📄 License

MIT License - See LICENSE file for details

---

## 🙏 Acknowledgments

- Google Nearby Connections API
- Firebase Realtime Database
- Vertex AI
- Google Maps Platform
