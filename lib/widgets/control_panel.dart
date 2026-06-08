import 'package:flutter/material.dart';

/// Control panel containing controls to toggle streaming updates and rate limits.
class ControlPanel extends StatelessWidget {
  final bool isPaused;
  final Duration interval;
  final VoidCallback onPlayPauseToggle;
  final ValueChanged<Duration> onIntervalChanged;

  const ControlPanel({
    super.key,
    required this.isPaused,
    required this.interval,
    required this.onPlayPauseToggle,
    required this.onIntervalChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B), // slate-800
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF334155).withOpacity(0.8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Play/Pause & Status
          Row(
            children: [
              // Dynamic status dot indicator
              _buildStatusIndicator(),
              const SizedBox(width: 12),
              
              // Status text
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isPaused ? 'STREAM PAUSED' : 'STREAM ACTIVE',
                    style: TextStyle(
                      color: isPaused ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isPaused 
                        ? 'Ticker suspended' 
                        : 'Updating every ${interval.inMilliseconds / 1000}s',
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          // Action Buttons
          Row(
            children: [
              // Interval selector speed control
              const Text(
                'Rate:',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(width: 8),
              _buildIntervalButton(const Duration(milliseconds: 500), '0.5s'),
              const SizedBox(width: 6),
              _buildIntervalButton(const Duration(seconds: 1), '1.0s'),
              const SizedBox(width: 6),
              _buildIntervalButton(const Duration(seconds: 2), '2.0s'),
              
              const SizedBox(width: 16),
              const VerticalDivider(width: 1, color: Color(0xFF334155)),
              const SizedBox(width: 16),
              
              // Play / Pause Button
              IconButton(
                onPressed: onPlayPauseToggle,
                style: IconButton.styleFrom(
                  backgroundColor: isPaused 
                      ? const Color(0xFF10B981).withOpacity(0.15) 
                      : const Color(0xFFEF4444).withOpacity(0.15),
                  foregroundColor: isPaused ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  padding: const EdgeInsets.all(12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isPaused 
                          ? const Color(0xFF10B981).withOpacity(0.4) 
                          : const Color(0xFFEF4444).withOpacity(0.4),
                    ),
                  ),
                ),
                icon: Icon(isPaused ? Icons.play_arrow : Icons.pause, size: 22),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator() {
    return _AnimatedStatusDot(isPaused: isPaused);
  }

  Widget _buildIntervalButton(Duration targetInterval, String label) {
    final bool isSelected = interval == targetInterval;
    return InkWell(
      onTap: () => onIntervalChanged(targetInterval),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6366F1) : const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFF818CF8) : const Color(0xFF334155),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFFF8FAFC) : const Color(0xFF94A3B8),
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _AnimatedStatusDot extends StatefulWidget {
  final bool isPaused;

  const _AnimatedStatusDot({required this.isPaused});

  @override
  State<_AnimatedStatusDot> createState() => _AnimatedStatusDotState();
}

class _AnimatedStatusDotState extends State<_AnimatedStatusDot> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color baseColor = widget.isPaused ? const Color(0xFFF59E0B) : const Color(0xFF10B981);
    
    if (widget.isPaused) {
      return Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: baseColor,
          shape: BoxShape.circle,
        ),
      );
    }

    return FadeTransition(
      opacity: CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: baseColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: baseColor.withOpacity(0.6),
              blurRadius: 6,
              spreadRadius: 2,
            ),
          ],
        ),
      ),
    );
  }
}
