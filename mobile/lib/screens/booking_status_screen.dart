import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/api_service.dart';
import '../widgets/ui_kit.dart';
import 'confirmation_screen.dart';
import 'agent_logs_screen.dart';
import 'provider_inbox_screen.dart';

class BookingStatusScreen extends StatefulWidget {
  final String requestId;
  final Map<String, dynamic> bookingResult;
  final Map<String, dynamic> requestData;

  const BookingStatusScreen({
    super.key,
    required this.requestId,
    required this.bookingResult,
    required this.requestData,
  });

  @override
  State<BookingStatusScreen> createState() => _BookingStatusScreenState();
}

class _BookingStatusScreenState extends State<BookingStatusScreen> {
  final _api = ApiService();
  List<dynamic> _bookings = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _api.getBookingStatus(widget.requestId);
      setState(() {
        _bookings = result['bookings'] ?? [];
        _loading = false;
      });
      final confirmed = _bookings.cast<Map?>().firstWhere(
        (b) => b?['status'] == 'confirmed',
        orElse: () => null,
      );
      if (confirmed != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Chef ${confirmed['home_chefs']?['name'] ?? ''} confirmed!'),
            backgroundColor: AppTheme.mintConfirm,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _error = 'Error loading status: $e';
        _loading = false;
      });
    }
  }

  bool get _hasConfirmed => _bookings.any((b) => b['status'] == 'confirmed');

  @override
  Widget build(BuildContext context) {
    final results = widget.bookingResult['results'] ?? [];
    final list = _bookings.isEmpty ? results : _bookings;

    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ThemedAppBar(
              title: 'Booking Live',
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                IconButton(icon: const Icon(Icons.refresh, color: AppTheme.saffron), onPressed: _checkStatus),
                IconButton(
                  icon: const Icon(Icons.timeline, color: AppTheme.aiCyan),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AgentLogsScreen(requestId: widget.requestId)),
                  ),
                ),
              ],
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _checkStatus,
                color: AppTheme.saffron,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLiveHeader(),
                      const SizedBox(height: 16),
                      _buildStateTransition(),
                      const SizedBox(height: 20),
                      if (_error != null) ...[
                        Text(_error!, style: const TextStyle(color: AppTheme.roseReject, fontSize: 12)),
                        const SizedBox(height: 12),
                      ],
                      const SectionHeader(
                        title: 'Chef dispatch queue',
                        subtitle: 'Waiting for HAAN / NAHI in inbox',
                        icon: Icons.hub,
                        accentColor: AppTheme.mango,
                      ),
                      const SizedBox(height: 12),
                      if (_loading && list.isEmpty)
                        const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator(color: AppTheme.aiCyan))),
                      ...List.generate(list.length, (i) {
                        if (_bookings.isEmpty) return _buildStaticResultCard(list[i]);
                        return _buildDynamicBookingCard(list[i]);
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveHeader() {
    return GlassCard(
      child: Row(
        children: [
          const SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(color: AppTheme.saffron, strokeWidth: 2.5),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Agents dispatched offers', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                  _hasConfirmed ? 'Chef confirmed — countdown active' : 'Awaiting chef response in Provider Inbox',
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          StatusPill(label: _hasConfirmed ? 'CONFIRMED' : 'PENDING', color: _hasConfirmed ? AppTheme.mintConfirm : AppTheme.amber),
        ],
      ),
    );
  }

  Widget _buildStateTransition() {
    return Row(
      children: [
        Expanded(child: _stateCard('Pending', 'Offers sent', Icons.hourglass_top, AppTheme.amber, !_hasConfirmed)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(Icons.arrow_forward, color: _hasConfirmed ? AppTheme.mintConfirm : AppTheme.textMuted, size: 18),
        ),
        Expanded(child: _stateCard('Confirmed', 'Chef accepted', Icons.verified, AppTheme.mintConfirm, _hasConfirmed)),
      ],
    );
  }

  Widget _stateCard(String title, String sub, IconData icon, Color color, bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: active
            ? LinearGradient(colors: [color.withValues(alpha: 0.2), AppTheme.bgCard])
            : null,
        color: active ? null : AppTheme.bgDeep.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: active ? color.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.06), width: active ? 1.5 : 1),
        boxShadow: active ? [BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 12)] : null,
      ),
      child: Column(
        children: [
          Icon(icon, color: active ? color : AppTheme.textMuted, size: 22),
          const SizedBox(height: 6),
          Text(title, style: TextStyle(color: active ? color : AppTheme.textMuted, fontWeight: FontWeight.w800, fontSize: 12)),
          Text(sub, textAlign: TextAlign.center, style: TextStyle(color: active ? AppTheme.textSecondary : AppTheme.textMuted, fontSize: 9)),
        ],
      ),
    );
  }

  Widget _buildStaticResultCard(dynamic res) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
      child: Row(
        children: [
          const Icon(Icons.restaurant, color: AppTheme.mango),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(res['chef_name'] ?? 'Chef', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
                Text(res['ai_message'] ?? res['message_preview'] ?? '', style: const TextStyle(color: AppTheme.textMuted, fontSize: 11), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const StatusPill(label: 'PENDING', color: AppTheme.amber, pulse: true),
        ],
      ),
    ),
    );
  }

  Widget _buildDynamicBookingCard(dynamic booking) {
    final status = booking['status'] ?? 'pending';
    final chef = booking['home_chefs'] ?? {};
    final chefName = chef['name'] ?? 'Home Chef';
    final chefPhone = chef['phone'] ?? '';
    final aiMsg = booking['ai_message'] ?? '';
    final req = booking['customer_requests'] ?? {};
    final isConfirmed = status == 'confirmed';
    final isRejected = status == 'rejected';
    final color = isConfirmed ? AppTheme.mintConfirm : isRejected ? AppTheme.roseReject : AppTheme.amber;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(chefName, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w800, fontSize: 15))),
              StatusPill(label: status.toUpperCase(), color: color, pulse: status == 'pending'),
            ],
          ),
          if (req['meal'] != null) ...[
            const SizedBox(height: 6),
            Text('${req['meal']} · ${req['location'] ?? ''}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.aiViolet.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.aiCyan.withValues(alpha: 0.15)),
            ),
            child: Text(aiMsg, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11, height: 1.4, fontStyle: FontStyle.italic)),
          ),
          const SizedBox(height: 12),
          if (isConfirmed)
            GradientButton(
              label: 'View confirmed order',
              icon: Icons.check_circle_outline,
              height: 44,
              gradient: AppTheme.confirmGradient,
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ConfirmationScreen(bookingId: booking['id'], requestData: widget.requestData),
                ),
              ),
            )
          else if (isRejected)
            const Text('Chef declined — AI cascading to backup', style: TextStyle(color: AppTheme.roseReject, fontSize: 11))
          else
            GradientButton(
              label: 'Open chef inbox',
              icon: Icons.inbox,
              height: 44,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProviderInboxScreen(initialPhone: chefPhone)),
              ).then((_) => _checkStatus()),
            ),
        ],
      ),
    ),
    );
  }
}
