import 'package:customer_app/app/app.dart';
import 'package:customer_app/core/providers/env_config_provider.dart';
import 'package:customer_app/core/config/env_config.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders a shimmer list while there is no real content yet', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          envConfigProvider.overrideWithValue(
            const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test'),
          ),
        ],
        child: const CustomerApp(),
      ),
    );

    expect(find.byType(ShimmerListView), findsOneWidget);
    expect(find.text('Amansi (test)'), findsOneWidget);
  });
}
