import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/mostawa_theme_extension.dart';
import '../../../../core/widgets/mostawa_app_bar.dart';
import '../../../../core/widgets/mostawa_card.dart';
import '../../../../core/widgets/mostawa_logo.dart';

/// About Mostawa Screen accessible from Profile and Settings.
class AboutMostawaScreen extends StatelessWidget {
  const AboutMostawaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: MostawaAppBar(title: context.tr('aboutMostawa')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 12),
          const Center(
            child: MostawaLogo(markSize: 72, fontSize: 28, vertical: true),
          ),
          const SizedBox(height: 12),
          Text(
            isArabic
                ? 'الإصدار ${AppConfig.appVersion}'
                : 'Version ${AppConfig.appVersion}',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: ext.mutedColor),
          ),
          const SizedBox(height: 24),
          MostawaCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic
                      ? 'منصة ذكية للعمليات الأكاديمية والإنذار المبكر بالذكاء الاصطناعي'
                      : 'Smart Academic Operations & AI Early-Warning Platform',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  isArabic
                      ? 'تمكّن منصة «مستوى» الطلاب من متابعة جدولهم الدراسي اليومي، وتسجيل الحضور عبر رمز QR الديناميكي، وتسليم الواجبات، وأداء الاختبارات الموقوتة، ومعالجة فجوات التعلم مبكراً بخطط مذاكرة مدعومة بالذكاء الاصطناعي.'
                      : 'Mostawa (مستوى) empowers students to track daily schedules, verify classroom attendance via dynamic QR codes, submit assignments, complete timed quizzes, and close learning gaps early with AI-driven study plans.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: ext.mutedColor,
                        height: 1.5,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
