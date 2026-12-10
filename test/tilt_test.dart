import 'package:aflah/widgets/tilt.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Matrix4 tiltOf(WidgetTester tester) => tester
      .widget<Transform>(
        find.descendant(
          of: find.byType(TiltCard),
          matching: find.byType(Transform),
        ),
      )
      .transform;

  testWidgets('tilts towards the pointer and settles flat on exit', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Center(child: TiltCard(child: SizedBox(width: 200, height: 300))),
    );
    final box = tester.getRect(find.byType(SizedBox));
    expect(tiltOf(tester).storage[2], 0); // flat: no rotation about Y

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(box.topRight + const Offset(-5, 5));
    await tester.pumpAndSettle();
    // Pointer at the top-right: the card turns about both axes.
    final hovered = tiltOf(tester);
    expect(hovered.storage[2], isNot(0));
    expect(hovered.storage[6], isNot(0));

    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(tiltOf(tester).storage[2], closeTo(0, 1e-9));
    expect(tiltOf(tester).storage[6], closeTo(0, 1e-9));
  });
}
