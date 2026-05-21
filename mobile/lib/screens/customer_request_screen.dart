/// Customer Request Screen
/// Submit food requests with text/voice input.

import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/api_service.dart';
import '../widgets/voice_input_button.dart';
import '../widgets/ui_kit.dart';
import 'matches_screen.dart';

class CustomerRequestScreen extends StatefulWidget {
  const CustomerRequestScreen({super.key});

  @override
  State<CustomerRequestScreen> createState() => _CustomerRequestScreenState();
}

class _CustomerRequestScreenState extends State<CustomerRequestScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();
  final _api = ApiService();
  bool _loading = false;
  String? _error;

  Future<void> _submitRequest() async {
    if (_nameController.text.isEmpty || _messageController.text.isEmpty) {
      setState(() => _error = 'Name and message are required');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _api.createCustomerRequest(
        customerName: _nameController.text.trim(),
        customerPhone: _phoneController.text.trim(),
        message: _messageController.text.trim(),
      );

      if (!mounted) return;

      if (result['status'] == 'success') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MatchesScreen(
              requestData: result,
            ),
          ),
        );
      } else {
        setState(() {
          _error = result['message'] ?? 'Something went wrong';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Connection error: $e';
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
              title: 'Find Food',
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
                    'What are you craving?',
                    style: TextStyle(
                      color: AppTheme.primaryOrange,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tell us in Urdu, Roman Urdu, or English. Mention what you want, your location, and budget.',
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

            // Quick examples
            const Text(
              'Try saying:',
              style: TextStyle(
                color: AppTheme.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildQuickChip(
                    '🍚 "Aaj raat biryani chahiye Gulberg mein"'),
                _buildQuickChip(
                    '📅 "Monthly dinner plan under 15k"'),
                _buildQuickChip(
                    '🥗 "Healthy homemade food near F-11"'),
              ],
            ),
            const SizedBox(height: 24),

            // Name
            const Text(
              'Your Name',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Hassaan',
                prefixIcon: Icon(Icons.person, color: AppTheme.textMuted),
              ),
            ),
            const SizedBox(height: 16),

            // Phone
            const Text(
              'Phone (optional)',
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
            const SizedBox(height: 16),

            // Message
            Row(
              children: [
                const Text(
                  'What do you need?',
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
              maxLines: 4,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText:
                    'e.g., Aaj raat biryani chahiye Gulberg mein...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),

            // Submit
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _loading ? null : _submitRequest,
                child: _loading
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('AI is searching...'),
                        ],
                      )
                    : const Text('Find Home Chefs 🔍'),
              ),
            ),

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
          ],
        ),
      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickChip(String text) {
    return GestureDetector(
      onTap: () {
        // Extract the text between quotes
        final match = RegExp(r'"(.+)"').firstMatch(text);
        if (match != null) {
          _messageController.text = match.group(1) ?? '';
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.primaryOrange.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }
}
