import 'package:flutter/material.dart';
import '../theme.dart';

class AgentLogTile extends StatelessWidget {
  final String agentName;
  final String? action;
  final Map<String, dynamic>? input;
  final Map<String, dynamic>? output;
  final String? timestamp;
  final int stepNumber;

  const AgentLogTile({
    super.key,
    required this.agentName,
    this.action,
    this.input,
    this.output,
    this.timestamp,
    this.stepNumber = 0,
    bool isLast = false,
  });

  IconData _getAgentIcon() {
    final name = agentName.toLowerCase();
    if (name.contains('understanding') || name.contains('voice')) return Icons.hearing;
    if (name.contains('intent') || name.contains('customer')) return Icons.psychology_alt;
    if (name.contains('matching')) return Icons.hub;
    if (name.contains('booking')) return Icons.send_rounded;
    if (name.contains('confirmation')) return Icons.verified_user;
    return Icons.smart_toy_outlined;
  }

  Color _getAgentColor() {
    final name = agentName.toLowerCase();
    if (name.contains('understanding')) return AppTheme.aiViolet;
    if (name.contains('intent')) return AppTheme.saffron;
    if (name.contains('matching')) return AppTheme.mango;
    if (name.contains('booking')) return AppTheme.accentPink;
    if (name.contains('confirmation')) return AppTheme.mintConfirm;
    return AppTheme.aiCyan;
  }

  @override
  Widget build(BuildContext context) {
    final color = _getAgentColor();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: glassDecoration(),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.2),
            child: Icon(_getAgentIcon(), color: color, size: 18),
          ),
          title: Text('Step $stepNumber — $agentName', style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 14)),
          subtitle: action != null ? Text(action!, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis) : null,
          children: [
            if (input != null) _dataBlock('INPUT', _formatJson(input!), AppTheme.textSecondary),
            if (output != null) _dataBlock('OUTPUT', _formatJson(output!), AppTheme.mintConfirm),
          ],
        ),
      ),
    );
  }

  Widget _dataBlock(String label, String data, Color accent) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 9, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.bgDeep.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(data, style: TextStyle(color: accent, fontSize: 11, height: 1.4)),
          ),
        ],
      ),
    );
  }

  String _formatJson(Map<String, dynamic> json) {
    final buffer = StringBuffer();
    json.forEach((key, value) => buffer.writeln('$key: $value'));
    return buffer.toString().trimRight();
  }
}
