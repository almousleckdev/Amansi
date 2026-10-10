import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/core/widgets/error_retry_view.dart';
import 'package:user_app/features/home/data/category_dto.dart';
import 'package:user_app/features/explore/presentation/screens/explore_screen.dart';
import 'package:user_app/l10n/generated/app_localizations.dart';

import '../home/support/fakes.dart';

Widget _harness({List<CategoryDto> categories = const [], FakeCategoryRepository? repository}) {
  return ProviderScope(
    overrides: [
      categoryRepositoryProvider.overrideWithValue(
        repository ?? (FakeCategoryRepository()..categories = categories),
      ),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ExploreScreen(),
    ),
  );
}

void main() {
  testWidgets('renders every active cuisine category in a flat grid', (tester) async {
    await tester.pumpWidget(
      _harness(categories: const [
        CategoryDto(id: 'c1', name: 'Desserts'),
        CategoryDto(id: 'c2', name: 'Fast food'),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Desserts'), findsOneWidget);
    expect(find.text('Fast food'), findsOneWidget);
  });

  testWidgets('tapping a category shows the coming-soon message', (tester) async {
    await tester.pumpWidget(_harness(categories: const [CategoryDto(id: 'c1', name: 'Desserts')]));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Desserts'));
    await tester.pump();

    final l10n = AppLocalizations.of(tester.element(find.byType(ExploreScreen)));
    expect(find.text(l10n.categoryComingSoonMessage), findsOneWidget);
  });

  testWidgets('shows an empty state when there are no categories', (tester) async {
    await tester.pumpWidget(_harness(categories: const []));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ExploreScreen)));
    expect(find.text(l10n.allCategoriesEmptyMessage), findsOneWidget);
  });

  testWidgets('shows a retry button when categories fail to load', (tester) async {
    final repository = FakeCategoryRepository()..listError = Exception('boom');
    await tester.pumpWidget(_harness(repository: repository));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorRetryView), findsOneWidget);

    final l10n = AppLocalizations.of(tester.element(find.byType(ExploreScreen)));
    repository.listError = null;
    repository.categories = [const CategoryDto(id: 'c1', name: 'Desserts')];
    await tester.tap(find.text(l10n.tryAgainAction));
    await tester.pumpAndSettle();

    expect(find.text('Desserts'), findsOneWidget);
  });
}
