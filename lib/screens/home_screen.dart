import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/settings_provider.dart';
import '../providers/diet_provider.dart';
import '../widgets/nutrient_bar.dart';
import '../widgets/food_card.dart';
import '../widgets/toast_overlay.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _view = 'today';
  String _selectedDay = _getTodayKey();
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  static String _getTodayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String _formatDate(String dateStr) {
    final d = DateTime.parse(dateStr);
    return DateFormat('EEE, MMM d').format(d);
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleAnalyze() {
    final diet = context.read<DietProvider>();
    final text = _inputController.text;
    if (text.trim().isEmpty) return;
    _inputController.clear();
    FocusScope.of(context).unfocus();
    diet.analyzeFood(text).then((_) {
      if (!mounted) return;
      if (diet.toastMsg != null) {
        ToastOverlay.show(context, diet.toastMsg!, isOk: diet.toastIsOk);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final diet = context.watch<DietProvider>();
    final settings = context.read<SettingsProvider>();
    final todayKey = _getTodayKey();
    final todayEntries = diet.todayEntries;
    final todayTotals = diet.todayTotals;
    final historyDays = diet.historyDays;
    final selEntries = diet.entriesForDay(_selectedDay);
    final selTotals = diet.totalsForDay(_selectedDay);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 80),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(settings),
                const SizedBox(height: 24),
                _buildNavPills(),
                const SizedBox(height: 24),
                if (_view == 'today') ..._buildTodayView(diet, todayKey, todayEntries, todayTotals),
                if (_view == 'history') ..._buildHistoryView(diet, todayKey, historyDays, selEntries, selTotals),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(SettingsProvider settings) {
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, MMM d').format(now);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'CALORY',
                    style: TextStyle(
                      fontFamily: 'Syne',
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      height: 1,
                      color: Colors.white,
                    ),
                  ),
                  TextSpan(
                    text: '.',
                    style: TextStyle(
                      fontFamily: 'Syne',
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFC8FF57),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'AI-powered diet log',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF777777),
                fontFamily: 'DMMono',
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              dateStr,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF888888),
                fontFamily: 'DMMono',
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF181818),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.settings,
                  size: 16,
                  color: Color(0xFF888888),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNavPills() {
    return Row(
      children: [
        _navPill('TODAY', 'today'),
        const SizedBox(width: 8),
        _navPill('HISTORY', 'history'),
      ],
    );
  }

  Widget _navPill(String label, String view) {
    final isActive = _view == view;
    return GestureDetector(
      onTap: () => setState(() => _view = view),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFC8FF57) : const Color(0xFF181818),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'DMMono',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isActive ? const Color(0xFF0A0A0A) : const Color(0xFF888888),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildInputArea(DietProvider diet) {
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          border: Border.all(color: const Color(0xFF222222)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'WHAT DID YOU EAT?',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF777777),
                fontFamily: 'DMMono',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _inputController,
              maxLines: 3,
              minLines: 2,
              style: const TextStyle(
                color: Color(0xFFF0F0F0),
                fontSize: 14,
                height: 1.6,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'e.g. 2 scrambled eggs with toast and butter, a cup of coffee...',
                hintStyle: TextStyle(color: Color(0xFF555555), fontSize: 14),
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
              onSubmitted: (_) => _handleAnalyze(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: ListenableBuilder(
                listenable: _inputController,
                builder: (context, _) {
                  final hasText = _inputController.text.trim().isNotEmpty;
                  return GestureDetector(
                    onTap: diet.loading || !hasText ? null : _handleAnalyze,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: diet.loading
                            ? const Color(0xFF1E1E1E)
                            : hasText
                                ? const Color(0xFFC8FF57)
                                : const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (diet.loading) ...[
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF777777),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Analyzing...',
                              style: TextStyle(
                                color: Color(0xFF777777),
                                fontFamily: 'Syne',
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ] else
                            Text(
                              'Log Food →',
                              style: TextStyle(
                                color: hasText ? const Color(0xFF0A0A0A) : const Color(0xFF777777),
                                fontFamily: 'Syne',
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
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
      const SizedBox(height: 24),
    ];
  }

  List<Widget> _buildTodayView(DietProvider diet, String todayKey, List todayEntries, todayTotals) {
    return [
      ..._buildInputArea(diet),
      if (todayEntries.isNotEmpty) ...[
        _buildTotalsCard('TODAY\'S TOTALS', todayTotals),
        const SizedBox(height: 20),
      ],
      if (todayEntries.isEmpty)
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 60),
            child: Column(
              children: [
                const Text('🍽', style: TextStyle(fontSize: 40)),
                const SizedBox(height: 12),
                const Text(
                  'No food logged today yet.',
                  style: TextStyle(
                    color: Color(0xFF555555),
                    fontFamily: 'DMMono',
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Tell me what you ate above ↑',
                  style: TextStyle(
                    color: Color(0xFF252525),
                    fontFamily: 'DMMono',
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        )
      else ...[
        Text(
          '${todayEntries.length} ITEM${todayEntries.length != 1 ? 'S' : ''} LOGGED',
          style: const TextStyle(
            fontFamily: 'DMMono',
            fontSize: 11,
            color: Color(0xFF888888),
          ),
        ),
        const SizedBox(height: 4),
        ...todayEntries.map((entry) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: FoodCard(
            entry: entry,
            onDelete: () => diet.deleteEntry(todayKey, entry.id),
          ),
        )),
      ],
    ];
  }

  List<Widget> _buildHistoryView(
    DietProvider diet,
    String todayKey,
    List<String> historyDays,
    List selEntries,
    selTotals,
  ) {
    if (historyDays.isEmpty) {
      return [
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 60),
            child: Column(
              children: const [
                Text('📅', style: TextStyle(fontSize: 40)),
                SizedBox(height: 12),
                Text(
                  'No history yet.',
                  style: TextStyle(
                    color: Color(0xFF555555),
                    fontFamily: 'DMMono',
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    return [
      SizedBox(
        height: 72,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: historyDays.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final day = historyDays[index];
            final totals = diet.totalsForDay(day);
            final isToday = day == todayKey;
            final isSel = day == _selectedDay;
            return GestureDetector(
              onTap: () => setState(() => _selectedDay = day),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 90,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSel ? const Color(0xFFC8FF57) : const Color(0xFF111111),
                  border: Border.all(
                    color: isSel ? const Color(0xFFC8FF57) : const Color(0xFF222222),
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isToday ? 'TODAY' : _formatDate(day).toUpperCase(),
                      style: TextStyle(
                        fontSize: 9,
                        color: isSel ? const Color(0xFF0A0A0A) : const Color(0xFF777777),
                        fontFamily: 'DMMono',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${totals.calories.round()}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isSel ? const Color(0xFF0A0A0A) : const Color(0xFFC8FF57),
                      ),
                    ),
                    Text(
                      'kcal',
                      style: TextStyle(
                        fontSize: 9,
                        color: isSel ? const Color(0xFF555555) : const Color(0xFF888888),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 20),
      _buildTotalsCard(
        _selectedDay == todayKey ? 'TODAY' : _formatDate(_selectedDay).toUpperCase(),
        selTotals,
      ),
      const SizedBox(height: 20),
      ...selEntries.map((entry) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: FoodCard(
          entry: entry,
          onDelete: () => diet.deleteEntry(_selectedDay, entry.id),
        ),
      )),
    ];
  }

  Widget _buildTotalsCard(String title, totals) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        border: Border.all(color: const Color(0xFF1E1E1E)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Syne',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '${totals.calories.round()} ',
                      style: const TextStyle(
                        fontFamily: 'DMMono',
                        fontSize: 22,
                        color: Color(0xFFC8FF57),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const TextSpan(
                      text: 'kcal',
                      style: TextStyle(
                        fontFamily: 'DMMono',
                        fontSize: 12,
                        color: Color(0xFF888888),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          NutrientBar(label: 'Protein', value: totals.protein, max: 150, color: const Color(0xFF5EEAD4)),
          NutrientBar(label: 'Carbs', value: totals.carbs, max: 300, color: const Color(0xFFFBBF24)),
          NutrientBar(label: 'Fat', value: totals.fat, max: 80, color: const Color(0xFFF87171)),
          NutrientBar(label: 'Fiber', value: totals.fiber, max: 30, color: const Color(0xFFA78BFA)),
          NutrientBar(label: 'Sugar', value: totals.sugar, max: 50, color: const Color(0xFFFB923C)),
        ],
      ),
    );
  }
}
