import 'package:flutter_test/flutter_test.dart';
import 'package:healthtrack/widgets/core_widgets.dart';
import 'package:liquid_glass/liquid_glass.dart';

/// Bấm nút kính theo nhãn. Trên iOS 26+ nút là platform view native nên chạm giả lập của Flutter
/// (`tester.tap`) không tới được; gọi thẳng `onPressed` chạy được trên mọi nền tảng.
Future<void> tapGlass(WidgetTester tester, String label) async {
  final finder = find.byWidgetPredicate(
    (w) => w is GlassButton && w.label == label,
  );
  expect(finder, findsOneWidget, reason: 'Không thấy nút kính "$label"');
  final onPressed = tester.widget<GlassButton>(finder).onPressed;
  expect(onPressed, isNotNull, reason: 'Nút "$label" đang bị vô hiệu hóa');
  onPressed!();
}

/// Bấm nút icon tròn (`RoundIconButton`) theo tooltip, vì cùng lý do với [tapGlass].
Future<void> tapRoundIcon(WidgetTester tester, String tooltip) async {
  final finder = find.byWidgetPredicate(
    (w) => w is RoundIconButton && w.tooltip == tooltip,
  );
  expect(finder, findsOneWidget, reason: 'Không thấy nút "$tooltip"');
  final onTap = tester.widget<RoundIconButton>(finder).onTap;
  expect(onTap, isNotNull, reason: 'Nút "$tooltip" đang bị vô hiệu hóa');
  onTap!();
}
