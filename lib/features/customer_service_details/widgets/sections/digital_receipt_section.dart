import 'package:final_depi/core/theme/app_colors.dart';
import 'package:final_depi/features/jobs/job_model.dart';
import 'package:flutter/material.dart';

import '../common/section_card.dart';
import '../common/section_heading.dart';

class DigitalReceiptSection extends StatelessWidget {
  final JobModel job;

  const DigitalReceiptSection({super.key, required this.job});

  String _formatAmount(double amount) {
    return amount == amount.roundToDouble()
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final partsTotal = job.parts.fold<double>(
      0,
      (total, part) => total + (part.price * part.qty),
    );

    final displayedPartsAmount = job.partsAmount > 0
        ? job.partsAmount
        : partsTotal;

    final totalAmount = job.totalAmount > 0
        ? job.totalAmount
        : job.baseAmount + displayedPartsAmount;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            icon: Icons.receipt_long_outlined,
            title: 'Digital Receipt',
            trailing: Text(
              'EGP (Egyptian Pound)',
              style: TextStyle(fontSize: 9, color: ColorsApp.secondaryText),
            ),
          ),
          const SizedBox(height: 14),

          ReceiptRow(
            label: 'Service Fee',
            value: 'EGP ${_formatAmount(job.baseAmount)}',
          ),

          if (job.parts.isNotEmpty)
            ...job.parts.map(
              (part) => ReceiptRow(
                label: '${part.name} (x${part.qty})',
                value: 'EGP ${_formatAmount(part.price * part.qty)}',
              ),
            )
          else if (displayedPartsAmount > 0)
            ReceiptRow(
              label: 'Parts & Materials',
              value: 'EGP ${_formatAmount(displayedPartsAmount)}',
            ),

          const SizedBox(height: 8),

          _PaymentSummary(totalAmount: 'EGP ${_formatAmount(totalAmount)}'),
        ],
      ),
    );
  }
}

class ReceiptRow extends StatelessWidget {
  const ReceiptRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = ColorsApp.secondaryText,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: ColorsApp.secondaryText,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 10,
              color: valueColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentSummary extends StatelessWidget {
  final String totalAmount;

  const _PaymentSummary({required this.totalAmount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ColorsApp.blueColor,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total Amount',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: ColorsApp.primaryColor,
                  ),
                ),
              ),
              Text(
                totalAmount,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: ColorsApp.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          const Row(
            children: [
              Icon(
                Icons.money_off_csred_outlined,
                size: 13,
                color: ColorsApp.secondaryText,
              ),
              SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Cash Payment',
                  style: TextStyle(fontSize: 9, color: ColorsApp.secondaryText),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
