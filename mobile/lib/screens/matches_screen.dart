import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/chef_card.dart';
import '../widgets/ui_kit.dart';
import '../services/api_service.dart';
import 'booking_status_screen.dart';
import 'agent_logs_screen.dart';

class MatchesScreen extends StatefulWidget {
  final Map<String, dynamic> requestData;

  const MatchesScreen({super.key, required this.requestData});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  final _api = ApiService();
  final Set<String> _selectedChefIds = {};
  bool _sending = false;
  List<dynamic> get _matches => widget.requestData['matches'] ?? [];
  Map<String, dynamic> get _intent => widget.requestData['intent'] ?? {};
  String get _requestId => widget.requestData['request']?['id'] ?? '';

  Future<void> _confirmAndSend() async {
    if (_selectedChefIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one chef'), backgroundColor: AppTheme.roseReject),
      );
      return;
    }
    setState(() => _sending = true);
    try {
      final chefNames = _matches
          .where((m) => _selectedChefIds.contains(m['chef_id']))
          .map((m) => m['chef_name'])
          .join(' aur ');
      await _api.selectChefs(requestId: _requestId, message: '$chefNames ko confirm kardo');
      final bookingResult = await _api.createBookings(
        requestId: _requestId,
        chefIds: _selectedChefIds.toList(),
      );
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookingStatusScreen(
            requestId: _requestId,
            bookingResult: bookingResult,
            requestData: widget.requestData,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.roseReject),
      );
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ThemedAppBar(
              title: 'Top Matches',
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.timeline, color: AppTheme.aiCyan),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AgentLogsScreen(requestId: _requestId)),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(
                            title: 'AI understood your craving',
                            icon: Icons.psychology_alt,
                            accentColor: AppTheme.aiCyan,
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (_intent['meal'] != null) _tag('${_intent['meal']}'),
                              _tag('${_intent['location'] ?? 'Any area'}'),
                              if (_intent['date'] != null) _tag('${_intent['date']} ${_intent['time'] ?? ''}'.trim()),
                              _tag(_intent['request_type'] == 'monthly' ? 'Monthly plan' : 'One-time meal'),
                              if (_intent['monthly_budget'] != null) _tag('Rs. ${_intent['monthly_budget']}'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    child: Row(
                      children: [
                        Text('${_matches.length} chefs ranked', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                        const Spacer(),
                        if (_selectedChefIds.isNotEmpty)
                          Text('${_selectedChefIds.length} selected', style: const TextStyle(color: AppTheme.mango, fontWeight: FontWeight.w700, fontSize: 13)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _matches.isEmpty
                        ? const Center(
                            child: Text('No chefs found — register kitchens first', style: TextStyle(color: AppTheme.textMuted)),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _matches.length,
                            itemBuilder: (context, index) {
                              final match = _matches[index];
                              final chefId = match['chef_id'] as String;
                              return ChefCard(
                                index: index,
                                chefName: match['chef_name'] ?? 'Unknown',
                                mealItem: match['meal_item'],
                                price: match['price'],
                                monthlyPlanPrice: match['monthly_plan_price'],
                                location: match['location'] ?? '',
                                ratingLabel: match['rating_label'] ?? 'New',
                                matchScore: (match['match_score'] ?? 0).toDouble(),
                                matchReason: match['match_reason'] ?? '',
                                deliveryAvailable: match['delivery_available'] ?? true,
                                isSelected: _selectedChefIds.contains(chefId),
                                onTap: () => setState(() {
                                  if (_selectedChefIds.contains(chefId)) {
                                    _selectedChefIds.remove(chefId);
                                  } else {
                                    _selectedChefIds.add(chefId);
                                  }
                                }),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            if (_matches.isNotEmpty)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                decoration: BoxDecoration(
                  color: AppTheme.bgPlum.withValues(alpha: 0.95),
                  border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.06))),
                ),
                child: GradientButton(
                  label: _sending
                      ? 'Dispatching to chefs…'
                      : _selectedChefIds.isEmpty
                          ? 'Select chef(s) to continue'
                          : 'Book ${_selectedChefIds.length} chef(s)',
                  icon: Icons.send_rounded,
                  loading: _sending,
                  onPressed: _sending || _selectedChefIds.isEmpty ? null : _confirmAndSend,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.aiCyan.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.aiCyan.withValues(alpha: 0.25)),
      ),
      child: Text(text, style: const TextStyle(color: AppTheme.aiCyan, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
