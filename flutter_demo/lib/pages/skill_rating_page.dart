import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';

class SkillRatingPage extends StatelessWidget {
  const SkillRatingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final guide = AppDataScope.of(context)
        .guides
        .where((g) => g.id == 'skill-rating')
        .firstOrNull;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BackButton(
                      color: primary,
                      style: IconButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(32, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      '攻略目录',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6ECD7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.rate_review_outlined,
                      color: Color(0xFFA8801E),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          guide?.title ?? '浊世·武功评级',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          guide?.summary ?? '武功强度梯度评级，个人向参考。',
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: sub,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 1,
              color: cardBorder,
              margin: const EdgeInsets.symmetric(vertical: 8),
            ),
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.construction_outlined, size: 40, color: sub),
                    SizedBox(height: 12),
                    Text(
                      '页面开发中',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      '武功评级内容正在整理，敬请期待后续版本更新。',
                      style: TextStyle(fontSize: 14, color: sub),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
