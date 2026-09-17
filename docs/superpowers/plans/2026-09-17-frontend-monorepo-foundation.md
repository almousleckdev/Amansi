# Frontend Monorepo Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Establish the complete, working project structure for all four Amansi client
applications — `apps/customer` and `apps/driver` (Flutter + Riverpod), `web/vendor` and
`web/admin` (Next.js + TypeScript) — as one pnpm/Flutter-path-dependency monorepo, with shared
design-system/shimmer-loading packages, a professional environment-configuration strategy, and
verified minimal builds. No business features, no Meituan-derived screens, no mock data.

**Architecture:** One new git repository at `/Users/mac/Desktop/amansi` (separate from
`backend/`, which keeps its own repo and is gitignored here) containing `apps/*` (Flutter),
`web/*` (Next.js), and `packages/*` (shared code, one sub-package per responsibility: Flutter UI,
Flutter config validation, web UI, web config validation). Each app is a thin shell — feature
folders, Riverpod/React wiring, environment loading, and one placeholder screen proving the
shimmer-loading foundation renders — with real business logic explicitly deferred.

**Tech Stack:** Flutter 3.44.8 / Dart 3.12.2, flutter_riverpod, plain path dependencies (no
Melos). Next.js 16.3.5, React 19.2.8, TypeScript (strict), Tailwind CSS v4 (CSS-first config),
zod, pnpm workspaces (pnpm 10.34.3, already in use by the existing Next.js apps). Vitest +
React Testing Library for the TypeScript side's tests (new dev dependency — no test runner
exists in this repo yet). No new Flutter test dependency beyond what `flutter create` already
provides (`flutter_test`, `test`).

**Spec:** This plan's own Goal/Architecture sections above, informed by
`/Users/mac/Desktop/amansi/docs/ARCHITECTURE.md` §7 and §9, and
`/Users/mac/Desktop/amansi/docs/IMPLEMENTATION_BLUEPRINT.md` §9–§10 (repository layout,
platform-adaptive design system, Next.js shared component strategy) — this plan supersedes those
sections' exact folder names (`apps/customer_app` → `apps/customer`, `vendor-panel`/
`admin-panel` → `web/vendor`/`web/admin`) per the Project Owner's explicit instruction; the
underlying architectural intent (adaptive design system, thin app shells, generated-contract
web client deferred until an API exists) is unchanged.

## Global Constraints

- No business features, no screens derived from Meituan/Mobbin research, no mock/static business
  data anywhere in this plan.
- No comments in any source file — Dart, TypeScript, CSS, JSON, YAML alike. Self-explanatory
  naming and structure only.
- No new package is added without a concrete reason tied to a requirement in this plan. In
  particular: no `go_router` yet (no multi-screen navigation exists yet to justify it), no
  Flutter `core`/API-client package yet and no TypeScript `api-client-web` package yet (no
  backend API contract exists yet to bind against — creating either now would be an empty
  abstraction).
- Flutter environment configuration uses `--dart-define-from-file`, never a bundled `.env` asset
  file (bundling `.env` as a Flutter asset ships it inside the compiled binary, a real secret-
  exposure risk this plan avoids on purpose).
- Every environment-configuration mechanism validates required keys at startup and fails fast
  with a clear error naming every missing key — never a silent default, never a partial config
  discovered later as a runtime `null` error.
- Shimmer/skeleton effects respect reduced-motion preferences (`MediaQuery.disableAnimations` in
  Flutter, `prefers-reduced-motion` via Tailwind's `motion-reduce:` variant on the web) and must
  never block on a missing preference — they degrade to a static (non-animated) placeholder.
- Flutter and TypeScript cannot share code with each other — "shared code" means shared within
  each ecosystem (`packages/design_system` + `packages/env_config` for the two Flutter apps;
  `packages/ui-web` + `packages/config` for the two Next.js apps), never across them.
- Flutter/Dart and npm package versions shown in this plan are current as of this plan's writing.
  If a specified version fails to resolve (`flutter pub get` / `pnpm install` errors), resolve to
  the latest available compatible version instead of guessing further — the tests in the same
  task are what prove the resolved version still works, not the version number in this text.
- Do not commit anything beyond what each task's own step explicitly commits. Do not push to any
  remote — none is configured, and none should be added as part of this plan.

---

## Task 1: Monorepo restructuring

**Files:**
- Create: `/Users/mac/Desktop/amansi/.gitignore`
- Create: `/Users/mac/Desktop/amansi/pnpm-workspace.yaml`
- Create: `/Users/mac/Desktop/amansi/package.json`
- Move: `/Users/mac/Desktop/amansi/admin` → `/Users/mac/Desktop/amansi/web/admin`
- Move: `/Users/mac/Desktop/amansi/vendor` → `/Users/mac/Desktop/amansi/web/vendor`
- Remove: `web/admin/.git`, `web/vendor/.git`, `web/admin/node_modules`,
  `web/vendor/node_modules`, `web/admin/pnpm-lock.yaml`, `web/vendor/pnpm-lock.yaml`,
  `web/admin/.next`, `web/vendor/.next`

**Interfaces:**
- Produces: the git repository every later task commits into, and the pnpm workspace every
  later TypeScript task's package depends on via `workspace:*`.

- [ ] **Step 1: Confirm current state before touching anything**

```bash
cd /Users/mac/Desktop/amansi
ls -la
git -C admin log --oneline
git -C vendor log --oneline
```

Expected: `admin` and `vendor` each show exactly one commit ("Initial commit from Create Next
App"), confirming there is no real work in either to lose. If either shows more than one commit
or uncommitted changes (`git -C admin status --porcelain`), stop and report — that means real
work exists that this plan did not anticipate.

- [ ] **Step 2: Move the existing Next.js apps into their new locations**

```bash
cd /Users/mac/Desktop/amansi
mkdir -p web
mv admin web/admin
mv vendor web/vendor
rm -rf web/admin/.git web/vendor/.git
rm -rf web/admin/node_modules web/vendor/node_modules
rm -f web/admin/pnpm-lock.yaml web/vendor/pnpm-lock.yaml
rm -rf web/admin/.next web/vendor/.next
```

- [ ] **Step 3: Write the root `.gitignore`**

Write `/Users/mac/Desktop/amansi/.gitignore`:

```
node_modules/
.next/
.turbo/
.env
.env.local
.env.*.local
!.env.example
**/env/*.json
!**/env/*.example.json
/backend/
/build/
.idea/
.junie/
.DS_Store
*.log
```

(`/backend/` is excluded because it is its own independently-versioned git repository, confirmed
with the Project Owner. `**/env/*.json` / `!**/env/*.example.json` is for the Flutter
`--dart-define-from-file` JSON files introduced in later tasks — the real ones are never
committed, only their `.example.json` counterparts.)

- [ ] **Step 4: Write the root `pnpm-workspace.yaml`**

Write `/Users/mac/Desktop/amansi/pnpm-workspace.yaml`:

```yaml
packages:
  - "web/*"
  - "packages/*"
```

(`packages/*` will also contain the two Flutter packages created in later tasks — pnpm silently
skips any workspace-glob entry with no `package.json`, so this causes no conflict.)

- [ ] **Step 5: Write the root `package.json`**

Write `/Users/mac/Desktop/amansi/package.json`:

```json
{
  "name": "amansi-frontend",
  "version": "0.1.0",
  "private": true,
  "packageManager": "pnpm@10.34.3",
  "scripts": {
    "build": "pnpm -r --filter=./web/** build",
    "lint": "pnpm -r --filter=./web/** lint",
    "test": "pnpm -r --filter=./packages/** test"
  }
}
```

- [ ] **Step 6: Initialize git and make the baseline commit**

```bash
cd /Users/mac/Desktop/amansi
git init
git add .gitignore pnpm-workspace.yaml package.json apps web docs CLAUDE.md .github
git status
```

Expected: `git status` shows the staged files above, and does **not** show `backend/`,
`node_modules/`, `.next/`, `.idea/`, `.junie/`, or `build/` anywhere in the output (staged or
untracked-but-would-be-added) — confirming `.gitignore` is working before the first commit.

```bash
git commit -m "chore: initialize frontend monorepo structure"
```

- [ ] **Step 7: Verify the workspace resolves**

```bash
cd /Users/mac/Desktop/amansi
pnpm install
```

Expected: succeeds, creates a root `node_modules/` and `pnpm-lock.yaml`, and reports two
workspace packages found (`web/admin`, `web/vendor` — `packages/*` is still empty at this point,
that's expected).

- [ ] **Step 8: Commit the lockfile**

```bash
cd /Users/mac/Desktop/amansi
git add pnpm-lock.yaml
git commit -m "chore: add root pnpm lockfile"
```

---

## Task 2: Flutter design system — tokens and platform-adaptive button

**Files:**
- Create: `packages/design_system/pubspec.yaml`
- Create: `packages/design_system/lib/amansi_design_system.dart`
- Create: `packages/design_system/lib/src/tokens/amansi_colors.dart`
- Create: `packages/design_system/lib/src/tokens/amansi_spacing.dart`
- Create: `packages/design_system/lib/src/adaptive/amansi_button.dart`
- Test: `packages/design_system/test/adaptive/amansi_button_test.dart`

**Interfaces:**
- Produces: `AmansiColors`, `AmansiSpacing` (static const value holders), `AmansiButton` widget —
  consumed by `apps/customer` and `apps/driver` starting in Task 5.

- [ ] **Step 1: Create the package**

```bash
cd /Users/mac/Desktop/amansi
mkdir -p packages
flutter create --template=package --org com.amansi --project-name amansi_design_system packages/design_system
```

Delete the generated example test if one was created (`packages/design_system/test/amansi_design_system_test.dart`) — it references generated placeholder code this plan replaces entirely.

- [ ] **Step 2: Write `pubspec.yaml`**

Write `packages/design_system/pubspec.yaml`:

```yaml
name: amansi_design_system
description: Amansi shared Flutter design system — tokens, platform-adaptive primitives, shimmer loading widgets.
publish_to: 'none'
version: 0.1.0

environment:
  sdk: ^3.12.2
  flutter: ">=3.44.0"

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0

flutter:
```

- [ ] **Step 3: Write the failing adaptive button test**

Write `packages/design_system/test/adaptive/amansi_button_test.dart`:

```dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders a CupertinoButton on iOS', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        home: AmansiButton(label: 'Continue', onPressed: () {}),
      ),
    );

    expect(find.byType(CupertinoButton), findsOneWidget);
    expect(find.byType(ElevatedButton), findsNothing);
  });

  testWidgets('renders an ElevatedButton on Android', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: AmansiButton(label: 'Continue', onPressed: () {}),
      ),
    );

    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(find.byType(CupertinoButton), findsNothing);
  });

  testWidgets('renders the given label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: AmansiButton(label: 'Place order', onPressed: () {}),
      ),
    );

    expect(find.text('Place order'), findsOneWidget);
  });
}
```

- [ ] **Step 4: Run the test to verify it fails**

```bash
cd /Users/mac/Desktop/amansi/packages/design_system
flutter pub get
flutter test test/adaptive/amansi_button_test.dart
```

Expected: FAIL — `amansi_design_system` exports nothing yet (compilation error).

- [ ] **Step 5: Implement the tokens**

Write `packages/design_system/lib/src/tokens/amansi_colors.dart`:

```dart
import 'package:flutter/widgets.dart';

class AmansiColors {
  const AmansiColors._();

  static const Color primary = Color(0xFF1A7F5A);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF4F4F5);
  static const Color textPrimary = Color(0xFF18181B);
  static const Color textMuted = Color(0xFF71717A);
  static const Color shimmerBase = Color(0xFFE4E4E7);
  static const Color shimmerHighlight = Color(0xFFF4F4F5);
}
```

Write `packages/design_system/lib/src/tokens/amansi_spacing.dart`:

```dart
class AmansiSpacing {
  const AmansiSpacing._();

  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
}
```

- [ ] **Step 6: Implement `AmansiButton`**

Write `packages/design_system/lib/src/adaptive/amansi_button.dart`:

```dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AmansiButton extends StatelessWidget {
  const AmansiButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
      return CupertinoButton.filled(
        onPressed: onPressed,
        child: Text(label),
      );
    }
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
```

- [ ] **Step 7: Export everything from the package's entry point**

Write `packages/design_system/lib/amansi_design_system.dart`:

```dart
export 'src/tokens/amansi_colors.dart';
export 'src/tokens/amansi_spacing.dart';
export 'src/adaptive/amansi_button.dart';
```

- [ ] **Step 8: Run the test to verify it passes**

```bash
cd /Users/mac/Desktop/amansi/packages/design_system
flutter test test/adaptive/amansi_button_test.dart
```

Expected: PASS — all 3 tests green.

- [ ] **Step 9: Commit**

```bash
cd /Users/mac/Desktop/amansi
git add packages/design_system
git commit -m "feat: add design_system package with tokens and adaptive button"
```

---

## Task 3: Flutter design system — shimmer loading widgets

**Files:**
- Create: `packages/design_system/lib/src/shimmer/shimmer_effect.dart`
- Create: `packages/design_system/lib/src/shimmer/shimmer_box.dart`
- Create: `packages/design_system/lib/src/shimmer/shimmer_circle.dart`
- Create: `packages/design_system/lib/src/shimmer/shimmer_line.dart`
- Create: `packages/design_system/lib/src/shimmer/shimmer_list_tile.dart`
- Create: `packages/design_system/lib/src/shimmer/shimmer_card.dart`
- Create: `packages/design_system/lib/src/shimmer/shimmer_list_view.dart`
- Modify: `packages/design_system/lib/amansi_design_system.dart`
- Test: `packages/design_system/test/shimmer/shimmer_effect_test.dart`
- Test: `packages/design_system/test/shimmer/shimmer_list_view_test.dart`

**Interfaces:**
- Consumes: `AmansiColors` (Task 2).
- Produces: `ShimmerEffect`, `ShimmerBox`, `ShimmerCircle`, `ShimmerLine`, `ShimmerListTile`,
  `ShimmerCard`, `ShimmerListView` — consumed by `apps/customer`/`apps/driver` starting in Task 5.

- [ ] **Step 1: Write the failing tests**

Write `packages/design_system/test/shimmer/shimmer_effect_test.dart`:

```dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('animates with a ShaderMask when animations are enabled', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: false),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: ShimmerEffect(child: SizedBox(width: 100, height: 20)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(ShaderMask), findsOneWidget);
  });

  testWidgets('degrades to a static placeholder when animations are disabled', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: ShimmerEffect(child: SizedBox(width: 100, height: 20)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(ShaderMask), findsNothing);
    expect(find.byType(Opacity), findsOneWidget);
  });
}
```

Write `packages/design_system/test/shimmer/shimmer_list_view_test.dart`:

```dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the requested number of shimmer list tiles', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ShimmerListView(itemCount: 4),
      ),
    );

    expect(find.byType(ShimmerListTile), findsNWidgets(4));
  });
}
```

- [ ] **Step 2: Run the tests to verify they fail**

```bash
cd /Users/mac/Desktop/amansi/packages/design_system
flutter test test/shimmer
```

Expected: FAIL — `ShimmerEffect`, `ShimmerListView`, `ShimmerListTile` don't exist yet.

- [ ] **Step 3: Implement `ShimmerEffect`**

Write `packages/design_system/lib/src/shimmer/shimmer_effect.dart`:

```dart
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';

class ShimmerEffect extends StatefulWidget {
  const ShimmerEffect({super.key, required this.child});

  final Widget child;

  @override
  State<ShimmerEffect> createState() => _ShimmerEffectState();
}

class _ShimmerEffectState extends State<ShimmerEffect> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _startedAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_startedAnimating) {
      _startedAnimating = true;
      if (!MediaQuery.of(context).disableAnimations) {
        _controller.repeat();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return Opacity(opacity: 0.6, child: widget.child);
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final sweep = _controller.value;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: const [
                AmansiColors.shimmerBase,
                AmansiColors.shimmerHighlight,
                AmansiColors.shimmerBase,
              ],
              stops: const [0.35, 0.5, 0.65],
              begin: Alignment(-1 - sweep * 2, 0),
              end: Alignment(1 - sweep * 2, 0),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
```

- [ ] **Step 4: Implement the shimmer primitives**

Write `packages/design_system/lib/src/shimmer/shimmer_box.dart`:

```dart
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'shimmer_effect.dart';

class ShimmerBox extends StatelessWidget {
  const ShimmerBox({super.key, required this.width, required this.height, this.borderRadius = 8});

  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AmansiColors.shimmerBase,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}
```

Write `packages/design_system/lib/src/shimmer/shimmer_circle.dart`:

```dart
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'shimmer_effect.dart';

class ShimmerCircle extends StatelessWidget {
  const ShimmerCircle({super.key, required this.diameter});

  final double diameter;

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: Container(
        width: diameter,
        height: diameter,
        decoration: const BoxDecoration(
          color: AmansiColors.shimmerBase,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
```

Write `packages/design_system/lib/src/shimmer/shimmer_line.dart`:

```dart
import 'shimmer_box.dart';

class ShimmerLine extends ShimmerBox {
  const ShimmerLine({super.key, required double width, double height = 12})
      : super(width: width, height: height, borderRadius: 4);
}
```

- [ ] **Step 5: Implement the composed shimmer widgets**

Write `packages/design_system/lib/src/shimmer/shimmer_list_tile.dart`:

```dart
import 'package:flutter/material.dart';
import '../tokens/amansi_spacing.dart';
import 'shimmer_circle.dart';
import 'shimmer_line.dart';

class ShimmerListTile extends StatelessWidget {
  const ShimmerListTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s, horizontal: AmansiSpacing.m),
      child: Row(
        children: [
          const ShimmerCircle(diameter: 40),
          const SizedBox(width: AmansiSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                ShimmerLine(width: double.infinity),
                SizedBox(height: AmansiSpacing.xs),
                ShimmerLine(width: 120),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

Write `packages/design_system/lib/src/shimmer/shimmer_card.dart`:

```dart
import 'package:flutter/material.dart';
import '../tokens/amansi_spacing.dart';
import 'shimmer_box.dart';
import 'shimmer_line.dart';

class ShimmerCard extends StatelessWidget {
  const ShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AmansiSpacing.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          ShimmerBox(width: double.infinity, height: 120, borderRadius: 12),
          SizedBox(height: AmansiSpacing.s),
          ShimmerLine(width: double.infinity),
          SizedBox(height: AmansiSpacing.xs),
          ShimmerLine(width: 160),
        ],
      ),
    );
  }
}
```

Write `packages/design_system/lib/src/shimmer/shimmer_list_view.dart`:

```dart
import 'package:flutter/material.dart';
import 'shimmer_list_tile.dart';

class ShimmerListView extends StatelessWidget {
  const ShimmerListView({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: itemCount,
      itemBuilder: (context, index) => const ShimmerListTile(),
    );
  }
}
```

- [ ] **Step 6: Export the new widgets**

Modify `packages/design_system/lib/amansi_design_system.dart` to add:

```dart
export 'src/shimmer/shimmer_effect.dart';
export 'src/shimmer/shimmer_box.dart';
export 'src/shimmer/shimmer_circle.dart';
export 'src/shimmer/shimmer_line.dart';
export 'src/shimmer/shimmer_list_tile.dart';
export 'src/shimmer/shimmer_card.dart';
export 'src/shimmer/shimmer_list_view.dart';
```

- [ ] **Step 7: Run the tests to verify they pass**

```bash
cd /Users/mac/Desktop/amansi/packages/design_system
flutter test
```

Expected: PASS — every test in the package green (Task 2's and Task 3's).

- [ ] **Step 8: Commit**

```bash
cd /Users/mac/Desktop/amansi
git add packages/design_system
git commit -m "feat: add shimmer loading widgets to design_system"
```

---

## Task 4: Flutter environment configuration validator

**Files:**
- Create: `packages/env_config/pubspec.yaml`
- Create: `packages/env_config/lib/amansi_env_config.dart`
- Test: `packages/env_config/test/amansi_env_config_test.dart`

**Interfaces:**
- Produces: `EnvValidator` (constructor takes `Map<String, String>`), `EnvValidator.require(String
  key) -> String`, `EnvValidator.requireAll(List<String> keys) -> void`, `EnvValidationException`
  (has `missingKeys`) — consumed by `apps/customer`/`apps/driver` starting in Task 5. This is a
  pure Dart package (no Flutter SDK dependency) since it has no widgets.

- [ ] **Step 1: Create the package**

```bash
cd /Users/mac/Desktop/amansi/packages
dart create -t package env_config
rm -f env_config/lib/env_config_base.dart env_config/test/env_config_test.dart
rmdir env_config/lib/src 2>/dev/null; true
```

- [ ] **Step 2: Write `pubspec.yaml`**

Write `packages/env_config/pubspec.yaml`:

```yaml
name: amansi_env_config
description: Shared fail-fast environment configuration validation for Amansi Flutter apps.
publish_to: 'none'
version: 0.1.0

environment:
  sdk: ^3.12.2

dev_dependencies:
  test: ^1.25.0
  lints: ^5.0.0
```

- [ ] **Step 3: Write the failing test**

Write `packages/env_config/test/amansi_env_config_test.dart`:

```dart
import 'package:amansi_env_config/amansi_env_config.dart';
import 'package:test/test.dart';

void main() {
  group('EnvValidator', () {
    test('require returns the value when present and non-empty', () {
      final validator = EnvValidator({'API_BASE_URL': 'https://api.example.com'});

      expect(validator.require('API_BASE_URL'), 'https://api.example.com');
    });

    test('require throws EnvValidationException when the value is missing', () {
      final validator = EnvValidator({});

      expect(
        () => validator.require('API_BASE_URL'),
        throwsA(isA<EnvValidationException>()),
      );
    });

    test('requireAll throws listing every missing key at once', () {
      final validator = EnvValidator({'API_BASE_URL': 'https://api.example.com'});

      expect(
        () => validator.requireAll(['API_BASE_URL', 'ENVIRONMENT']),
        throwsA(
          isA<EnvValidationException>()
              .having((e) => e.missingKeys, 'missingKeys', ['ENVIRONMENT']),
        ),
      );
    });

    test('requireAll does not throw when every key is present and non-empty', () {
      final validator = EnvValidator({
        'API_BASE_URL': 'https://api.example.com',
        'ENVIRONMENT': 'development',
      });

      expect(() => validator.requireAll(['API_BASE_URL', 'ENVIRONMENT']), returnsNormally);
    });

    test('treats an empty string the same as a missing key', () {
      final validator = EnvValidator({'API_BASE_URL': ''});

      expect(
        () => validator.require('API_BASE_URL'),
        throwsA(isA<EnvValidationException>()),
      );
    });
  });
}
```

- [ ] **Step 4: Run the test to verify it fails**

```bash
cd /Users/mac/Desktop/amansi/packages/env_config
dart pub get
dart test
```

Expected: FAIL — `amansi_env_config` doesn't exist yet.

- [ ] **Step 5: Implement `EnvValidator`**

Write `packages/env_config/lib/amansi_env_config.dart`:

```dart
class EnvValidationException implements Exception {
  EnvValidationException(this.missingKeys);

  final List<String> missingKeys;

  @override
  String toString() =>
      'Missing required environment configuration: ${missingKeys.join(', ')}';
}

class EnvValidator {
  EnvValidator(this.values);

  final Map<String, String> values;

  bool _isMissing(String key) {
    final value = values[key];
    return value == null || value.isEmpty;
  }

  String require(String key) {
    if (_isMissing(key)) {
      throw EnvValidationException([key]);
    }
    return values[key]!;
  }

  void requireAll(List<String> keys) {
    final missing = keys.where(_isMissing).toList();
    if (missing.isNotEmpty) {
      throw EnvValidationException(missing);
    }
  }
}
```

- [ ] **Step 6: Run the test to verify it passes**

```bash
cd /Users/mac/Desktop/amansi/packages/env_config
dart test
```

Expected: PASS — all 5 tests green.

- [ ] **Step 7: Commit**

```bash
cd /Users/mac/Desktop/amansi
git add packages/env_config
git commit -m "feat: add env_config package for fail-fast Flutter environment validation"
```

---

## Task 5: Customer app foundation

**Files:**
- Modify: `apps/customer/pubspec.yaml`
- Create: `apps/customer/env/dev.json.example`
- Create: `apps/customer/env/dev.json`
- Create: `apps/customer/lib/core/config/env_config.dart`
- Create: `apps/customer/lib/core/providers/env_config_provider.dart`
- Create: `apps/customer/lib/app/app.dart`
- Create: `apps/customer/lib/features/README.md`
- Create: `apps/customer/lib/features/home/presentation/screens/home_screen.dart`
- Modify: `apps/customer/lib/main.dart`
- Modify: `apps/customer/.gitignore`
- Test: `apps/customer/test/core/config/env_config_test.dart`
- Test: `apps/customer/test/features/home/home_screen_test.dart`

**Interfaces:**
- Consumes: `amansi_design_system` (Tasks 2–3), `amansi_env_config` (Task 4).
- Produces: `EnvConfig` (public const constructor + `EnvConfig.fromDartDefines()` factory),
  `envConfigProvider` (a Riverpod `Provider<EnvConfig>`) — this is the pattern Task 6 (driver
  app) mirrors exactly, and the pattern every future feature's own providers will sit alongside.

- [ ] **Step 1: Add dependencies**

Modify `apps/customer/pubspec.yaml` — add to the `dependencies:` block (after the existing
`cupertino_icons` line):

```yaml
  flutter_riverpod: ^2.6.1
  amansi_design_system:
    path: ../../packages/design_system
  amansi_env_config:
    path: ../../packages/env_config
```

- [ ] **Step 2: Write the environment file convention**

Write `apps/customer/env/dev.json.example`:

```json
{
  "API_BASE_URL": "http://localhost:8080",
  "ENVIRONMENT": "development"
}
```

Write `apps/customer/env/dev.json` (a real, gitignored copy used for local builds and the build
verification in Step 10):

```json
{
  "API_BASE_URL": "http://localhost:8080",
  "ENVIRONMENT": "development"
}
```

- [ ] **Step 3: Update `.gitignore` for the env convention**

Modify `apps/customer/.gitignore` — append:

```

# Amansi environment configuration
/env/*.json
!/env/*.example.json
```

- [ ] **Step 4: Write the failing `EnvConfig` test**

Write `apps/customer/test/core/config/env_config_test.dart`:

```dart
import 'package:customer_app/core/config/env_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exposes the values it was constructed with', () {
    const config = EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test');

    expect(config.apiBaseUrl, 'http://localhost:8080');
    expect(config.environment, 'test');
  });
}
```

- [ ] **Step 5: Run the test to verify it fails**

```bash
cd /Users/mac/Desktop/amansi/apps/customer
flutter pub get
flutter test test/core/config/env_config_test.dart
```

Expected: FAIL — `EnvConfig` doesn't exist yet.

- [ ] **Step 6: Implement `EnvConfig`**

Write `apps/customer/lib/core/config/env_config.dart`:

```dart
import 'package:amansi_env_config/amansi_env_config.dart';

class EnvConfig {
  const EnvConfig({required this.apiBaseUrl, required this.environment});

  final String apiBaseUrl;
  final String environment;

  factory EnvConfig.fromDartDefines() {
    final validator = EnvValidator(const {
      'API_BASE_URL': String.fromEnvironment('API_BASE_URL'),
      'ENVIRONMENT': String.fromEnvironment('ENVIRONMENT'),
    });
    validator.requireAll(['API_BASE_URL', 'ENVIRONMENT']);
    return EnvConfig(
      apiBaseUrl: validator.require('API_BASE_URL'),
      environment: validator.require('ENVIRONMENT'),
    );
  }
}
```

- [ ] **Step 7: Run the test to verify it passes**

```bash
cd /Users/mac/Desktop/amansi/apps/customer
flutter test test/core/config/env_config_test.dart
```

Expected: PASS.

- [ ] **Step 8: Wire the Riverpod provider, app shell, and home screen**

Write `apps/customer/lib/core/providers/env_config_provider.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/env_config.dart';

final envConfigProvider = Provider<EnvConfig>((ref) {
  return EnvConfig.fromDartDefines();
});
```

Write `apps/customer/lib/features/README.md`:

```markdown
# Features

Every feature lives in its own folder here, layered per Clean Architecture:

- `domain/` — entities and use cases, no Flutter or Riverpod imports.
- `data/` — repository implementations, API/local-storage access.
- `presentation/` — screens, widgets, and the feature's own Riverpod providers.

A feature with no data or domain concerns yet (like `home`, for now) only has a
`presentation/` folder — the other two are added when the feature actually needs them, not
created empty in advance.
```

Write `apps/customer/lib/features/home/presentation/screens/home_screen.dart`:

```dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/env_config_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final env = ref.watch(envConfigProvider);
    return Scaffold(
      appBar: AppBar(title: Text('Amansi (${env.environment})')),
      body: const ShimmerListView(itemCount: 6),
    );
  }
}
```

Write `apps/customer/lib/app/app.dart`:

```dart
import 'package:flutter/material.dart';
import '../features/home/presentation/screens/home_screen.dart';

class CustomerApp extends StatelessWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Amansi Customer',
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
```

Replace the entire contents of `apps/customer/lib/main.dart` with:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';

void main() {
  runApp(const ProviderScope(child: CustomerApp()));
}
```

- [ ] **Step 9: Write and run the home screen widget test**

Write `apps/customer/test/features/home/home_screen_test.dart`:

```dart
import 'package:customer_app/app/app.dart';
import 'package:customer_app/core/providers/env_config_provider.dart';
import 'package:customer_app/core/config/env_config.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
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
```

Run:

```bash
cd /Users/mac/Desktop/amansi/apps/customer
flutter test
```

Expected: PASS — every test in the app green.

- [ ] **Step 10: Verify a real build succeeds**

```bash
cd /Users/mac/Desktop/amansi/apps/customer
flutter analyze
flutter build web --dart-define-from-file=env/dev.json
```

Expected: `flutter analyze` reports no issues; `flutter build web` completes successfully (web
is the build target used for verification here specifically because it needs no Android SDK or
Xcode configuration — if Android/iOS toolchains are available in this environment, additionally
try `flutter build apk --debug --dart-define-from-file=env/dev.json` and report its result too,
but web succeeding is the required minimum for this step to pass).

- [ ] **Step 11: Commit**

```bash
cd /Users/mac/Desktop/amansi
git add apps/customer
git commit -m "feat: establish customer app foundation with Riverpod, env config, and shimmer home screen"
```

---

## Task 6: Driver app foundation

Identical structure and content to Task 5, applied to `apps/driver` instead of `apps/customer`,
with these exact substitutions throughout every file: `customer_app` → `driver_app`,
`CustomerApp` → `DriverApp`, `"Amansi Customer"` → `"Amansi Driver"`, `'Amansi ('` (the AppBar
title string) stays the same pattern — no other content differs. The Riverpod provider name
stays `envConfigProvider`, `EnvConfig`'s shape is identical (same two keys), and the home screen
stays a `ShimmerListView` placeholder exactly as in Task 5.

**Files:**
- Modify: `apps/driver/pubspec.yaml`
- Create: `apps/driver/env/dev.json.example`
- Create: `apps/driver/env/dev.json`
- Create: `apps/driver/lib/core/config/env_config.dart`
- Create: `apps/driver/lib/core/providers/env_config_provider.dart`
- Create: `apps/driver/lib/app/app.dart`
- Create: `apps/driver/lib/features/README.md`
- Create: `apps/driver/lib/features/home/presentation/screens/home_screen.dart`
- Modify: `apps/driver/lib/main.dart`
- Modify: `apps/driver/.gitignore`
- Test: `apps/driver/test/core/config/env_config_test.dart`
- Test: `apps/driver/test/features/home/home_screen_test.dart`

**Interfaces:**
- Consumes: `amansi_design_system` (Tasks 2–3), `amansi_env_config` (Task 4).
- Produces: the same `EnvConfig`/`envConfigProvider` pattern as Task 5, independently, in the
  driver app's own package namespace (`driver_app`).

- [ ] **Step 1: Add dependencies**

Modify `apps/driver/pubspec.yaml` — add to the `dependencies:` block:

```yaml
  flutter_riverpod: ^2.6.1
  amansi_design_system:
    path: ../../packages/design_system
  amansi_env_config:
    path: ../../packages/env_config
```

- [ ] **Step 2: Write the environment file convention**

Write `apps/driver/env/dev.json.example`:

```json
{
  "API_BASE_URL": "http://localhost:8080",
  "ENVIRONMENT": "development"
}
```

Write `apps/driver/env/dev.json`:

```json
{
  "API_BASE_URL": "http://localhost:8080",
  "ENVIRONMENT": "development"
}
```

- [ ] **Step 3: Update `.gitignore`**

Modify `apps/driver/.gitignore` — append:

```

# Amansi environment configuration
/env/*.json
!/env/*.example.json
```

- [ ] **Step 4: Write the failing `EnvConfig` test**

Write `apps/driver/test/core/config/env_config_test.dart`:

```dart
import 'package:driver_app/core/config/env_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exposes the values it was constructed with', () {
    const config = EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test');

    expect(config.apiBaseUrl, 'http://localhost:8080');
    expect(config.environment, 'test');
  });
}
```

- [ ] **Step 5: Run the test to verify it fails**

```bash
cd /Users/mac/Desktop/amansi/apps/driver
flutter pub get
flutter test test/core/config/env_config_test.dart
```

Expected: FAIL.

- [ ] **Step 6: Implement `EnvConfig`**

Write `apps/driver/lib/core/config/env_config.dart`:

```dart
import 'package:amansi_env_config/amansi_env_config.dart';

class EnvConfig {
  const EnvConfig({required this.apiBaseUrl, required this.environment});

  final String apiBaseUrl;
  final String environment;

  factory EnvConfig.fromDartDefines() {
    final validator = EnvValidator(const {
      'API_BASE_URL': String.fromEnvironment('API_BASE_URL'),
      'ENVIRONMENT': String.fromEnvironment('ENVIRONMENT'),
    });
    validator.requireAll(['API_BASE_URL', 'ENVIRONMENT']);
    return EnvConfig(
      apiBaseUrl: validator.require('API_BASE_URL'),
      environment: validator.require('ENVIRONMENT'),
    );
  }
}
```

- [ ] **Step 7: Run the test to verify it passes**

```bash
cd /Users/mac/Desktop/amansi/apps/driver
flutter test test/core/config/env_config_test.dart
```

Expected: PASS.

- [ ] **Step 8: Wire the Riverpod provider, app shell, and home screen**

Write `apps/driver/lib/core/providers/env_config_provider.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/env_config.dart';

final envConfigProvider = Provider<EnvConfig>((ref) {
  return EnvConfig.fromDartDefines();
});
```

Write `apps/driver/lib/features/README.md`:

```markdown
# Features

Every feature lives in its own folder here, layered per Clean Architecture:

- `domain/` — entities and use cases, no Flutter or Riverpod imports.
- `data/` — repository implementations, API/local-storage access.
- `presentation/` — screens, widgets, and the feature's own Riverpod providers.

A feature with no data or domain concerns yet (like `home`, for now) only has a
`presentation/` folder — the other two are added when the feature actually needs them, not
created empty in advance.
```

Write `apps/driver/lib/features/home/presentation/screens/home_screen.dart`:

```dart
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/env_config_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final env = ref.watch(envConfigProvider);
    return Scaffold(
      appBar: AppBar(title: Text('Amansi (${env.environment})')),
      body: const ShimmerListView(itemCount: 6),
    );
  }
}
```

Write `apps/driver/lib/app/app.dart`:

```dart
import 'package:flutter/material.dart';
import '../features/home/presentation/screens/home_screen.dart';

class DriverApp extends StatelessWidget {
  const DriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Amansi Driver',
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
```

Replace the entire contents of `apps/driver/lib/main.dart` with:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';

void main() {
  runApp(const ProviderScope(child: DriverApp()));
}
```

- [ ] **Step 9: Write and run the home screen widget test**

Write `apps/driver/test/features/home/home_screen_test.dart`:

```dart
import 'package:driver_app/app/app.dart';
import 'package:driver_app/core/providers/env_config_provider.dart';
import 'package:driver_app/core/config/env_config.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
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
        child: const DriverApp(),
      ),
    );

    expect(find.byType(ShimmerListView), findsOneWidget);
    expect(find.text('Amansi (test)'), findsOneWidget);
  });
}
```

Run:

```bash
cd /Users/mac/Desktop/amansi/apps/driver
flutter test
```

Expected: PASS.

- [ ] **Step 10: Verify a real build succeeds**

```bash
cd /Users/mac/Desktop/amansi/apps/driver
flutter analyze
flutter build web --dart-define-from-file=env/dev.json
```

Expected: both succeed, same as Task 5 Step 10.

- [ ] **Step 11: Commit**

```bash
cd /Users/mac/Desktop/amansi
git add apps/driver
git commit -m "feat: establish driver app foundation with Riverpod, env config, and shimmer home screen"
```

---

## Task 7: Web design system — Tailwind tokens and Skeleton primitive

**Files:**
- Create: `packages/ui-web/package.json`
- Create: `packages/ui-web/tsconfig.json`
- Create: `packages/ui-web/vitest.config.ts`
- Create: `packages/ui-web/src/styles/tokens.css`
- Create: `packages/ui-web/src/skeleton/Skeleton.tsx`
- Create: `packages/ui-web/src/index.ts`
- Test: `packages/ui-web/src/skeleton/Skeleton.test.tsx`

**Interfaces:**
- Produces: `Skeleton` React component (`SkeletonProps`: `width`, `height`, `radius`, `circle`,
  `className`), the `@amansi/ui-web/styles/tokens.css` stylesheet — consumed by `web/vendor` and
  `web/admin` starting in Task 10.

- [ ] **Step 1: Create the package skeleton**

```bash
cd /Users/mac/Desktop/amansi
mkdir -p packages/ui-web/src/skeleton packages/ui-web/src/styles
```

- [ ] **Step 2: Write `package.json`**

Write `packages/ui-web/package.json`:

```json
{
  "name": "@amansi/ui-web",
  "version": "0.1.0",
  "private": true,
  "type": "module",
  "main": "./src/index.ts",
  "types": "./src/index.ts",
  "exports": {
    ".": "./src/index.ts",
    "./styles/tokens.css": "./src/styles/tokens.css"
  },
  "scripts": {
    "test": "vitest run"
  },
  "peerDependencies": {
    "react": "^19"
  },
  "devDependencies": {
    "@testing-library/jest-dom": "^6.6.3",
    "@testing-library/react": "^16.1.0",
    "@types/react": "^19.0.0",
    "jsdom": "^25.0.1",
    "react": "19.2.8",
    "react-dom": "19.2.8",
    "typescript": "^5.7.2",
    "vitest": "^3.0.0"
  }
}
```

- [ ] **Step 3: Write `tsconfig.json`**

Write `packages/ui-web/tsconfig.json`:

```json
{
  "compilerOptions": {
    "target": "ES2020",
    "lib": ["dom", "esnext"],
    "jsx": "react-jsx",
    "module": "esnext",
    "moduleResolution": "bundler",
    "strict": true,
    "skipLibCheck": true,
    "esModuleInterop": true,
    "resolveJsonModule": true,
    "noEmit": true
  },
  "include": ["src"]
}
```

- [ ] **Step 4: Write `vitest.config.ts`**

Write `packages/ui-web/vitest.config.ts`:

```typescript
import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    environment: "jsdom",
    globals: true,
    setupFiles: [],
  },
});
```

- [ ] **Step 5: Write the failing `Skeleton` test**

Write `packages/ui-web/src/skeleton/Skeleton.test.tsx`:

```tsx
import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { Skeleton } from "./Skeleton";

describe("Skeleton", () => {
  it("renders a presentation element hidden from assistive technology", () => {
    render(<Skeleton />);

    const element = screen.getByRole("presentation", { hidden: true });
    expect(element).toBeInTheDocument();
  });

  it("applies the given width and height as inline styles", () => {
    render(<Skeleton width={200} height={40} />);

    const element = screen.getByRole("presentation", { hidden: true });
    expect(element).toHaveStyle({ width: "200px", height: "40px" });
  });

  it("applies a fully rounded radius when circle is true", () => {
    render(<Skeleton circle />);

    const element = screen.getByRole("presentation", { hidden: true });
    expect(element).toHaveStyle({ borderRadius: "9999px" });
  });

  it("includes the reduced-motion opt-out class", () => {
    render(<Skeleton />);

    const element = screen.getByRole("presentation", { hidden: true });
    expect(element.className).toContain("motion-reduce:animate-none");
  });
});
```

- [ ] **Step 6: Run the test to verify it fails**

```bash
cd /Users/mac/Desktop/amansi
pnpm install
pnpm --filter @amansi/ui-web test
```

Expected: FAIL — `Skeleton` doesn't exist yet.

- [ ] **Step 7: Implement `Skeleton`**

Write `packages/ui-web/src/skeleton/Skeleton.tsx`:

```tsx
import type { CSSProperties } from "react";

export type SkeletonProps = {
  width?: string | number;
  height?: string | number;
  radius?: string | number;
  circle?: boolean;
  className?: string;
};

export function Skeleton({
  width = "100%",
  height = "1rem",
  radius = "0.5rem",
  circle = false,
  className = "",
}: SkeletonProps) {
  const style: CSSProperties = {
    width,
    height,
    borderRadius: circle ? "9999px" : radius,
  };

  return (
    <span
      role="presentation"
      aria-hidden="true"
      style={style}
      className={`inline-block bg-gradient-to-r from-amansi-shimmer-base via-amansi-shimmer-highlight to-amansi-shimmer-base bg-[length:200%_100%] motion-reduce:animate-none animate-amansi-shimmer ${className}`}
    />
  );
}
```

- [ ] **Step 8: Write the shared Tailwind tokens (including the shimmer animation)**

Write `packages/ui-web/src/styles/tokens.css`:

```css
@theme {
  --color-amansi-primary: #1a7f5a;
  --color-amansi-surface: #ffffff;
  --color-amansi-surface-muted: #f4f4f5;
  --color-amansi-text: #18181b;
  --color-amansi-text-muted: #71717a;
  --color-amansi-shimmer-base: #e4e4e7;
  --color-amansi-shimmer-highlight: #f4f4f5;
  --animate-amansi-shimmer: amansi-shimmer 1.6s ease-in-out infinite;
}

@keyframes amansi-shimmer {
  0% {
    background-position: 200% 0;
  }
  100% {
    background-position: -200% 0;
  }
}
```

- [ ] **Step 9: Export from the package entry point**

Write `packages/ui-web/src/index.ts`:

```typescript
export { Skeleton } from "./skeleton/Skeleton";
export type { SkeletonProps } from "./skeleton/Skeleton";
```

- [ ] **Step 10: Run the test to verify it passes**

```bash
cd /Users/mac/Desktop/amansi
pnpm --filter @amansi/ui-web test
```

Expected: PASS — all 4 tests green.

- [ ] **Step 11: Commit**

```bash
cd /Users/mac/Desktop/amansi
git add packages/ui-web pnpm-lock.yaml
git commit -m "feat: add ui-web package with shared tokens and Skeleton primitive"
```

---

## Task 8: Web design system — composed skeleton components

**Files:**
- Create: `packages/ui-web/src/skeleton/SkeletonText.tsx`
- Create: `packages/ui-web/src/skeleton/SkeletonCard.tsx`
- Create: `packages/ui-web/src/skeleton/SkeletonList.tsx`
- Create: `packages/ui-web/src/skeleton/SkeletonTable.tsx`
- Create: `packages/ui-web/src/skeleton/SkeletonForm.tsx`
- Modify: `packages/ui-web/src/index.ts`
- Test: `packages/ui-web/src/skeleton/SkeletonList.test.tsx`
- Test: `packages/ui-web/src/skeleton/SkeletonTable.test.tsx`

**Interfaces:**
- Consumes: `Skeleton` (Task 7).
- Produces: `SkeletonText`, `SkeletonCard`, `SkeletonList`, `SkeletonTable`, `SkeletonForm` —
  consumed by `web/vendor` and `web/admin` starting in Task 10.

- [ ] **Step 1: Write the failing tests**

Write `packages/ui-web/src/skeleton/SkeletonList.test.tsx`:

```tsx
import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { SkeletonList } from "./SkeletonList";

describe("SkeletonList", () => {
  it("renders the requested number of rows", () => {
    render(<SkeletonList items={5} />);

    expect(screen.getAllByTestId("skeleton-list-row")).toHaveLength(5);
  });

  it("defaults to 3 rows when items is not given", () => {
    render(<SkeletonList />);

    expect(screen.getAllByTestId("skeleton-list-row")).toHaveLength(3);
  });
});
```

Write `packages/ui-web/src/skeleton/SkeletonTable.test.tsx`:

```tsx
import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { SkeletonTable } from "./SkeletonTable";

describe("SkeletonTable", () => {
  it("renders the requested number of rows and columns", () => {
    render(<SkeletonTable rows={4} columns={3} />);

    const cells = screen.getAllByTestId("skeleton-table-cell");
    expect(cells).toHaveLength(12);
  });
});
```

- [ ] **Step 2: Run the tests to verify they fail**

```bash
cd /Users/mac/Desktop/amansi
pnpm --filter @amansi/ui-web test
```

Expected: FAIL — `SkeletonList`, `SkeletonTable` don't exist yet.

- [ ] **Step 3: Implement `SkeletonText`**

Write `packages/ui-web/src/skeleton/SkeletonText.tsx`:

```tsx
import { Skeleton } from "./Skeleton";

export type SkeletonTextProps = {
  lines?: number;
  lastLineWidth?: string | number;
};

export function SkeletonText({ lines = 2, lastLineWidth = "60%" }: SkeletonTextProps) {
  return (
    <div className="flex flex-col gap-2">
      {Array.from({ length: lines }).map((_, index) => (
        <Skeleton
          key={index}
          height="0.875rem"
          width={index === lines - 1 ? lastLineWidth : "100%"}
        />
      ))}
    </div>
  );
}
```

- [ ] **Step 4: Implement `SkeletonCard`**

Write `packages/ui-web/src/skeleton/SkeletonCard.tsx`:

```tsx
import { Skeleton } from "./Skeleton";
import { SkeletonText } from "./SkeletonText";

export function SkeletonCard() {
  return (
    <div className="flex flex-col gap-3 rounded-lg border border-amansi-surface-muted p-4">
      <Skeleton height="8rem" radius="0.75rem" />
      <SkeletonText lines={2} lastLineWidth="40%" />
    </div>
  );
}
```

- [ ] **Step 5: Implement `SkeletonList`**

Write `packages/ui-web/src/skeleton/SkeletonList.tsx`:

```tsx
import { Skeleton } from "./Skeleton";

export type SkeletonListProps = {
  items?: number;
};

export function SkeletonList({ items = 3 }: SkeletonListProps) {
  return (
    <div className="flex flex-col gap-4">
      {Array.from({ length: items }).map((_, index) => (
        <div key={index} data-testid="skeleton-list-row" className="flex items-center gap-3">
          <Skeleton circle width="2.5rem" height="2.5rem" />
          <div className="flex flex-1 flex-col gap-2">
            <Skeleton height="0.875rem" width="70%" />
            <Skeleton height="0.75rem" width="40%" />
          </div>
        </div>
      ))}
    </div>
  );
}
```

- [ ] **Step 6: Implement `SkeletonTable`**

Write `packages/ui-web/src/skeleton/SkeletonTable.tsx`:

```tsx
import { Skeleton } from "./Skeleton";

export type SkeletonTableProps = {
  rows?: number;
  columns?: number;
};

export function SkeletonTable({ rows = 4, columns = 4 }: SkeletonTableProps) {
  return (
    <div className="flex flex-col gap-2">
      {Array.from({ length: rows }).map((_, rowIndex) => (
        <div key={rowIndex} className="flex gap-4">
          {Array.from({ length: columns }).map((_, columnIndex) => (
            <div key={columnIndex} data-testid="skeleton-table-cell" className="flex-1">
              <Skeleton height="1rem" />
            </div>
          ))}
        </div>
      ))}
    </div>
  );
}
```

- [ ] **Step 7: Implement `SkeletonForm`**

Write `packages/ui-web/src/skeleton/SkeletonForm.tsx`:

```tsx
import { Skeleton } from "./Skeleton";

export type SkeletonFormProps = {
  fields?: number;
};

export function SkeletonForm({ fields = 3 }: SkeletonFormProps) {
  return (
    <div className="flex flex-col gap-4">
      {Array.from({ length: fields }).map((_, index) => (
        <div key={index} className="flex flex-col gap-2">
          <Skeleton height="0.75rem" width="30%" />
          <Skeleton height="2.5rem" radius="0.5rem" />
        </div>
      ))}
    </div>
  );
}
```

- [ ] **Step 8: Export the new components**

Modify `packages/ui-web/src/index.ts` to add:

```typescript
export { SkeletonText } from "./skeleton/SkeletonText";
export type { SkeletonTextProps } from "./skeleton/SkeletonText";
export { SkeletonCard } from "./skeleton/SkeletonCard";
export { SkeletonList } from "./skeleton/SkeletonList";
export type { SkeletonListProps } from "./skeleton/SkeletonList";
export { SkeletonTable } from "./skeleton/SkeletonTable";
export type { SkeletonTableProps } from "./skeleton/SkeletonTable";
export { SkeletonForm } from "./skeleton/SkeletonForm";
export type { SkeletonFormProps } from "./skeleton/SkeletonForm";
```

- [ ] **Step 9: Run the tests to verify they pass**

```bash
cd /Users/mac/Desktop/amansi
pnpm --filter @amansi/ui-web test
```

Expected: PASS — all tests in the package green (Task 7's and Task 8's).

- [ ] **Step 10: Commit**

```bash
cd /Users/mac/Desktop/amansi
git add packages/ui-web
git commit -m "feat: add composed skeleton components to ui-web"
```

---

## Task 9: Web environment configuration validator

**Files:**
- Create: `packages/config/package.json`
- Create: `packages/config/tsconfig.json`
- Create: `packages/config/vitest.config.ts`
- Create: `packages/config/src/index.ts`
- Test: `packages/config/src/index.test.ts`

**Interfaces:**
- Produces: `loadEnv(schema, source?) -> parsed values`, `EnvValidationError` (has `issues:
  string[]`) — consumed by `web/vendor` and `web/admin` starting in Task 10.

- [ ] **Step 1: Create the package skeleton**

```bash
cd /Users/mac/Desktop/amansi
mkdir -p packages/config/src
```

- [ ] **Step 2: Write `package.json`**

Write `packages/config/package.json`:

```json
{
  "name": "@amansi/config",
  "version": "0.1.0",
  "private": true,
  "type": "module",
  "main": "./src/index.ts",
  "types": "./src/index.ts",
  "scripts": {
    "test": "vitest run"
  },
  "dependencies": {
    "zod": "^3.24.1"
  },
  "devDependencies": {
    "typescript": "^5.7.2",
    "vitest": "^3.0.0"
  }
}
```

- [ ] **Step 3: Write `tsconfig.json`**

Write `packages/config/tsconfig.json`:

```json
{
  "compilerOptions": {
    "target": "ES2020",
    "lib": ["esnext"],
    "module": "esnext",
    "moduleResolution": "bundler",
    "strict": true,
    "skipLibCheck": true,
    "esModuleInterop": true,
    "noEmit": true
  },
  "include": ["src"]
}
```

- [ ] **Step 4: Write `vitest.config.ts`**

Write `packages/config/vitest.config.ts`:

```typescript
import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    environment: "node",
    globals: true,
  },
});
```

- [ ] **Step 5: Write the failing test**

Write `packages/config/src/index.test.ts`:

```typescript
import { describe, expect, it } from "vitest";
import { z } from "zod";
import { EnvValidationError, loadEnv } from "./index";

describe("loadEnv", () => {
  it("returns parsed values when the schema is satisfied", () => {
    const schema = z.object({ API_BASE_URL: z.string().url() });

    const result = loadEnv(schema, { API_BASE_URL: "https://api.example.com" });

    expect(result.API_BASE_URL).toBe("https://api.example.com");
  });

  it("throws EnvValidationError when a required key is missing", () => {
    const schema = z.object({ API_BASE_URL: z.string().url(), NODE_ENV: z.string() });

    expect(() => loadEnv(schema, {})).toThrow(EnvValidationError);
  });

  it("lists every failing key in the thrown error", () => {
    const schema = z.object({ API_BASE_URL: z.string().url(), NODE_ENV: z.string() });

    try {
      loadEnv(schema, {});
      throw new Error("expected loadEnv to throw");
    } catch (error) {
      expect(error).toBeInstanceOf(EnvValidationError);
      const validationError = error as EnvValidationError;
      expect(validationError.issues.length).toBe(2);
    }
  });
});
```

- [ ] **Step 6: Run the test to verify it fails**

```bash
cd /Users/mac/Desktop/amansi
pnpm install
pnpm --filter @amansi/config test
```

Expected: FAIL — `loadEnv` doesn't exist yet.

- [ ] **Step 7: Implement `loadEnv`**

Write `packages/config/src/index.ts`:

```typescript
import { z, type ZodTypeAny } from "zod";

export class EnvValidationError extends Error {
  constructor(public readonly issues: string[]) {
    super(`Missing or invalid environment configuration:\n${issues.join("\n")}`);
    this.name = "EnvValidationError";
  }
}

export function loadEnv<Schema extends ZodTypeAny>(
  schema: Schema,
  source: Record<string, string | undefined> = process.env,
): z.infer<Schema> {
  const result = schema.safeParse(source);
  if (!result.success) {
    const issues = result.error.issues.map((issue) => `${issue.path.join(".")}: ${issue.message}`);
    throw new EnvValidationError(issues);
  }
  return result.data;
}
```

- [ ] **Step 8: Run the test to verify it passes**

```bash
cd /Users/mac/Desktop/amansi
pnpm --filter @amansi/config test
```

Expected: PASS — all 3 tests green.

- [ ] **Step 9: Commit**

```bash
cd /Users/mac/Desktop/amansi
git add packages/config pnpm-lock.yaml
git commit -m "feat: add config package with zod-based environment validation"
```

---

## Task 10: Vendor web app foundation

**Files:**
- Modify: `web/vendor/package.json`
- Create: `web/vendor/.env.example`
- Create: `web/vendor/.env.local`
- Create: `web/vendor/lib/config/env.ts`
- Create: `web/vendor/instrumentation.ts`
- Modify: `web/vendor/app/globals.css`
- Modify: `web/vendor/app/page.tsx`
- Test: `web/vendor/lib/config/env.test.ts`
- Test: `web/vendor/vitest.config.ts` (new file, not a test itself — see Step 6)

**Interfaces:**
- Consumes: `@amansi/ui-web` (Tasks 7–8), `@amansi/config` (Task 9).
- Produces: `env` (the vendor app's validated config object) — this is the pattern Task 11
  (admin app) mirrors exactly with its own schema.

- [ ] **Step 1: Add workspace dependencies and a test runner**

Modify `web/vendor/package.json` — add to `dependencies`:

```json
    "@amansi/config": "workspace:*",
    "@amansi/ui-web": "workspace:*",
    "zod": "^3.24.1"
```

Add to `devDependencies`:

```json
    "@testing-library/jest-dom": "^6.6.3",
    "@testing-library/react": "^16.1.0",
    "jsdom": "^25.0.1",
    "vitest": "^3.0.0"
```

Add to `scripts`:

```json
    "test": "vitest run"
```

- [ ] **Step 2: Write the environment file convention**

Write `web/vendor/.env.example`:

```
NEXT_PUBLIC_API_BASE_URL=http://localhost:8080
NODE_ENV=development
```

Write `web/vendor/.env.local`:

```
NEXT_PUBLIC_API_BASE_URL=http://localhost:8080
```

(`NODE_ENV` is not set here — Next.js sets it automatically per command, `development` for `next
dev`, `production` for a built app; the schema in Step 5 validates whatever value is actually
present rather than requiring this file to set it.)

- [ ] **Step 3: Write `vitest.config.ts`**

Write `web/vendor/vitest.config.ts`:

```typescript
import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    environment: "node",
    globals: true,
  },
});
```

- [ ] **Step 4: Write the failing test**

Write `web/vendor/lib/config/env.test.ts`:

```typescript
import { describe, expect, it, vi } from "vitest";

describe("vendor env", () => {
  it("loads successfully when required variables are present", async () => {
    vi.stubEnv("NEXT_PUBLIC_API_BASE_URL", "http://localhost:8080");
    vi.stubEnv("NODE_ENV", "development");

    const { env } = await import("./env");

    expect(env.NEXT_PUBLIC_API_BASE_URL).toBe("http://localhost:8080");
  });
});
```

- [ ] **Step 5: Run the test to verify it fails**

```bash
cd /Users/mac/Desktop/amansi
pnpm install
pnpm --filter web-vendor test
```

Expected: FAIL — `web/vendor/lib/config/env.ts` doesn't exist yet. (If the package name in
`web/vendor/package.json` is not literally `web-vendor`, use whichever `name` field is actually
there — check it first with `cat web/vendor/package.json` before running this command.)

- [ ] **Step 6: Implement the vendor env schema**

Write `web/vendor/lib/config/env.ts`:

```typescript
import { z } from "zod";
import { loadEnv } from "@amansi/config";

const vendorEnvSchema = z.object({
  NEXT_PUBLIC_API_BASE_URL: z.string().url(),
  NODE_ENV: z.enum(["development", "test", "production"]),
});

export const env = loadEnv(vendorEnvSchema);
```

- [ ] **Step 7: Wire startup validation via Next.js instrumentation**

Write `web/vendor/instrumentation.ts`:

```typescript
export async function register() {
  await import("./lib/config/env");
}
```

- [ ] **Step 8: Run the test to verify it passes**

```bash
cd /Users/mac/Desktop/amansi
pnpm --filter web-vendor test
```

Expected: PASS. (Substitute the actual package name from Step 5 if different.)

- [ ] **Step 9: Wire the shared design tokens and a placeholder page**

Modify `web/vendor/app/globals.css` — change the first line from `@import "tailwindcss";` to:

```css
@import "tailwindcss";
@import "@amansi/ui-web/styles/tokens.css";
```

Replace the entire contents of `web/vendor/app/page.tsx` with:

```tsx
import { SkeletonList } from "@amansi/ui-web";

export default function VendorHomePage() {
  return (
    <main className="min-h-full p-8">
      <h1 className="text-2xl font-semibold text-amansi-text">Amansi Vendor Panel</h1>
      <div className="mt-6 max-w-md">
        <SkeletonList items={5} />
      </div>
    </main>
  );
}
```

- [ ] **Step 10: Verify a real build succeeds**

```bash
cd /Users/mac/Desktop/amansi
pnpm install
pnpm --filter web-vendor build
```

Expected: `next build` completes successfully with no type errors. (If the workspace filter
name from Step 5 differs, use that name here too.)

- [ ] **Step 11: Commit**

```bash
cd /Users/mac/Desktop/amansi
git add web/vendor pnpm-lock.yaml
git commit -m "feat: establish vendor app foundation with env validation and shimmer placeholder page"
```

---

## Task 11: Admin web app foundation

Identical structure and content to Task 10, applied to `web/admin` instead of `web/vendor`, with
these exact substitutions: `vendorEnvSchema` → `adminEnvSchema`, `"Amansi Vendor Panel"` →
`"Amansi Admin Panel"`, and the package filter name used in `pnpm --filter <name>` commands is
whatever `web/admin/package.json`'s own `name` field says (check it first, the same way Task 10
Step 5 checks vendor's).

**Files:**
- Modify: `web/admin/package.json`
- Create: `web/admin/.env.example`
- Create: `web/admin/.env.local`
- Create: `web/admin/lib/config/env.ts`
- Create: `web/admin/instrumentation.ts`
- Modify: `web/admin/app/globals.css`
- Modify: `web/admin/app/page.tsx`
- Test: `web/admin/lib/config/env.test.ts`
- Create: `web/admin/vitest.config.ts`

**Interfaces:**
- Consumes: `@amansi/ui-web` (Tasks 7–8), `@amansi/config` (Task 9).
- Produces: `env` (the admin app's own validated config object), independently of vendor's.

- [ ] **Step 1: Add workspace dependencies and a test runner**

Modify `web/admin/package.json` — add to `dependencies`:

```json
    "@amansi/config": "workspace:*",
    "@amansi/ui-web": "workspace:*",
    "zod": "^3.24.1"
```

Add to `devDependencies`:

```json
    "@testing-library/jest-dom": "^6.6.3",
    "@testing-library/react": "^16.1.0",
    "jsdom": "^25.0.1",
    "vitest": "^3.0.0"
```

Add to `scripts`:

```json
    "test": "vitest run"
```

- [ ] **Step 2: Write the environment file convention**

Write `web/admin/.env.example`:

```
NEXT_PUBLIC_API_BASE_URL=http://localhost:8080
NODE_ENV=development
```

Write `web/admin/.env.local`:

```
NEXT_PUBLIC_API_BASE_URL=http://localhost:8080
```

- [ ] **Step 3: Write `vitest.config.ts`**

Write `web/admin/vitest.config.ts`:

```typescript
import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    environment: "node",
    globals: true,
  },
});
```

- [ ] **Step 4: Write the failing test**

Write `web/admin/lib/config/env.test.ts`:

```typescript
import { describe, expect, it, vi } from "vitest";

describe("admin env", () => {
  it("loads successfully when required variables are present", async () => {
    vi.stubEnv("NEXT_PUBLIC_API_BASE_URL", "http://localhost:8080");
    vi.stubEnv("NODE_ENV", "development");

    const { env } = await import("./env");

    expect(env.NEXT_PUBLIC_API_BASE_URL).toBe("http://localhost:8080");
  });
});
```

- [ ] **Step 5: Run the test to verify it fails**

```bash
cd /Users/mac/Desktop/amansi
cat web/admin/package.json
pnpm install
pnpm --filter <name-from-package-json> test
```

Expected: FAIL — `web/admin/lib/config/env.ts` doesn't exist yet.

- [ ] **Step 6: Implement the admin env schema**

Write `web/admin/lib/config/env.ts`:

```typescript
import { z } from "zod";
import { loadEnv } from "@amansi/config";

const adminEnvSchema = z.object({
  NEXT_PUBLIC_API_BASE_URL: z.string().url(),
  NODE_ENV: z.enum(["development", "test", "production"]),
});

export const env = loadEnv(adminEnvSchema);
```

- [ ] **Step 7: Wire startup validation via Next.js instrumentation**

Write `web/admin/instrumentation.ts`:

```typescript
export async function register() {
  await import("./lib/config/env");
}
```

- [ ] **Step 8: Run the test to verify it passes**

```bash
cd /Users/mac/Desktop/amansi
pnpm --filter <name-from-package-json> test
```

Expected: PASS.

- [ ] **Step 9: Wire the shared design tokens and a placeholder page**

Modify `web/admin/app/globals.css` — change the first line from `@import "tailwindcss";` to:

```css
@import "tailwindcss";
@import "@amansi/ui-web/styles/tokens.css";
```

Replace the entire contents of `web/admin/app/page.tsx` with:

```tsx
import { SkeletonList } from "@amansi/ui-web";

export default function AdminHomePage() {
  return (
    <main className="min-h-full p-8">
      <h1 className="text-2xl font-semibold text-amansi-text">Amansi Admin Panel</h1>
      <div className="mt-6 max-w-md">
        <SkeletonList items={5} />
      </div>
    </main>
  );
}
```

- [ ] **Step 10: Verify a real build succeeds**

```bash
cd /Users/mac/Desktop/amansi
pnpm install
pnpm --filter <name-from-package-json> build
```

Expected: `next build` completes successfully with no type errors.

- [ ] **Step 11: Commit**

```bash
cd /Users/mac/Desktop/amansi
git add web/admin pnpm-lock.yaml
git commit -m "feat: establish admin app foundation with env validation and shimmer placeholder page"
```

---

## Task 12: Final integration verification and documentation

**Files:**
- Create: `/Users/mac/Desktop/amansi/README.md`

**Interfaces:**
- Produces: nothing new for other tasks to consume — this is the final verification pass and
  root-level documentation for the whole monorepo.

- [ ] **Step 1: Write the root README**

Write `/Users/mac/Desktop/amansi/README.md`:

```markdown
# Amansi Frontend Monorepo

Four client applications and their shared packages, for a Mali-first multi-tenant food
marketplace. See `docs/` (outside this repository, in the sibling project workspace) for the
full domain and architecture documentation.

## Applications

- `apps/customer` — Flutter + Riverpod, the customer-facing mobile app.
- `apps/driver` — Flutter + Riverpod, the delivery driver mobile app.
- `web/vendor` — Next.js + TypeScript, the vendor operations panel.
- `web/admin` — Next.js + TypeScript, the platform admin panel.

## Shared packages

- `packages/design_system` — Flutter tokens, platform-adaptive primitives (Cupertino on iOS,
  Material on Android), and shimmer/skeleton loading widgets. Used by both Flutter apps.
- `packages/env_config` — pure Dart, fail-fast environment variable validation. Used by both
  Flutter apps.
- `packages/ui-web` — Tailwind design tokens and shimmer/skeleton components for the web. Used
  by both Next.js apps.
- `packages/config` — zod-based fail-fast environment variable validation for the web. Used by
  both Next.js apps.

Flutter and TypeScript code is never shared across the two ecosystems — only within each.

## Running the apps

Flutter apps (from the app's own directory, e.g. `apps/customer`):

    flutter pub get
    flutter run --dart-define-from-file=env/dev.json

Copy `env/dev.json.example` to `env/dev.json` first if it doesn't exist yet — it is gitignored
and never committed.

Next.js apps (from the repository root):

    pnpm install
    pnpm --filter web-vendor dev
    pnpm --filter web-admin dev

Copy `.env.example` to `.env.local` in each app's own directory first if it doesn't exist yet.

## Environment configuration

Every app validates its required environment variables at startup and fails immediately with a
clear list of what's missing — there is no silent default and no partial startup. Flutter apps
read `--dart-define-from-file` JSON files (never a bundled `.env` asset, which would ship
secrets inside the compiled binary); Next.js apps read `.env.local` and validate it via
`instrumentation.ts`, which Next.js runs once when the server starts.

## Loading states

Every app has shimmer/skeleton loading primitives available from day one
(`packages/design_system` for Flutter, `packages/ui-web` for the web) — list, card, table, and
form skeletons that mirror the shape of the real content they stand in for, and respect
reduced-motion preferences. New screens should reach for these instead of a full-screen spinner.
```

- [ ] **Step 2: Run every test in the monorepo**

```bash
cd /Users/mac/Desktop/amansi
pnpm --filter @amansi/ui-web test
pnpm --filter @amansi/config test
(cd apps/customer && flutter test)
(cd apps/driver && flutter test)
(cd packages/design_system && flutter test)
(cd packages/env_config && dart test)
```

Expected: every command passes, zero failures anywhere.

- [ ] **Step 3: Run every build in the monorepo**

```bash
cd /Users/mac/Desktop/amansi
pnpm --filter web-vendor build
pnpm --filter web-admin build
(cd apps/customer && flutter build web --dart-define-from-file=env/dev.json)
(cd apps/driver && flutter build web --dart-define-from-file=env/dev.json)
```

(Use the actual package `name` fields from `web/vendor/package.json` / `web/admin/package.json`
if they differ from `web-vendor`/`web-admin`.)

Expected: every build succeeds.

- [ ] **Step 4: Confirm no secrets or generated artifacts are tracked**

```bash
cd /Users/mac/Desktop/amansi
git status --porcelain
git ls-files | grep -E '\.env$|\.env\.local$|/env/dev\.json$|node_modules|\.next/'
```

Expected: the second command prints nothing — no real env files, no `node_modules`, no `.next`
build output is tracked by git.

- [ ] **Step 5: Commit**

```bash
cd /Users/mac/Desktop/amansi
git add README.md
git commit -m "docs: add root README for the frontend monorepo"
```

---

## Self-Review Notes

- **Spec coverage:** monorepo structure (Task 1), Flutter feature-based/Clean Architecture
  foundation and Riverpod location (Tasks 5–6), platform-adaptive UI foundation (Task 2), shared
  Flutter widgets organized by responsibility — `tokens/`, `adaptive/`, `shimmer/` subfolders,
  never one flat `widgets/` folder (Tasks 2–3) — web shared component strategy without coupling
  vendor/admin business logic (Tasks 7–8, 10–11: `ui-web` contains zero vendor- or admin-specific
  code), environment configuration strategy with startup validation for both ecosystems (Tasks
  4, 9, and each app's own schema in Tasks 5, 6, 10, 11), `.env.example` files and secrets never
  committed (every task that adds a real env file also adds/uses a `.gitignore` rule and an
  `.example` counterpart), shimmer/skeleton foundation for lists/cards/tables/forms with
  reduced-motion support (Tasks 3, 7, 8), minimal build/run verification for all four apps (Task
  5 Step 10, Task 6 Step 10, Task 10 Step 10, Task 11 Step 10, and the consolidated pass in Task
  12). No business features, no Meituan-derived screens, no mock business data anywhere in this
  plan — every placeholder screen renders only a generic shimmer list, never named/fake business
  content.
- **Explicitly deferred, not a gap:** CI/CD pipeline wiring (no CI tool config exists yet for
  this new repo — this plan produces the app structure the future pipeline will build and test,
  per Global Constraints' "keep the structure compatible with our future CI/CD strategy," not the
  pipeline itself), `go_router` and any Flutter `core`/API-client package, any TypeScript
  `api-client-web` package (all three need either multi-screen navigation or a real API contract
  that doesn't exist yet — adding them now would be exactly the unnecessary-package/unnecessary-
  abstraction risk the Project Owner called out).
- **Architectural decisions still open, to surface at the end of this plan's execution:** the
  exact design tokens (colors, spacing scale) in both `design_system` and `ui-web` are
  placeholder/neutral values, not a real brand palette — that depends on the Meituan/Mobbin
  research the Project Owner has explicitly deferred; the Flutter side has no shared HTTP client
  or routing package yet, by design, until a real API contract and multi-screen flow exist to
  justify them; CI/CD pipeline configuration itself is not part of this plan.
