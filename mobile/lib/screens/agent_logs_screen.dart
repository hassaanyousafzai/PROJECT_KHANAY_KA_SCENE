import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/api_service.dart';
import '../widgets/agent_log_tile.dart';
import '../widgets/ui_kit.dart';

class AgentLogsScreen extends StatefulWidget {
  final String requestId;

  const AgentLogsScreen({super.key, required this.requestId});

  @override
  State<AgentLogsScreen> createState() => _AgentLogsScreenState();
}

class _AgentLogsScreenState extends State<AgentLogsScreen> {
  final _api = ApiService();
  List<dynamic> _logs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    try {
      final result = await _api.getAgentLogs(widget.requestId);
      setState(() {
        _logs = result['agent_trace'] ?? [];
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ThemedAppBar(
              title: 'Mission Control',
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh, color: AppTheme.aiCyan),
                  onPressed: () {
                    setState(() => _loading = true);
                    _loadLogs();
                  },
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: AppTheme.aiGlowGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.hub, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_logs.length} agent steps executed',
                            style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                          Text(
                            'Request ${widget.requestId.substring(0, 8)}…',
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 11, fontFamily: 'monospace'),
                          ),
                        ],
                      ),
                    ),
                    const StatusPill(label: 'TRACE', color: AppTheme.mintConfirm),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: AppTheme.aiCyan),
                          SizedBox(height: 14),
                          Text('Loading agent timeline…', style: TextStyle(color: AppTheme.textSecondary)),
                        ],
                      ),
                    )
                  : _logs.isEmpty
                      ? const Center(child: Text('No agent logs yet', style: TextStyle(color: AppTheme.textMuted)))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _logs.length,
                          itemBuilder: (context, index) {
                            final log = _logs[index];
                            return AgentLogTile(
                              stepNumber: index + 1,
                              agentName: log['agent'] ?? 'Agent',
                              action: log['action'],
                              input: log['input'] is Map ? Map<String, dynamic>.from(log['input']) : null,
                              output: log['output'] is Map ? Map<String, dynamic>.from(log['output']) : null,
                              timestamp: log['timestamp'],
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
