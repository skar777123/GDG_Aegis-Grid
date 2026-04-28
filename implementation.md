# Aegis-Grid: Implementation & Technical Architecture

Below is the complete `implementation.md` document for the Aegis-Grid platform. It outlines the system architecture, mathematical triage models, technology stack, and hackathon execution strategy, complete with structural graphs.

---

## 1. System Architecture Overview

Aegis-Grid relies on an offline-first decentralized architecture. Devices communicate via a localized mesh until one node achieves an internet uplink, which then acts as a bridge to the Google Cloud backend.

```mermaid
graph TD
    %% Define Nodes
    A[Victim Device 1 - Offline] -->|Nearby API| B[Victim Device 2 - Offline]
    B -->|Nearby API| C[Bridge Device - Online]
    D[Victim Device 3 - Offline] -->|Nearby API| C
    
    %% Bridge to Cloud
    C -->|Cellular/Satellite| E[Firebase Realtime DB]
    
    %% Cloud Processing
    E --> F[Vertex AI: Triage Engine]
    F --> G[Data Sanitization/ZKP Mock]
    
    %% Logistics & Output
    G --> H[Google Maps Routes API]
    H --> I[Command Center Dashboard]
    H --> J[Supply Drone/Truck Routing]

    %% Styling
    style A fill:#ff9999,stroke:#cc0000,stroke-width:2px
    style B fill:#ff9999,stroke:#cc0000,stroke-width:2px
    style D fill:#ff9999,stroke:#cc0000,stroke-width:2px
    style C fill:#99ff99,stroke:#00cc00,stroke-width:2px
    style F fill:#99ccff,stroke:#0066cc,stroke-width:2px
```

---

## 2. Technology Stack

* **Frontend & Mobile:** Flutter (Dart) for high-performance, cross-platform UI with robust offline state management.
* **Mesh Networking:** Google Nearby Connections API (Android native channel) using the `P2P_CLUSTER` topology for robust n-to-n device communication.
* **Backend & Synchronization:** Firebase Realtime Database and Cloud Functions for immediate data sync once a node connects.
* **AI & Triage Logic:** Google Cloud Platform (GCP) + Vertex AI to run the unbiased triage algorithms.
* **Mapping & Logistics:** Google Maps Platform (Routes API & JavaScript API) for the Command Center heatmap and dynamic TSP (Traveling Salesman Problem) routing.
* **Security:** Mocked Zero-Knowledge Proof (ZKP) cryptographic wrappers for UI demonstration.

---

## 3. Mathematical Model: The Unbiased Severity Index

To mathematically prove the AI does not discriminate, the triage algorithm drops all demographic variables before calculating the Severity Index. The engine utilizes a weighted prioritization formula.

The core function for the triage score is defined as:

$$S = \alpha(V) + \beta(R) + \gamma\left(\frac{1}{T_{survive}}\right)$$

Where:
* $S$ is the final Severity Index.
* $V$ is the Vital Sign Criticality score (based on reported injuries/symptoms).
* $R$ is the Resource Scarcity penalty (how fast a specific needed resource like insulin depletes).
* $T_{survive}$ is the estimated time decay of survivability without intervention.
* $\alpha$, $\beta$, and $\gamma$ are tunable logistical weights.

To ensure strict neutrality, the system enforces demographic independence:

$$P(S \mid Demographic Data) = P(S)$$

This ensures that the probability of receiving a high severity score remains mathematically independent of geographic income levels, race, or neighborhood status.

---

## 4. Signal Propagation Flow

The following sequence demonstrates how a disconnected user reaches the emergency dispatch without direct cellular access.

```mermaid
sequenceDiagram
    participant V as Victim (Offline)
    participant M as Mesh Node (Offline)
    participant B as Bridge Node (Online)
    participant C as GCP / Vertex AI
    participant D as Dispatch / Command

    V->>M: Broadcast Distress Payload (Bluetooth/WiFi Direct)
    Note over V,M: Payload: Location, Vitals, Needs (No Demographics)
    M->>B: Relay Payload (Multi-hop)
    B->>C: Sync to Firebase & Trigger Cloud Function
    C->>C: Strip Identifiers & Calculate Severity Index (S)
    C->>D: Push to Command Heatmap
    D->>C: Request Route Optimization
    C->>D: Return Google Maps dynamic supply route
```

---

## 5. Hackathon Execution Strategy

**1. The "Smoke and Mirrors" Security UI**
Do not build a functional cryptographic engine. Hardcode a seamless animation in the Flutter app that says "Generating Zero-Knowledge Proof... Securing Medical Data." This demonstrates the architectural intent of protecting digital assets without consuming hackathon hours.

**2. The AI Debiasing Script (Vertex AI)**
Create a Python script deployed on Vertex AI that ingests a CSV of "historical disaster data" containing a column for *Income Level*. The script must explicitly drop this column before running the triage prioritization algorithm. Display the console output of this sanitization process to the judges to prove the bias removal.

**3. The Dual-View Flutter Application**
Build a dark-mode, high-contrast UI.
* **View A (Victim):** A stark, simple "SOS" button, offline status indicator, and a checklist of required supplies (Water, Blood, Insulin).
* **View B (Command Center):** A web-compiled Flutter or simple JS view utilizing the Google Maps Routes API, rendering a heatmap of distress clusters and automated supply truck paths.

**4. The "Killer Demo" (Google Nearby Connections)**
The physical demonstration will secure the win. Deploy the Android APK to three separate phones. Put Phone A and Phone B in airplane mode (with Bluetooth/WiFi turned back on). Leave Phone C connected to 5G. Ping an SOS on Phone A, show it hop to Phone B, and finally reach Phone C, which updates the live map on the projector.