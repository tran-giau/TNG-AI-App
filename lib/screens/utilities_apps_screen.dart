import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';
import '../services/weather_service.dart';
import '../theme/tng_theme.dart';
import '../widgets/liquid_glass.dart';

class UtilitiesAppsScreen extends StatefulWidget {
  final int initialTab;
  const UtilitiesAppsScreen({super.key, this.initialTab = 0});

  @override
  State<UtilitiesAppsScreen> createState() => _UtilitiesAppsScreenState();
}

class _UtilitiesAppsScreenState extends State<UtilitiesAppsScreen> {
  late int tabIndex;

  // Weather state
  WeatherCity selectedCity = WeatherService.cities.first;
  WeatherSnapshot? weather;
  bool loadingWx = true;
  String? wxError;

  // Clock & Stopwatch state
  late Timer _clockTimer;
  DateTime _now = DateTime.now();
  final Stopwatch _sw = Stopwatch();
  Timer? _swTimer;

  // Calendar state
  DateTime _calMonth = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  void initState() {
    super.initState();
    tabIndex = widget.initialTab;
    _loadWeather();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _swTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadWeather() async {
    setState(() {
      loadingWx = true;
      wxError = null;
    });
    try {
      final snap = await WeatherService.fetch(selectedCity);
      if (mounted) setState(() => weather = snap);
    } catch (_) {
      if (mounted) setState(() => wxError = 'Không thể tải dữ liệu thời tiết.');
    } finally {
      if (mounted) setState(() => loadingWx = false);
    }
  }

  void _toggleStopwatch() {
    if (_sw.isRunning) {
      _sw.stop();
      _swTimer?.cancel();
    } else {
      _sw.start();
      _swTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
        if (mounted) setState(() {});
      });
    }
    setState(() {});
  }

  void _resetStopwatch() {
    _sw.stop();
    _sw.reset();
    _swTimer?.cancel();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return Scaffold(
      backgroundColor: p.bgBottom,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.accent),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          const ['Thời tiết', 'Lịch', 'Đồng hồ'][tabIndex],
          style: TextStyle(color: p.textMain, fontWeight: FontWeight.w600),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.2,
            colors: [p.bgTop, p.bgBottom],
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: LiquidGlassBox(
                borderRadius: 16,
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    for (int i = 0; i < 3; i++)
                      Expanded(
                        child: SpringTap(
                          onTap: () => setState(() => tabIndex = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: tabIndex == i ? p.userBubble : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              const ['🌤 Thời tiết', '📅 Lịch', '⏱ Đồng hồ'][i],
                              style: TextStyle(
                                color: tabIndex == i ? p.accent : p.textSub,
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: tabIndex,
                children: [
                  _buildWeatherTab(p),
                  _buildCalendarTab(p),
                  _buildClockTab(p),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherTab(TngPalette p) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final c in WeatherService.cities)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: SpringTap(
                    onTap: () {
                      selectedCity = c;
                      _loadWeather();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selectedCity.name == c.name
                            ? p.userBubble
                            : p.innerCard,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: selectedCity.name == c.name
                              ? p.accent
                              : p.glassBorder,
                        ),
                      ),
                      child: Text(
                        c.name,
                        style: TextStyle(
                          color: selectedCity.name == c.name
                              ? p.accent
                              : p.textMain,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (loadingWx)
          const Padding(
            padding: EdgeInsets.all(48),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (wxError != null || weather == null)
          LiquidGlassBox(
            borderRadius: 24,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(wxError ?? 'Không có dữ liệu',
                    style: TextStyle(color: p.textSub)),
                const SizedBox(height: 12),
                TextButton(onPressed: _loadWeather, child: const Text('Thử lại')),
              ],
            ),
          )
        else ...[
          LiquidGlassBox(
            borderRadius: 28,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(weather!.emoji, style: const TextStyle(fontSize: 56)),
                const SizedBox(height: 6),
                Text(
                  '${weather!.tempC.round()}°',
                  style: TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w300,
                    color: p.textMain,
                  ),
                ),
                Text(
                  '${weather!.city} • ${weather!.conditionText}',
                  style: TextStyle(
                    color: p.textSub,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _wxStat(p, 'Cảm giác', '${weather!.feelsLikeC.round()}°'),
                    _wxStat(p, 'Độ ẩm', '${weather!.humidity}%'),
                    _wxStat(p, 'Gió', '${weather!.windKmh.toStringAsFixed(1)} km/h'),
                  ],
                ),
              ],
            ),
          ),
          if (weather!.hourlyTemps.isNotEmpty) ...[
            const SizedBox(height: 14),
            LiquidGlassBox(
              borderRadius: 22,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dự báo theo giờ',
                    style: TextStyle(
                      color: p.textSub,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (int i = 0; i < weather!.hourlyTemps.length; i++)
                          Container(
                            width: 62,
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: p.innerCard,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              children: [
                                Text(weather!.hourlyLabels[i],
                                    style: TextStyle(
                                        color: p.textSub, fontSize: 12)),
                                const SizedBox(height: 6),
                                Text(
                                  '${weather!.hourlyTemps[i].round()}°',
                                  style: TextStyle(
                                    color: p.textMain,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _wxStat(TngPalette p, String lbl, String val) => Column(
        children: [
          Text(lbl, style: TextStyle(color: p.textSub, fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            val,
            style: TextStyle(
              color: p.textMain,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ],
      );

  Widget _buildCalendarTab(TngPalette p) {
    final firstDay = DateTime(_calMonth.year, _calMonth.month, 1);
    final daysInMonth = DateTime(_calMonth.year, _calMonth.month + 1, 0).day;
    final startOffset = (firstDay.weekday - 1) % 7;
    final today = DateTime.now();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LiquidGlassBox(
          borderRadius: 26,
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.chevron_left_rounded, color: p.textMain),
                    onPressed: () => setState(() => _calMonth =
                        DateTime(_calMonth.year, _calMonth.month - 1)),
                  ),
                  Text(
                    'Tháng ${_calMonth.month} / ${_calMonth.year}',
                    style: TextStyle(
                      color: p.textMain,
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.chevron_right_rounded, color: p.textMain),
                    onPressed: () => setState(() => _calMonth =
                        DateTime(_calMonth.year, _calMonth.month + 1)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final d in ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'])
                    Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: TextStyle(
                            color: p.textSub,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: startOffset + daysInMonth,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemBuilder: (_, idx) {
                  if (idx < startOffset) return const SizedBox.shrink();
                  final day = idx - startOffset + 1;
                  final isToday = today.year == _calMonth.year &&
                      today.month == _calMonth.month &&
                      today.day == day;
                  return Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isToday ? p.accent : Colors.transparent,
                    ),
                    child: Text(
                      '$day',
                      style: TextStyle(
                        color: isToday
                            ? (p.isLight ? Colors.white : Colors.black)
                            : p.textMain,
                        fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildClockTab(TngPalette p) {
    String two(int n) => n.toString().padLeft(2, '0');
    final timeNow = '${two(_now.hour)}:${two(_now.minute)}:${two(_now.second)}';
    final elapsed = _sw.elapsed;
    final swStr =
        '${two(elapsed.inMinutes)}:${two(elapsed.inSeconds % 60)}.${two((elapsed.inMilliseconds % 1000) ~/ 10)}';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LiquidGlassBox(
          borderRadius: 28,
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
          child: Column(
            children: [
              Text('Giờ địa phương (Việt Nam)',
                  style: TextStyle(color: p.textSub, fontSize: 13)),
              const SizedBox(height: 8),
              Text(
                timeNow,
                style: TextStyle(
                  color: p.textMain,
                  fontSize: 48,
                  fontWeight: FontWeight.w300,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LiquidGlassBox(
          borderRadius: 28,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text('Bấm giờ',
                  style: TextStyle(
                      color: p.textSub,
                      fontWeight: FontWeight.w600,
                      fontSize: 14)),
              const SizedBox(height: 12),
              Text(
                swStr,
                style: TextStyle(
                  color: p.accent,
                  fontSize: 44,
                  fontWeight: FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SpringTap(
                      onTap: _resetStopwatch,
                      child: Container(
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: p.innerCard,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: p.glassBorder),
                        ),
                        child: Text('Đặt lại',
                            style: TextStyle(
                                color: p.textMain,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SpringTap(
                      onTap: _toggleStopwatch,
                      child: Container(
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _sw.isRunning
                              ? p.danger.withAlpha(48)
                              : p.userBubble,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                              color: _sw.isRunning ? p.danger : p.accent),
                        ),
                        child: Text(
                          _sw.isRunning ? 'Tạm dừng' : 'Bắt đầu',
                          style: TextStyle(
                            color: _sw.isRunning ? p.danger : p.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
