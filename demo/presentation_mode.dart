import 'dart:async';
import 'package:flutter/material.dart';

/// Presentation mode for hackathon demo
/// Automates the demo flow for judges
class PresentationMode {
  final Function(String) onNarration;
  final Function(int) onStepComplete;
  Timer? _timer;
  int _currentStep = 0;

  PresentationMode({
    required this.onNarration,
    required this.onStepComplete,
  });

  /// Demo steps with timing and narration
  static const List<DemoStep> steps = [
    DemoStep(
      duration: 3000,
      narration: "Welcome to Aegis-Grid. When disaster strikes and cellular networks fail...",
      action: "intro",
    ),
    DemoStep(
      duration: 4000,
      narration: "Victims can send SOS signals even without internet connectivity.",
      action: "show_victim_view",
    ),
    DemoStep(
      duration: 5000,
      narration: "The signal broadcasts via Bluetooth and WiFi Direct to nearby devices...",
      action: "show_mesh_broadcast",
    ),
    DemoStep(
      duration: 4000,
      narration: "Each device relays the signal, creating a mesh network...",
      action: "show_mesh_relay",
    ),
    DemoStep(
      duration: 5000,
      narration: "When a bridge device with internet is reached, the signal syncs to Firebase.",
      action: "show_cloud_sync",
    ),
    DemoStep(
      duration: 5000,
      narration: "Vertex AI calculates the Severity Index - completely unbiased, based only on medical need.",
      action: "show_ai_triage",
    ),
    DemoStep(
      duration: 4000,
      narration: "The Command Center displays real-time distress locations on the map.",
      action: "show_command_center",
    ),
    DemoStep(
      duration: 5000,
      narration: "Optimal supply routes are calculated using Google Maps Routes API.",
      action: "show_route_optimization",
    ),
    DemoStep(
      duration: 3000,
      narration: "Aegis-Grid: Decentralized Emergency Response. Saving lives when networks fail.",
      action: "conclusion",
    ),
  ];

  /// Start automated presentation
  void start() {
    _currentStep = 0;
    _runStep();
  }

  void _runStep() {
    if (_currentStep >= steps.length) {
      onNarration("Presentation complete. Thank you.");
      return;
    }

    final step = steps[_currentStep];
    onNarration(step.narration);

    _timer = Timer(Duration(milliseconds: step.duration), () {
      onStepComplete(_currentStep);
      _currentStep++;
      _runStep();
    });
  }

  /// Stop presentation
  void stop() {
    _timer?.cancel();
  }

  /// Manual step forward
  void nextStep() {
    _timer?.cancel();
    if (_currentStep < steps.length) {
      final step = steps[_currentStep];
      onNarration(step.narration);
      onStepComplete(_currentStep);
      _currentStep++;
    }
  }

  /// Manual step backward
  void prevStep() {
    _timer?.cancel();
    if (_currentStep > 0) {
      _currentStep--;
      final step = steps[_currentStep];
      onNarration(step.narration);
    }
  }
}

class DemoStep {
  final int duration;
  final String narration;
  final String action;

  const DemoStep({
    required this.duration,
    required this.narration,
    required this.action,
  });
}

/// Presentation overlay widget
class PresentationOverlay extends StatelessWidget {
  final bool isActive;
  final int currentStep;
  final String currentNarration;

  const PresentationOverlay({
    super.key,
    required this.isActive,
    required this.currentStep,
    required this.currentNarration,
  });

  @override
  Widget build(BuildContext context) {
    if (!isActive) return const SizedBox.shrink();

    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.7),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // Progress indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                PresentationMode.steps.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index <= currentStep
                        ? const Color(0xFF00E5FF)
                        : Colors.white38,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Narration text
            Container(
              margin: const EdgeInsets.all(32),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A2E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF00E5FF)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'DEMO MODE',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF00E5FF),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentNarration,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
