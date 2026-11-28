import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthtrack/core/token_storage.dart';
import 'package:healthtrack/main.dart';
import 'package:integration_test/integration_test.dart';

import 'glass_helpers.dart';

/// Đo khung hình khi cuộn Tổng quan có thanh tab Liquid Glass và nút kính (issue #95): số khung hình,
/// build/raster p50, p90, lớn nhất, số khung vượt 16,7 ms và 8,3 ms, và số platform view đang dựng.
/// Cần backend (tạo tài khoản giả lập):
///   cd mobile && flutter test integration_test/glass_scroll_perf_test.dart -d THIET_BI \
///     --dart-define=API_URL=https://api.example.com/api/v1
/// Simulator chỉ chạy debug nên số tuyệt đối chậm hơn máy thật; dùng để so sánh tương đối.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.pumpAndSettle(const Duration(seconds: 5));
  }

  testWidgets('cuộn Tổng quan với thanh tab kính: khung hình và platform view', (
    tester,
  ) async {
    await SecureTokenStorage().clear();
    addTearDown(() => SecureTokenStorage().clear());
    await tester.pumpWidget(
      const ProviderScope(retry: noRetry, child: HealthTrackApp()),
    );
    await settle(tester);
    await tester.tap(
      find.widgetWithText(TextButton, 'Chưa có tài khoản? Đăng ký'),
    );
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'Perf Test');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'perf-${DateTime.now().microsecondsSinceEpoch}@healthtrack.example',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'Test123456!');
    await tapGlass(tester, 'Đăng ký');
    await settle(tester);
    await tester.tap(find.text('Bỏ qua'));
    await settle(tester);
    expect(find.text('Hôm nay'), findsWidgets);

    final platformViews = find.byType(UiKitView).evaluate().length;
    final timings = <FrameTiming>[];
    void onTimings(List<FrameTiming> t) => timings.addAll(t);
    SchedulerBinding.instance.addTimingsCallback(onTimings);
    final list = find.byType(Scrollable).first;
    for (var i = 0; i < 6; i++) {
      await tester.fling(list, const Offset(0, -600), 2000);
      await tester.pumpAndSettle();
      await tester.fling(list, const Offset(0, 600), 2000);
      await tester.pumpAndSettle();
    }
    await tester.pump(const Duration(seconds: 1));
    SchedulerBinding.instance.removeTimingsCallback(onTimings);

    List<double> ms(Duration Function(FrameTiming) f) =>
        timings.map((t) => f(t).inMicroseconds / 1000).toList()..sort();
    double pct(List<double> v, double p) =>
        v.isEmpty ? 0 : v[((v.length - 1) * p).round()];
    final build = ms((t) => t.buildDuration);
    final raster = ms((t) => t.rasterDuration);
    // Mỗi khung phải xong cả build lẫn raster trong ngân sách; totalSpan không dùng vì gồm cả thời gian
    // chờ vsync của bộ test nên cao giả tạo.
    final slow60 = timings.where(
      (t) =>
          t.buildDuration.inMicroseconds > 16700 ||
          t.rasterDuration.inMicroseconds > 16700,
    );
    final slow120 = timings.where(
      (t) =>
          t.buildDuration.inMicroseconds > 8300 ||
          t.rasterDuration.inMicroseconds > 8300,
    );
    String f(double v) => v.toStringAsFixed(2);
    // ignore: avoid_print
    print(
      'GLASSPERF platform_views=$platformViews frames=${timings.length} '
      'build_ms p50=${f(pct(build, .5))} p90=${f(pct(build, .9))} max=${f(pct(build, 1))} | '
      'raster_ms p50=${f(pct(raster, .5))} p90=${f(pct(raster, .9))} max=${f(pct(raster, 1))} | '
      'khung vượt ngân sách: 60Hz=${slow60.length} 120Hz=${slow120.length}',
    );
    expect(timings, isNotEmpty);
    expect(
      platformViews,
      lessThan(8),
      reason: 'Không đặt quá nhiều platform view trên màn hình cuộn.',
    );
  });
}
