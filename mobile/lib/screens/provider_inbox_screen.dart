import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/api_service.dart';
import '../widgets/ui_kit.dart';

class ProviderInboxScreen extends StatefulWidget {
  final String? initialPhone;

  const ProviderInboxScreen({super.key, this.initialPhone});

  @override
  State<ProviderInboxScreen> createState() => _ProviderInboxScreenState();
}

class _ProviderInboxScreenState extends State<ProviderInboxScreen> {
  final _phoneController = TextEditingController();
  final _api = ApiService();
  bool _loading = false;
  String? _error;
  List<dynamic> _pendingBookings = [];
  List<dynamic> _allBookings = [];
  bool _searched = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPhone != null && widget.initialPhone!.isNotEmpty) {
      _phoneController.text = widget.initialPhone!;
      _loadInbox();
    }
  }

  Future<void> _loadInbox() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      setState(() => _error = 'Please enter a chef phone number');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _api.getProviderInbox(phone);
      if (result['status'] == 'success') {
        setState(() {
          _pendingBookings = result['pending_bookings'] ?? [];
          _allBookings = result['all_bookings'] ?? [];
          _loading = false;
          _searched = true;
        });
      } else {
        setState(() {
          _error = result['message'] ?? 'Failed to load inbox';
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

  Future<void> _respondToBooking(String bookingId, String responseText) async {
    setState(() => _loading = true);

    try {
      final result = await _api.providerRespond(
        bookingId: bookingId,
        responseText: responseText,
      );

      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      final status = result['status'];
      final nextChef = result['next_booking']?['chef_name'];

      // Reset loading before navigation so home screen is interactive
      setState(() => _loading = false);

      // Pop back to home (one level if pushed from home, or all the way to first route)
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }

      if (status == 'confirmed') {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Booking accepted! ${result['follow_up']?['reminder'] ?? ''}'),
            backgroundColor: AppTheme.mintConfirm,
            duration: const Duration(seconds: 5),
          ),
        );
      } else if (status == 'rejected') {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              nextChef != null
                  ? 'Declined — cascading to $nextChef'
                  : 'Declined — no more backup chefs',
            ),
            backgroundColor: AppTheme.roseReject,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Error responding: $e';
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
            title: 'Chef Operations',
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 18),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Live operations panel',
                  subtitle: 'Chef phone login',
                  icon: Icons.radar,
                  accentColor: AppTheme.mintConfirm,
                ),
                const SizedBox(height: 12),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(color: AppTheme.textPrimary),
                        decoration: const InputDecoration(
                          hintText: '+923001234567',
                          prefixIcon: Icon(Icons.phone, color: AppTheme.textMuted),
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      height: 48,
                      width: 100,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: AppTheme.confirmGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _loading ? null : _loadInbox,
                            borderRadius: BorderRadius.circular(14),
                            child: const Center(child: Text('Go', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ),

          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.statusRejected.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppTheme.statusRejected),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _error!,
                        style: const TextStyle(color: AppTheme.statusRejected, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Inbox content
          Expanded(
            child: _loading && !_searched
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryOrange))
                : !_searched
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.restaurant_menu, size: 64, color: AppTheme.textMuted),
                            SizedBox(height: 16),
                            Text(
                              'Onboard or Login to a Chef Account',
                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Try entering "+923001234567" or onboard a new chef!',
                              style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                            ),
                          ],
                        ),
                      )
                    : _pendingBookings.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('🎉', style: TextStyle(fontSize: 48)),
                                const SizedBox(height: 16),
                                const Text(
                                  'All caught up!',
                                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'No pending booking requests in your inbox.',
                                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                                ),
                                if (_allBookings.isNotEmpty) ...[
                                  const SizedBox(height: 24),
                                  Text(
                                    'Has ${_allBookings.length} previous bookings in history.',
                                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                  ),
                                ]
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _pendingBookings.length,
                            itemBuilder: (context, index) {
                              final booking = _pendingBookings[index];
                              final req = booking['customer_requests'] ?? {};
                              final customerName = req['customer_name'] ?? 'Customer';
                              final rawMessage = req['raw_input'] ?? '';
                              final location = req['location'] ?? 'Not specified';
                              final aiMsg = booking['ai_message'] ?? 'New order booking request.';
                              final time = booking['created_at'] != null 
                                  ? DateTime.tryParse(booking['created_at'])?.toLocal().toString().substring(11, 16) ?? ''
                                  : '';

                              final meal = req['meal'] ?? 'Meal';
                              final budget = req['budget'];
                              final price = booking['price'];

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: GlassCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Customer Details Header
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            gradient: AppTheme.warmGradient,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Text('NEW REQUEST', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
                                        ),
                                        const Spacer(),
                                        if (time.isNotEmpty) Text(time, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(customerName, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        _infoChip(Icons.restaurant, meal),
                                        _infoChip(Icons.location_on, location),
                                        if (price != null) _infoChip(Icons.payments, 'Rs. $price'),
                                        if (budget != null) _infoChip(Icons.account_balance_wallet, 'Budget Rs. $budget'),
                                      ],
                                    ),
                                    const SizedBox(height: 12),

                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            AppTheme.aiViolet.withValues(alpha: 0.12),
                                            AppTheme.aiCyan.withValues(alpha: 0.06),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: AppTheme.aiCyan.withValues(alpha: 0.2)),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Row(
                                            children: [
                                              Icon(Icons.auto_awesome, color: AppTheme.aiCyan, size: 14),
                                              SizedBox(width: 6),
                                              Text('AI-generated offer', style: TextStyle(color: AppTheme.aiCyan, fontSize: 10, fontWeight: FontWeight.w800)),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(aiMsg, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12, height: 1.45, fontStyle: FontStyle.italic)),
                                          if (rawMessage.isNotEmpty) ...[
                                            const SizedBox(height: 8),
                                            Text('Original: "$rawMessage"', style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                                          ],
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _responseBtn(
                                            label: 'NAHI',
                                            sub: 'Decline',
                                            gradient: AppTheme.rejectGradient,
                                            onTap: _loading ? null : () => _respondToBooking(booking['id'], 'NAHI'),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          flex: 2,
                                          child: _responseBtn(
                                            label: 'HAAN',
                                            sub: 'Accept order',
                                            gradient: AppTheme.confirmGradient,
                                            onTap: _loading ? null : () => _respondToBooking(booking['id'], 'HAAN'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              );
                            },
                            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.bgDeep.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.mango),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _responseBtn({
    required String label,
    required String sub,
    required Gradient gradient,
    required VoidCallback? onTap,
  }) {
    return SizedBox(
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: gradient.colors.first.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                Text(sub, style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 9)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }
}
