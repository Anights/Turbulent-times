import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class AvoidGuidePage extends StatelessWidget {
  const AvoidGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final guide = AppDataScope.of(context).avoidGuide;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: BackButton(color: primary),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7E3DC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFFA03A2E),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          guide.title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          guide.subtitle,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.5,
                            color: ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FavoriteButton(id: 'guide:${guide.id}'),
                ],
              ),
            ),
            if (guide.ps.isNotEmpty) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'PS：${guide.ps}',
                  style:
                      const TextStyle(fontSize: 13, height: 1.6, color: sub),
                ),
              ),
            ],
            Container(
              height: 1,
              color: cardBorder,
              margin: const EdgeInsets.symmetric(vertical: 14),
            ),
            if (guide.items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    'avoid_guide.json 尚无数据',
                    style: TextStyle(fontSize: 14, color: sub),
                  ),
                ),
              )
            else
              for (final (i, item) in guide.items.indexed) ...[
                if (i > 0) const SizedBox(height: 12),
                _itemCard(i + 1, item),
              ],
          ],
        ),
      ),
    );
  }

  Widget _itemCard(int index, AvoidGuideItem item) {
    final warning = item.warning;
    return Container(
      decoration: BoxDecoration(
        color: warning ? const Color(0xFFF9E9E4) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: warning ? const Color(0xFFD9A898) : cardBorder,
        ),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$index',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: warning ? primary : sub,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                if (item.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  item.body,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.7,
                    color: ink,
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
