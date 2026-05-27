import 'package:flutter_test/flutter_test.dart';
import 'package:pomodoro_app/app.dart';

void main() {
  testWidgets('App renders timer tab', (WidgetTester tester) async {
    await tester.pumpWidget(const FocusTomatoApp());
    expect(find.text('专注'), findsOneWidget);
    expect(find.text('计时'), findsOneWidget);
  });
}
