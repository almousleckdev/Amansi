import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/providers/network_providers.dart';
import '../../providers/rider_onboarding_provider.dart';
import 'phone_entry_step.dart';

class WaitingApprovalStep extends ConsumerStatefulWidget {
  const WaitingApprovalStep({super.key});

  @override
  ConsumerState<WaitingApprovalStep> createState() => _WaitingApprovalStepState();
}

class _WaitingApprovalStepState extends ConsumerState<WaitingApprovalStep> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: const Duration(milliseconds: 1000),
    vsync: this,
  )..repeat(reverse: true);

  late final Animation<double> _animation = Tween<double>(begin: -10, end: 10).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleLogout() async {
    final confirm = await showAmansiConfirmationDialog(
      context: context,
      title: 'Logout',
      content: 'Are you sure you want to log out?',
      confirmText: 'Logout',
      cancelText: 'Cancel',
      isDestructive: true,
    );
    if (!confirm) return;

    await ref.read(authTokenStoreProvider).clear();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (context) => const PhoneEntryStep()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final rejectionReason = ref.watch(riderOnboardingProvider).rejectionReason;
    final isRejected = rejectionReason != null;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),
              AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _animation.value),
                    child: child,
                  );
                },
                child: Icon(isRejected ? Icons.cancel_outlined : Icons.hourglass_empty, size: 80, color: isRejected ? Colors.red : AmansiColors.primary),
              ),
              const SizedBox(height: 32),
              Text(
                isRejected ? 'Application Rejected' : 'Waiting for Approval',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                isRejected
                    ? 'Your application was not approved for the following reason:\n\n$rejectionReason'
                    : 'Your registration has been submitted and your documents are being reviewed.\n\nYou will be notified when your account is approved. You cannot access delivery operations until approved.',
                style: const TextStyle(color: AmansiColors.textMuted, fontSize: 16, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: AmansiButton(
                  label: 'Logout',
                  secondary: true,
                  onPressed: _handleLogout,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
