import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

/// Mock Zero-Knowledge Proof animation for hackathon demo
/// Shows "securing data" without actual cryptographic implementation
class ZKPAnimationOverlay extends StatelessWidget {
  const ZKPAnimationOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.9),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated shield icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF00E5FF),
                  width: 2,
                ),
              ),
              child: Center(
                child: LoadingAnimationWidget.fourRotatingDots(
                  color: const Color(0xFF00E5FF),
                  size: 60,
                ),
              ),
            )
                .animate()
                .scale(
                  duration: 1500.ms,
                  begin: const Offset(0.8, 0.8),
                  end: const Offset(1.0, 1.0),
                )
                .then()
                .scale(
                  duration: 1500.ms,
                  begin: const Offset(1.0, 1.0),
                  end: const Offset(0.8, 0.8),
                ),

            const SizedBox(height: 32),

            // Status text
            const Text(
              'GENERATING ZERO-KNOWLEDGE PROOF',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00E5FF),
                letterSpacing: 2,
              ),
            )
                .animate()
                .fadeIn(duration: 500.ms)
                .then()
                .fadeOut(duration: 500.ms),

            const SizedBox(height: 8),

            const Text(
              'Securing Medical Data...',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white54,
              ),
            )
                .animate()
                .fadeIn(delay: 300.ms, duration: 500.ms),

            const SizedBox(height: 24),

            // Technical details (mock)
            _buildTechnicalStep('Encrypting payload', 0),
            _buildTechnicalStep('Stripping identifiers', 300),
            _buildTechnicalStep('Generating proof', 600),
            _buildTechnicalStep('Verifying integrity', 900),
          ],
        ),
      ),
    );
  }

  Widget _buildTechnicalStep(String text, int delayMs) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock_outline,
            size: 16,
            color: const Color(0xFF00E5FF).withOpacity(0.7),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white54,
              fontFamily: 'monospace',
            ),
          ),
        ],
      )
          .animate()
          .fadeIn(delay: Duration(milliseconds: delayMs), duration: 300.ms)
          .then()
          .fadeOut(
            delay: Duration(milliseconds: delayMs + 1500),
            duration: 300.ms,
          ),
    );
  }
}
