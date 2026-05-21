import 'dart:async';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/ui_kit.dart';
import 'matches_screen.dart';

class AgentPipelineScreen extends StatefulWidget {
  final Map<String, dynamic> requestData;

  const AgentPipelineScreen({
    super.key,
    required this.requestData,
  });

  @override
  State<AgentPipelineScreen> createState() => _AgentPipelineScreenState();
}

class _AgentPipelineScreenState extends State<AgentPipelineScreen>
    with TickerProviderStateMixin {
  int _currentStep = 0;
  bool _isPipelineComplete = false;
  late List<Map<String, dynamic>> _steps;
  final List<AnimationController> _controllers = [];
  final List<Animation<double>> _fadeAnimations = [];
  final List<Animation<Offset>> _slideAnimations = [];
  Timer? _stepTimer;

  @override
  void initState() {
    super.initState();
    _setupStepsData();
    _setupAnimations();
    _startPipeline();
  }

  void _setupStepsData() {
    final req = widget.requestData['request'] ?? {};
    final intent = widget.requestData['intent'] ?? {};
    final understanding = widget.requestData['understanding'] ?? {};
    final matches = widget.requestData['matches'] as List? ?? [];

    final rawInput = widget.requestData['message']?.toString().trim().isNotEmpty == true
        ? widget.requestData['message'].toString()
        : (req['raw_input']?.toString() ?? understanding['cleaned_text']?.toString() ?? '');
    final language = _formatLanguage(understanding['language']);
    final cleaned = understanding['cleaned_text']?.toString() ?? rawInput;

    final requestType = intent['request_type'] ?? req['request_type'] ?? 'one_day';
    final mealType = _mealLabel(intent, req, requestType);
    final location = intent['location'] ?? req['location'] ?? 'Not specified';
    final date = intent['date'] ?? req['date'] ?? 'today';
    final time = intent['time'] ?? 'dinner';
    final budgetVal = intent['budget'] ?? intent['monthly_budget'] ?? req['budget'];
    final budget = budgetVal != null ? 'Rs. $budgetVal' : 'Flexible';
    final serviceType = requestType == 'monthly' ? 'Monthly plan' : 'One-day meal';

    final totalChefs = widget.requestData['total_chefs_searched'] ?? matches.length;
    final filteredChefs = widget.requestData['filtered_chefs_count'] ?? matches.length;

    _steps = [
      {
        'title': 'Voice/Text Understanding',
        'subtitle': 'Analyzing original customer utterance...',
        'icon': Icons.psychology,
        'details': [
          '🎙️ Raw Input: "$rawInput"',
          '🌐 Detected Language: $language',
          '✨ Cleaned Query: "$cleaned"',
        ],
      },
      {
        'title': 'Customer Intent Extraction',
        'subtitle': 'Structured information parsing...',
        'icon': Icons.analytics,
        'details': [
          '🍲 Meal Type: $mealType',
          '📍 Location Target: $location',
          '📅 Delivery Date: $date ($time)',
          '💵 Budget Limit: $budget',
          '⏳ Service Type: $serviceType',
        ],
      },
      {
        'title': 'Supabase Chef Discovery',
        'subtitle': 'Quering registered home chefs...',
        'icon': Icons.storage,
        'details': [
          '🔍 Area matching: "$location"',
          '🍲 Category filtering: "$mealType"',
          '👨‍🍳 Chefs Searched: $totalChefs',
          '✅ Location & Food Eligible: $filteredChefs chefs',
        ],
      },
      {
        'title': 'Multi-Agent Scoring & Scoring',
        'subtitle': 'Matching suitability and logistics...',
        'icon': Icons.rule,
        'details': [
          '🎯 Evaluating distance, service capacity, and menus',
          '📈 Ranking matches based on customer preferences',
          '💡 Generating tailor-made AI reasons for recommendations',
        ],
      },
      {
        'title': 'Match Orchestration Complete',
        'subtitle': 'Ready for customer onboarding/selection!',
        'icon': Icons.verified_user,
        'details': [
          '🎉 AI orchestrator generated matches successfully!',
          '✨ Custom recommendations synthesized.',
          '🗳️ Choose your favorite home chefs on the next screen.',
        ],
      },
    ];
  }

  String _formatLanguage(dynamic lang) {
    if (lang == null) return 'Unknown';
    switch (lang.toString()) {
      case 'urdu':
        return 'Urdu';
      case 'roman_urdu':
        return 'Roman Urdu';
      case 'english':
        return 'English';
      case 'mixed':
        return 'Mixed (Urdu / English)';
      default:
        return lang.toString();
    }
  }

  String _mealLabel(
    Map<String, dynamic> intent,
    Map<String, dynamic> req,
    String requestType,
  ) {
    final meal = intent['meal'] ?? req['meal'];
    if (meal != null && meal.toString().trim().isNotEmpty) {
      return meal.toString();
    }
    if (requestType == 'monthly') {
      final prefs = intent['preferences'] as List?;
      if (prefs != null && prefs.isNotEmpty) {
        return 'Monthly plan (${prefs.join(', ')})';
      }
      return 'Monthly plan';
    }
    return 'Not specified';
  }

  void _setupAnimations() {
    for (int i = 0; i < _steps.length; i++) {
      final controller = AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this,
      );
      _controllers.add(controller);
      
      _fadeAnimations.add(
        CurvedAnimation(parent: controller, curve: Curves.easeIn),
      );

      _slideAnimations.add(
        Tween<Offset>(
          begin: const Offset(-0.1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOutCubic)),
      );
    }
  }

  void _startPipeline() {
    // Animate the first step
    _controllers[0].forward();
    
    // Timer to trigger subsequent steps
    _stepTimer = Timer.periodic(const Duration(milliseconds: 1400), (timer) {
      if (_currentStep < _steps.length - 1) {
        setState(() {
          _currentStep++;
        });
        _controllers[_currentStep].forward();
      } else {
        _stepTimer?.cancel();
        setState(() {
          _isPipelineComplete = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _stepTimer?.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Glowing Header with status
              _buildHeader(),
              const SizedBox(height: 16),
              
              // Animated Timeline
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: _steps.length,
                  itemBuilder: (context, index) {
                    final isVisited = index <= _currentStep;
                    final isCurrent = index == _currentStep;
                    
                    return SlideTransition(
                      position: _slideAnimations[index],
                      child: FadeTransition(
                        opacity: _fadeAnimations[index],
                        child: _buildTimelineStep(index, isVisited, isCurrent),
                      ),
                    );
                  },
                ),
              ),
              
              // Bottom CTA Action
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: glassDecoration(),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                if (!_isPipelineComplete)
                  const SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(
                      color: AppTheme.aiCyan,
                      strokeWidth: 2,
                    ),
                  ),
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.bgDark,
                  ),
                  child: Icon(
                    _isPipelineComplete ? Icons.offline_bolt : Icons.rocket_launch,
                    color: _isPipelineComplete ? AppTheme.mintConfirm : AppTheme.saffron,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AI ORCHESTRATION PIPELINE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: AppTheme.aiCyan,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _isPipelineComplete
                        ? 'Orchestration Complete!'
                        : 'Orchestrating Request...',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineStep(int index, bool isVisited, bool isCurrent) {
    final step = _steps[index];
    final color = isCurrent
        ? AppTheme.saffron
        : isVisited
            ? AppTheme.mintConfirm
            : AppTheme.textMuted;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Indicator Line and Circle
        Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCurrent ? AppTheme.bgDark : color.withOpacity(0.1),
                border: Border.all(
                  color: color,
                  width: isCurrent ? 2.5 : 1.5,
                ),
                boxShadow: isCurrent
                    ? [
                        BoxShadow(
                          color: AppTheme.saffron.withValues(alpha: 0.4),
                          blurRadius: 10,
                          spreadRadius: 2,
                        )
                      ]
                    : [],
              ),
              child: Icon(
                step['icon'] as IconData,
                size: 14,
                color: color,
              ),
            ),
            if (index < _steps.length - 1)
              Container(
                width: 2,
                height: isCurrent ? 140 : 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isVisited
                        ? [AppTheme.mintConfirm.withValues(alpha: 0.6), AppTheme.mintConfirm.withValues(alpha: 0.05)]
                        : [AppTheme.textMuted.withValues(alpha: 0.15), Colors.transparent],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 16),
        // Content Card
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                step['title'] as String,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isCurrent
                      ? AppTheme.saffron
                      : isVisited
                          ? Colors.white
                          : AppTheme.textMuted,
                ),
              ),
              Text(
                step['subtitle'] as String,
                style: TextStyle(
                  fontSize: 11,
                  color: isCurrent ? AppTheme.textSecondary : AppTheme.textMuted,
                ),
              ),
              if (isCurrent || (isVisited && index < _currentStep)) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: glassDecoration(
                    color: isCurrent ? AppTheme.bgCard : AppTheme.bgDark.withOpacity(0.4),
                    borderRadius: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: (step['details'] as List<String>)
                        .map(
                          (detail) => Padding(
                            padding: const EdgeInsets.only(bottom: 6.0),
                            child: Text(
                              detail,
                              style: TextStyle(
                                fontSize: 12,
                                color: isCurrent ? Colors.white70 : AppTheme.textSecondary,
                                fontFamily: detail.contains('"') ? 'monospace' : null,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: AnimatedOpacity(
        opacity: _isPipelineComplete ? 1.0 : 0.45,
        duration: const Duration(milliseconds: 300),
        child: GradientButton(
          label: _isPipelineComplete ? 'View matched chefs' : 'Analyzing pipeline…',
          icon: Icons.arrow_forward_rounded,
          gradient: _isPipelineComplete ? AppTheme.confirmGradient : AppTheme.warmGradient,
          onPressed: _isPipelineComplete
              ? () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => MatchesScreen(requestData: widget.requestData)),
                  );
                }
              : null,
        ),
      ),
    );
  }
}
