/// Rating Screen
/// Customer rates home chef after order completion.

import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/api_service.dart';
import '../widgets/ui_kit.dart';

class RatingScreen extends StatefulWidget {
  final String bookingId;
  final String chefName;

  const RatingScreen({
    super.key,
    required this.bookingId,
    required this.chefName,
  });

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  final _api = ApiService();
  final _reviewController = TextEditingController();
  int _selectedRating = 0;
  bool _submitting = false;
  bool _submitted = false;
  Map<String, dynamic>? _result;

  Future<void> _submitRating() async {
    if (_selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a rating'),
          backgroundColor: AppTheme.statusRejected,
        ),
      );
      return;
    }

    setState(() => _submitting = true);

    try {
      final result = await _api.submitRating(
        bookingId: widget.bookingId,
        ratingScore: _selectedRating,
        reviewText: _reviewController.text.trim(),
      );
      setState(() {
        _result = result;
        _submitted = true;
        _submitting = false;
      });
    } catch (e) {
      setState(() => _submitting = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppTheme.statusRejected,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ThemedAppBar(
              title: 'Rate Meal',
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _submitted ? _buildSuccess() : _buildForm(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      children: [
        // Chef name
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: glassDecoration(),
          child: Column(
            children: [
              const Text('🍛', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text(
                widget.chefName,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'How was your meal?',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        // Star rating
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            final starNum = index + 1;
            return GestureDetector(
              onTap: () => setState(() => _selectedRating = starNum),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(8),
                child: Icon(
                  starNum <= _selectedRating
                      ? Icons.star
                      : Icons.star_border,
                  color: starNum <= _selectedRating
                      ? AppTheme.accentYellow
                      : AppTheme.textMuted,
                  size: 48,
                ),
              ),
            );
          }),
        ),
        if (_selectedRating > 0) ...[
          const SizedBox(height: 8),
          Text(
            _getRatingText(),
            style: const TextStyle(
              color: AppTheme.accentYellow,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 32),

        // Review text
        TextField(
          controller: _reviewController,
          maxLines: 4,
          style: const TextStyle(color: AppTheme.textPrimary),
          decoration: const InputDecoration(
            hintText: 'Share your experience (optional)...',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 24),

        // Submit
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _submitting ? null : _submitRating,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentYellow,
              foregroundColor: AppTheme.bgDark,
            ),
            child: _submitting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: AppTheme.bgDark,
                      strokeWidth: 2,
                    ),
                  )
                : const Text('Submit Rating ⭐'),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccess() {
    return Column(
      children: [
        const SizedBox(height: 40),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              const Text('🌟', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 16),
              const Text(
                'Thank You!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Rating: $_selectedRating/5',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 18,
                ),
              ),
              if (_result?['new_average_rating'] != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Chef average: ${_result!['new_average_rating']}/5 (${_result!['total_ratings']} ratings)',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 32),
        TextButton(
          onPressed: () {
            Navigator.popUntil(context, (route) => route.isFirst);
          },
          child: const Text(
            'Back to Home',
            style: TextStyle(
              color: AppTheme.primaryOrange,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  String _getRatingText() {
    switch (_selectedRating) {
      case 1:
        return 'Not Good 😔';
      case 2:
        return 'Could Be Better 😐';
      case 3:
        return 'Good 🙂';
      case 4:
        return 'Very Good 😊';
      case 5:
        return 'Amazing! 🤩';
      default:
        return '';
    }
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }
}
