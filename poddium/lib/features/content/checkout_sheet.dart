import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/models/poddium_content.dart';
import '../../core/services/backend_service.dart';
import '../../core/utils/formatters.dart';

/// Result of the checkout flow.
class CheckoutResult {
  final bool success;
  final String trackLabel;
  const CheckoutResult({required this.success, required this.trackLabel});
}

/// A real order-confirmation step for paid sessions. Calls
/// [BackendService.placeOrder] and returns a [CheckoutResult] so the caller
/// only proceeds to playback once payment is confirmed.
class CheckoutSheet extends StatefulWidget {
  final PoddiumContent content;
  final int trackIndex; // 0 = Normal, 1 = Preorder
  final String trackLabel;

  const CheckoutSheet({
    super.key,
    required this.content,
    required this.trackIndex,
    required this.trackLabel,
  });

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  bool _processing = false;

  double get _amount =>
      widget.trackIndex == 1 ? widget.content.preorderPrice : widget.content.price;

  Future<void> _confirm() async {
    setState(() => _processing = true);

    final ok = await BackendService().placeOrder({
      'content_id': widget.content.id,
      'item_name': widget.content.title,
      'type': widget.trackLabel,
      'amount': _amount,
      'creator': widget.content.creator,
    });

    if (!mounted) return;
    Navigator.pop(context, CheckoutResult(success: ok, trackLabel: widget.trackLabel));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(24, 12, 24, MediaQuery.of(context).padding.bottom + 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'CONFIRM ORDER',
            style: TextStyle(letterSpacing: 2, fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 20),
          _row('Session', widget.content.title),
          const SizedBox(height: 12),
          _row('Creator', widget.content.creator),
          const SizedBox(height: 12),
          _row('Track', widget.trackLabel),
          const Divider(height: 32, color: Colors.white12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
              Text(
                Formatters.price(_amount),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: _processing ? null : _confirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              icon: _processing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(LucideIcons.creditCard, size: 18, color: Colors.white),
              label: Text(
                _processing ? 'PROCESSING...' : 'PAY ${Formatters.price(_amount)}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Secured payment • cancel anytime',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
