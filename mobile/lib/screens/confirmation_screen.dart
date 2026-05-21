/// Confirmation Screen
/// Shows confirmed booking details with chef contact and follow-up.

import 'package:flutter/material.dart';
import 'dart:async';
import '../theme.dart';
import '../services/api_service.dart';
import '../widgets/ui_kit.dart';
import 'rating_screen.dart';

class ConfirmationScreen extends StatefulWidget {
  final String bookingId;
  final Map<String, dynamic> requestData;

  const ConfirmationScreen({
    super.key,
    required this.bookingId,
    required this.requestData,
  });

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen>
    with SingleTickerProviderStateMixin {
  final _api = ApiService();
  Map<String, dynamic>? _followUp;
  bool _loading = true;
  late AnimationController _celebrationController;

  Timer? _timer;
  int _secondsRemaining = 300; // 5 minutes standard
  bool _isCompleting = false;
  String _localStatus = 'confirmed';

  @override
  void initState() {
    super.initState();
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _loadFollowUp();
  }

  Future<void> _loadFollowUp() async {
    try {
      final result = await _api.getFollowUp(widget.bookingId);
      setState(() {
        _followUp = result;
        _localStatus = result['booking_status'] ?? 'confirmed';
        _loading = false;
      });
      _celebrationController.forward();
      _initTimer();
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  void _initTimer() {
    _timer?.cancel();
    if (_localStatus == 'confirmed') {
      _secondsRemaining = computeDeliverySecondsRemaining(
        _followUp?['confirmed_at']?.toString(),
      );

      if (_secondsRemaining > 0) {
        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (!mounted) return;
          if (_secondsRemaining > 1) {
            setState(() {
              _secondsRemaining--;
            });
          } else {
            _timer?.cancel();
            setState(() {
              _secondsRemaining = 0;
            });
            _markBookingCompleted();
          }
        });
      } else {
        _markBookingCompleted();
      }
    }
  }

  Future<void> _markBookingCompleted() async {
    if (_isCompleting) return;
    _isCompleting = true;
    try {
      final result = await _api.completeBooking(widget.bookingId);
      if (result['status'] == 'success') {
        if (mounted) {
          setState(() {
            _localStatus = 'completed';
          });
        }
      }
    } catch (e) {
      debugPrint('Error completing booking: $e');
    } finally {
      _isCompleting = false;
    }
  }

  void _fastForwardDemo() {
    if (_localStatus == 'confirmed' && _secondsRemaining > 5) {
      setState(() {
        _secondsRemaining = 5;
      });
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) return;
        if (_secondsRemaining > 1) {
          setState(() {
            _secondsRemaining--;
          });
        } else {
          _timer?.cancel();
          setState(() {
            _secondsRemaining = 0;
          });
          _markBookingCompleted();
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚡ Fast-forwarding timer to 5s for hackathon review!'),
          backgroundColor: AppTheme.primaryOrange,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _celebrationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ThemedAppBar(
              title: 'Order Confirmed',
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.aiCyan))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Success header
                  ScaleTransition(
                    scale: CurvedAnimation(
                      parent: _celebrationController,
                      curve: Curves.elasticOut,
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        gradient: _localStatus == 'completed'
                            ? AppTheme.confirmGradient
                            : AppTheme.warmGradient,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: (_localStatus == 'completed'
                                    ? AppTheme.mintConfirm
                                    : AppTheme.saffron)
                                .withValues(alpha: 0.35),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            _localStatus == 'completed' ? '🎉' : '🚴‍♂️',
                            style: const TextStyle(fontSize: 56),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _localStatus == 'completed'
                                ? 'Order Completed & Received!'
                                : 'Food is being Prepared!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _followUp?['chef_name'] ?? 'Chef',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Delivery Tracking Section
                  _buildDeliveryTrackingSection(),
                  const SizedBox(height: 24),

                  // Reminder
                  if (_followUp?['reminder'] != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: glassDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.notifications_active,
                                  color: AppTheme.accentYellow, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Reminder',
                                style: TextStyle(
                                  color: AppTheme.accentYellow,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _followUp!['reminder'],
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Chef contact (revealed)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.mintConfirm.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color:
                            AppTheme.primaryGreen.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.contact_phone,
                            color: AppTheme.mintConfirm, size: 28),
                        const SizedBox(height: 8),
                        const Text(
                          'Chef Contact Revealed',
                          style: TextStyle(
                            color: AppTheme.mintConfirm,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _followUp?['chef_phone'] ?? 'N/A',
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  GradientButton(
                    label: 'Rate your experience',
                    icon: Icons.star_rounded,
                    gradient: const LinearGradient(
                      colors: [AppTheme.mango, Color(0xFFFFE566)],
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RatingScreen(
                            bookingId: widget.bookingId,
                            chefName: _followUp?['chef_name'] ?? 'Chef',
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  // Back to home
                  TextButton(
                    onPressed: () {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                    child: const Text(
                      'Back to Home',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryTrackingSection() {
    final minutes = (_secondsRemaining / 60).floor().toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    final double progress = (kDeliveryCountdownSeconds - _secondsRemaining) / kDeliveryCountdownSeconds;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: glassDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _localStatus == 'completed'
                    ? Icons.verified
                    : Icons.delivery_dining,
                color: _localStatus == 'completed'
                    ? AppTheme.mintConfirm
                    : AppTheme.saffron,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                _localStatus == 'completed'
                    ? 'DELIVERY STATUS: COMPLETED'
                    : 'LIVE DELIVERY TRACKING',
                style: TextStyle(
                  color: _localStatus == 'completed'
                      ? AppTheme.primaryGreen
                      : AppTheme.primaryOrange,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
              const Spacer(),
              if (_localStatus != 'completed') ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppTheme.saffron,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'ACTIVE',
                  style: TextStyle(
                    color: AppTheme.saffron,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ] else ...[
                const Icon(
                  Icons.check_circle_outline,
                  color: AppTheme.primaryGreen,
                  size: 16,
                ),
              ]
            ],
          ),
          const SizedBox(height: 20),

          if (_localStatus == 'completed') ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.primaryGreen.withOpacity(0.3),
                ),
              ),
              child: const Column(
                children: [
                  Text(
                    '🎉 Order Completed & Received!',
                    style: TextStyle(
                      color: AppTheme.mintConfirm,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Your fresh homemade meal was successfully delivered. Thank you!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Center(
              child: Column(
                children: [
                  const Text(
                    'Estimated Delivery In:',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$minutes:$seconds',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      fontFeatures: [FontFeature.tabularFigures()],
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      height: 8,
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppTheme.bgDark.withOpacity(0.5),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppTheme.primaryOrange,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Want to speed up the demo? ',
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton.icon(
                        onPressed: _fastForwardDemo,
                        icon: const Icon(
                          Icons.flash_on,
                          size: 14,
                        ),
                        label: const Text(
                          'FAST FORWARD',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              AppTheme.primaryOrange.withOpacity(0.15),
                          foregroundColor: AppTheme.primaryOrange,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(
                              color: AppTheme.saffron,
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
