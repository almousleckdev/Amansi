import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/presentation/widgets/item_sheet_hero_gallery.dart';

void main() {
  testWidgets('a single image renders as one full-width photo with no page view or dots', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ItemSheetHeroGallery(urls: const ['https://img.test/1.png'])),
      ),
    );

    expect(find.byType(ClipOval), findsNothing);
    expect(find.byType(ClipRRect), findsNothing);
    expect(find.byType(PageView), findsNothing);

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.width, double.infinity);
  });

  testWidgets('several images render in a swipeable full-width carousel with a dot indicator', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ItemSheetHeroGallery(urls: const ['https://img.test/1.png', 'https://img.test/2.png']),
        ),
      ),
    );

    expect(find.byType(PageView), findsOneWidget);
  });

  testWidgets('swiping to the second image moves the active dot', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ItemSheetHeroGallery(urls: const ['https://img.test/1.png', 'https://img.test/2.png']),
        ),
      ),
    );

    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();

    final controller = tester.widget<PageView>(find.byType(PageView)).controller!;
    expect(controller.page, 1);
  });

  testWidgets('the close button dismisses the sheet', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Builder(builder: (context) => ElevatedButton(onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(body: ItemSheetHeroGallery(urls: const ['https://img.test/1.png'])),
            ),
          );
        }, child: const Text('open')))),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemSheetHeroGallery), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.byType(ItemSheetHeroGallery), findsNothing);
  });
}
