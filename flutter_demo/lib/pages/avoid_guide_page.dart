import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';

class AvoidGuidePage extends StatelessWidget {
  const AvoidGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final guide = AppDataScope.of(context).avoidGuide;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          itemCount: guide.items.isEmpty ? 2 : guide.items.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) return _header(guide);
            if (guide.items.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    'avoid_guide.json 尚无数据',
                    style: TextStyle(fontSize: 14, color: sub),
                  ),
                ),
              );
            }
            return Padding(
              padding: EdgeInsets.only(
                bottom: index < guide.items.length ? 12 : 0,
              ),
              child: _itemCard(index, guide.items[index - 1]),
            );
          },
        ),
      ),
    );
  }

  Widget _header(AvoidGuide guide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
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
        const SizedBox(height: 4),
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
              margin: const EdgeInsets.only(top: 8, bottom: 12),
            ),
      ],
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
