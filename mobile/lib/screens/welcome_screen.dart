import 'package:flutter/material.dart';
import 'dart:async';
import '../theme.dart';
import '../services/api_service.dart';
import '../widgets/voice_input_button.dart';
import '../widgets/ui_kit.dart';
import 'agent_pipeline_screen.dart';
import 'provider_inbox_screen.dart';
import 'confirmation_screen.dart';

class ActiveOrders {
  static final List<String> requestIds = [];
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _api = ApiService();
  final _nameController = TextEditingController(text: 'Hassaan');
  final _requestController = TextEditingController();

  bool _loading = false;
  String? _error;

  List<Map<String, dynamic>> _activeBookings = [];
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _fetchActiveOrders();
    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (_) => _fetchActiveOrders());
  }

  Future<void> _fetchActiveOrders() async {
    if (ActiveOrders.requestIds.isEmpty) {
      if (_activeBookings.isNotEmpty) setState(() => _activeBookings = []);
      return;
    }
    final fetched = <Map<String, dynamic>>[];
    for (final reqId in ActiveOrders.requestIds) {
      try {
        final result = await _api.getBookingStatus(reqId);
        for (final b in result['bookings'] as List? ?? []) {
          fetched.add(Map<String, dynamic>.from(b));
        }
      } catch (e) {
        debugPrint('Error fetching status for request $reqId: $e');
      }
    }
    if (mounted) setState(() => _activeBookings = fetched);
  }

  @override
  void activate() {
    super.activate();
    // Refresh orders when returning from Provider Inbox / other screens
    _fetchActiveOrders();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _nameController.dispose();
    _requestController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    final name = _nameController.text.trim();
    final message = _requestController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Please enter your name');
      return;
    }
    if (message.isEmpty) {
      setState(() => _error = 'Tell the AI what you are craving');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _api.createCustomerRequest(
        customerName: name,
        customerPhone: '+923331234567',
        message: message,
      );
      if (!mounted) return;
      if (result['status'] == 'success') {
        setState(() => _loading = false);
        final reqId = result['request']?['id'];
        if (reqId != null) {
          ActiveOrders.requestIds.add(reqId);
          _fetchActiveOrders();
        }
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AgentPipelineScreen(requestData: result)),
        );
      } else {
        setState(() {
          _error = result['message'] ?? 'Unable to parse request';
          _loading = false;
        });
      }
    } catch (_) {
      setState(() {
        _error = 'Connection failed. Is backend running?';
        _loading = false;
      });
    }
  }

  void _injectExample(String text) => setState(() => _requestController.text = text);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHero(),
                  const SizedBox(height: 20),
                  if (_activeBookings.isNotEmpty) ...[
                    _buildActiveOrdersSection(),
                    const SizedBox(height: 18),
                  ],
                  const AgentActivityStrip(),
                  const SizedBox(height: 18),
                  _buildAiRequestCard(),
                  const SizedBox(height: 16),
                  _buildSecondaryActions(),
                ],
              ),
            ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: AppTheme.warmGradient,
              ),
              child: const Center(child: Text('🍛', style: TextStyle(fontSize: 28))),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'KHANAY KA SCENE',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.mango,
                      letterSpacing: 0.5,
                      height: 1.1,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Homemade food, sorted.',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'Tell the AI what you are craving, and it will find homemade food around you.',
          style: TextStyle(
            color: AppTheme.textSecondary.withValues(alpha: 0.95),
            fontSize: 14,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _buildAiRequestCard() {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'AI Food Concierge',
            subtitle: 'Voice or text — Roman Urdu works',
            icon: Icons.auto_awesome,
            accentColor: AppTheme.aiCyan,
          ),
          const SizedBox(height: 16),
          const Text(
            'Your name',
            style: TextStyle(
              color: AppTheme.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _nameController,
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
            decoration: const InputDecoration(
              hintText: 'Hassaan',
              prefixIcon: Icon(Icons.person_outline, size: 18, color: AppTheme.textMuted),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'What are you craving?',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              VoiceInputButton(
                size: 40,
                onResult: (t) => _requestController.text = t,
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _requestController,
            maxLines: 3,
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
            decoration: const InputDecoration(
              hintText: 'Aaj raat Gulberg mein biryani chahiye…',
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              QuickChip(
                label: '🍛 Biryani tonight',
                onTap: () => _injectExample('Aaj raat Gulberg mein biryani chahiye.'),
              ),
              QuickChip(
                label: '📅 Monthly dinner',
                onTap: () => _injectExample('Mujhe monthly dinner plan chahiye under 15000.'),
              ),
              QuickChip(
                label: '🥗 Healthy homemade',
                onTap: () => _injectExample('Need healthy homemade daal chawal near F-11 tonight.'),
              ),
              QuickChip(
                label: '💰 Under 15k',
                onTap: () => _injectExample('Monthly tiffin plan chahiye budget 15000 ke andar.'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          GradientButton(
            label: _loading ? 'AI matching chefs…' : 'Ask AI',
            icon: Icons.bolt_rounded,
            loading: _loading,
            onPressed: _submitRequest,
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.roseReject.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.roseReject.withValues(alpha: 0.3)),
              ),
              child: Text(_error!, style: const TextStyle(color: AppTheme.roseReject, fontSize: 12)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSecondaryActions() {
    return Row(
      children: [
        Expanded(child: _compactAction(
          icon: Icons.restaurant_menu,
          title: 'Home Chef',
          subtitle: 'Register kitchen',
          color: AppTheme.mintConfirm,
          onTap: () => Navigator.pushNamed(context, '/chef-registration'),
        )),
        const SizedBox(width: 10),
        Expanded(child: _compactAction(
          icon: Icons.inbox_rounded,
          title: 'Chef Inbox',
          subtitle: 'HAAN / NAHI',
          color: AppTheme.mango,
          badge: true,
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProviderInboxScreen(initialPhone: '+923001234567'),
              ),
            );
            if (mounted) _fetchActiveOrders();
          },
        )),
      ],
    );
  }

  Widget _compactAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    bool badge = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: glassDecoration(glowColor: color),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: color, size: 18),
                  ),
                  if (badge) ...[
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        gradient: AppTheme.warmGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
              Text(subtitle, style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveOrdersSection() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: SectionHeader(
                  title: 'Active Orders',
                  subtitle: 'Live status & delivery timer',
                  icon: Icons.local_shipping_outlined,
                  accentColor: AppTheme.saffron,
                ),
              ),
              StatusPill(label: 'LIVE', color: AppTheme.saffron),
            ],
          ),
          const SizedBox(height: 12),
          ..._activeBookings.map((b) => ActiveOrderCard(
                booking: b,
                onStatusUpdated: _fetchActiveOrders,
              )),
        ],
      ),
    );
  }
}

class ActiveOrderCard extends StatefulWidget {
  final Map<String, dynamic> booking;
  final VoidCallback onStatusUpdated;

  const ActiveOrderCard({super.key, required this.booking, required this.onStatusUpdated});

  @override
  State<ActiveOrderCard> createState() => _ActiveOrderCardState();
}

class _ActiveOrderCardState extends State<ActiveOrderCard> {
  final _api = ApiService();
  Timer? _timer;
  int _secondsRemaining = 300;
  bool _isCompleting = false;
  String _localStatus = '';

  @override
  void initState() {
    super.initState();
    _localStatus = widget.booking['status'] ?? 'pending';
    _initTimer();
  }

  @override
  void didUpdateWidget(covariant ActiveOrderCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newStatus = widget.booking['status'] ?? 'pending';
    final newConfirmedAt = widget.booking['confirmed_at']?.toString();
    final oldConfirmedAt = oldWidget.booking['confirmed_at']?.toString();
    if (newStatus != _localStatus || newConfirmedAt != oldConfirmedAt) {
      setState(() => _localStatus = newStatus);
      _initTimer();
    }
  }

  void _initTimer() {
    _timer?.cancel();
    if (_localStatus != 'confirmed') return;
    _secondsRemaining = computeDeliverySecondsRemaining(
      widget.booking['confirmed_at']?.toString(),
    );
    if (_secondsRemaining > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_secondsRemaining > 1) {
          setState(() => _secondsRemaining--);
        } else {
          _timer?.cancel();
          setState(() => _secondsRemaining = 0);
          _markBookingCompleted();
        }
      });
    } else {
      _markBookingCompleted();
    }
  }

  Future<void> _markBookingCompleted() async {
    if (_isCompleting) return;
    _isCompleting = true;
    try {
      final result = await _api.completeBooking(widget.booking['id']);
      if (result['status'] == 'success' && mounted) {
        setState(() => _localStatus = 'completed');
        widget.onStatusUpdated();
      }
    } catch (e) {
      debugPrint('Error completing booking: $e');
    } finally {
      _isCompleting = false;
    }
  }

  void _fastForwardDemo() {
    if (_localStatus != 'confirmed' || _secondsRemaining <= 5) return;
    setState(() => _secondsRemaining = 5);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsRemaining > 1) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
        setState(() => _secondsRemaining = 0);
        _markBookingCompleted();
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('⚡ Fast-forward to 5s for demo')),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chef = widget.booking['home_chefs'] ?? {};
    final chefName = chef['name'] ?? 'Home Chef';
    final price = widget.booking['price'] ?? 450;

    Color statusColor = AppTheme.amber;
    String statusText = 'Awaiting chef';
    if (_localStatus == 'rejected') {
      statusColor = AppTheme.roseReject;
      statusText = 'Declined — cascading';
    } else if (_localStatus == 'confirmed') {
      statusColor = AppTheme.mintConfirm;
      statusText = 'Preparing order';
    } else if (_localStatus == 'completed') {
      statusColor = AppTheme.mintConfirm;
      statusText = 'Delivered';
    }

    final minutes = (_secondsRemaining / 60).floor().toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');

    return GestureDetector(
      onTap: () {
        if (_localStatus == 'confirmed' || _localStatus == 'completed') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ConfirmationScreen(
                bookingId: widget.booking['id'],
                requestData: widget.booking['customer_requests'] ?? {},
              ),
            ),
          ).then((_) => widget.onStatusUpdated());
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.bgDeep.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: statusColor.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(chefName, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 14)),
                ),
                Text('Rs. $price', style: const TextStyle(color: AppTheme.mango, fontWeight: FontWeight.w800, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 8),
            StatusPill(label: statusText, color: statusColor, pulse: _localStatus == 'pending'),
            if (_localStatus == 'confirmed') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('$minutes:$seconds', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(width: 8),
                  const Text('until delivery', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                  const Spacer(),
                  GestureDetector(
                    onTap: _fastForwardDemo,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.saffron.withValues(alpha: 0.4)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('FAST FWD', style: TextStyle(color: AppTheme.saffron, fontSize: 9, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ],
            if (_localStatus == 'completed')
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('🎉 Order completed', style: TextStyle(color: AppTheme.mintConfirm, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
          ],
        ),
      ),
    );
  }
}
