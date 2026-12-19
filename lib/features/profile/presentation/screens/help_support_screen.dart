import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_app_bar.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_icon.dart';

/// Help & Support Screen accessible from Profile menu.
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    const faqs = [
      (
        'How do I mark my classroom attendance?',
        'Open Quick Scan from the Home top bar or tap Scan to Attend inside an active class card in your Schedule, then point your camera at the teacher’s dynamic QR code.'
      ),
      (
        'What file types are supported for assignments?',
        'You can upload PDF, Word (.doc, .docx), and Excel (.xls, .xlsx) files directly from your device before the deadline.'
      ),
      (
        'How do AI Learning Gap Insights work?',
        'When a quiz score falls below the expected mastery threshold, Mostawa analyzes missed concepts and builds a tailored study plan.'
      ),
    ];

    return Scaffold(
      appBar: MostawaAppBar(title: context.tr('helpAndSupport')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          MostawaCard(
            gradient: ext.heroCardGradient,
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                MostawaIcon(MostawaIcons.helpCircle,
                    size: 36, color: ext.headingColor),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Need Academic or Technical Help?',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Contact support@mostawa.edu or your school coordinator.',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: ext.bodyColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ...faqs.map(
            (faq) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: MostawaCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      faq.$1,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      faq.$2,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: ext.mutedColor,
                            height: 1.4,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
