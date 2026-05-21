/// Chef Registration Screen
/// Register home chefs with text/voice input.

import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/api_service.dart';
import '../widgets/voice_input_button.dart';
import '../widgets/ui_kit.dart';

class ChefRegistrationScreen extends StatefulWidget {
  const ChefRegistrationScreen({super.key});

  @override
  State<ChefRegistrationScreen> createState() =>
      _ChefRegistrationScreenState();
}

class _ChefRegistrationScreenState extends State<ChefRegistrationScreen> {
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();
  final _api = ApiService();
  bool _loading = false;
  Map<String, dynamic>? _result;
  String? _error;

  Future<void> _register() async {
    if (_phoneController.text.isEmpty || _messageController.text.isEmpty) {
      setState(() => _error = 'Phone number and message are required');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });

    try {
      final result = await _api.registerChef(
        phone: _phoneController.text.trim(),
        message: _messageController.text.trim(),
      );
      setState(() {
        _result = result;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to register: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ThemedAppBar(
              title: 'Chef Onboarding',
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: glassDecoration(),
              child: const Column(
                children: [
                  Text(
                    'Share Your Cooking',
                    style: TextStyle(
                      color: AppTheme.primaryGreen,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tell us about your food in Urdu, Roman Urdu, or English. Include menu items, prices, location, and delivery info.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Phone input
            const Text(
              'Phone Number',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: '+923001234567',
                prefixIcon: Icon(Icons.phone, color: AppTheme.textMuted),
              ),
            ),
            const SizedBox(height: 20),

            // Message input
            Row(
              children: [
                const Text(
                  'Registration Message',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                VoiceInputButton(
                  size: 40,
                  onResult: (text) {
                    _messageController.text = text;
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _messageController,
              maxLines: 6,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText:
                    'Example: Assalamualaikum, mera naam Sara hai. Main Gulberg Islamabad mein homemade food banati hoon...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),
            // Example hint
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.accentYellow.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.accentYellow.withValues(alpha: 0.3),
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lightbulb, color: AppTheme.accentYellow, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mention: food items, prices, location, monthly plan, delivery',
                      style: TextStyle(
                        color: AppTheme.accentYellow,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Submit button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _loading ? null : _register,
                child: _loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Register Chef 🚀'),
              ),
            ),

            // Error
            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.statusRejected.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                      color: AppTheme.statusRejected, fontSize: 13),
                ),
              ),
            ],

            // Result
            if (_result != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: glassDecoration(
                  color: _result!['status'] == 'success'
                      ? AppTheme.primaryGreen.withValues(alpha: 0.1)
                      : AppTheme.statusPending.withValues(alpha: 0.1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _result!['status'] == 'success'
                              ? Icons.check_circle
                              : Icons.info,
                          color: _result!['status'] == 'success'
                              ? AppTheme.primaryGreen
                              : AppTheme.statusPending,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _result!['message'] ?? 'Done',
                            style: TextStyle(
                              color: _result!['status'] == 'success'
                                  ? AppTheme.primaryGreen
                                  : AppTheme.statusPending,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_result!['chef_profile'] != null) ...[
                      const SizedBox(height: 12),
                      _buildProfileRow(
                          'Name', _result!['chef_profile']['name']),
                      _buildProfileRow(
                          'Location', _result!['chef_profile']['location']),
                      _buildProfileRow(
                          'Phone', _result!['chef_profile']['phone']),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 13,
            ),
          ),
          Expanded(
            child: Text(
              '$value',
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }
}
