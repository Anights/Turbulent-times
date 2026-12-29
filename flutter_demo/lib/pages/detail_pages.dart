import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class _BackArrow extends StatelessWidget {
  const _BackArrow();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(14, 24),
      painter: _BackArrowPainter(),
    );
  }
}

class _BackArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.butt;
    final h = size.height;
    final midY = h / 2;
    final path = Path()
      ..moveTo(size.width - 1, 4)
      ..lineTo(1, midY)
      ..lineTo(size.width - 1, h - 4);
    canvas.drawPath(path, paint..strokeJoin = StrokeJoin.miter);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SkillDetailPage extends StatelessWidget {
  const SkillDetailPage({super.key, required this.skill});

  final SkillEntry skill;

  static const _cardBg = Color(0xFFF7F4EE);

  @override
  Widget build(BuildContext context) {
    final effectItems = skill.effects.isNotEmpty
        ? skill.effects
        : (skill.effect.isEmpty
            ? <String>[]
            : skill.effect.split('；').map((e) => e.trim()).where((e) => e.isNotEmpty).toList());
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 92,
        leading: GestureDetector(
          onTap: () => Navigator.of(context).maybePop(),
          behavior: HitTestBehavior.opaque,
          child: const Padding(
            padding: EdgeInsets.only(left: 16, right: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _BackArrow(),
                SizedBox(width: 6),
                Text(
                  '返回',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        title: const Text('武学详情'),
        centerTitle: true,
        toolbarHeight: 50,
        actions: [FavoriteButton(id: 'skill:${skill.id}')],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) => switch (index) {
          0 => _nameCard(),
          1 => _statCard(),
          _ => _effectCard(effectItems),
        },
      ),
    );
  }

  Widget _nameCard() {
    return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cardBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Text(
                    skill.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    children: [
                      _pill(skill.profession),
                      const SizedBox(width: 8),
                      _pill(skill.grade.isEmpty ? '?' : skill.grade),
                    ],
                  ),
                ),
                Container(height: 1, color: cardBorder),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '【获取途径】',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: primary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          skill.obtain.isEmpty ? '暂未记录' : skill.obtain,
                          style: const TextStyle(fontSize: 14, color: ink),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
  }

  Widget _statCard() {
    return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cardBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  child: Text(
                    '武学基础数值',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: primary,
                    ),
                  ),
                ),
                Container(height: 1, color: cardBorder),
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                  child: Table(
                    border: TableBorder(
                      horizontalInside: BorderSide(color: cardBorder, width: 1),
                      verticalInside: BorderSide(color: cardBorder, width: 1),
                    ),
                    children: [
                      TableRow(
                        children: [
                          _statCellBox('威力', skill.power.toString(), true),
                          _statCellBox('速度', skill.speed.toString(), false),
                          _statCellBox('范围', skill.range, false),
                        ],
                      ),
                      TableRow(
                        children: [
                          _statCellBox('暴击', skill.sortCrit.isEmpty ? '-' : skill.sortCrit, false),
                          _statCellBox('爆伤', skill.sortCritDamage.isEmpty ? '-' : skill.sortCritDamage, false),
                          _statCellBox('闪避', '-', false),
                        ],
                      ),
                      TableRow(
                        children: [
                          _statCellBox('免伤', '-', false),
                          _statCellBox('反伤', '-', false),
                          _statCellBox('格挡', '-', false),
                        ],
                      ),
                      TableRow(
                        children: [
                          _statCellBox('吸血', '-', false),
                          _statCellBox('破闪避', skill.sortPierceDodge.isEmpty ? '-' : skill.sortPierceDodge, false),
                          _statCellBox('破格挡', skill.sortPierceBlock.isEmpty ? '-' : skill.sortPierceBlock, false),
                        ],
                      ),

                    ],
                  ),
                ),
              ],
            ),
          );
  }

  Widget _effectCard(List<String> effectItems) {
    return Container(
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cardBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Text(
                    '特殊效果',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: primary,
                    ),
                  ),
                ),
                Container(height: 1, color: cardBorder),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (i, e) in effectItems.indexed) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 4,
                                height: 4,
                                margin: const EdgeInsets.only(top: 8, right: 8),
                                decoration: BoxDecoration(
                                  color: primary,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  e,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    height: 1.5,
                                    color: ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (i < effectItems.length - 1)
                          Container(height: 1, color: cardBorder),
                      ],
                      if (effectItems.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Text(
                            '暂无特殊效果',
                            style: const TextStyle(fontSize: 15, color: sub),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }


  Widget _statCellBox(String label, String value, bool highlight) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: sub),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: highlight ? primary : ink,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class NeigongDetailPage extends StatelessWidget {
  const NeigongDetailPage({super.key, required this.entry});

  final NeigongEntry entry;

  @override
  Widget build(BuildContext context) {
    final rows = entry.effectRows;
    return Scaffold(
      appBar: AppBar(
        title: Text(entry.name),
        actions: [FavoriteButton(id: 'neigong:${entry.id}')],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: rows.length + 4,
        itemBuilder: (context, index) {
          switch (index) {
            case 0:
              return Text(
                entry.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              );
            case 1:
              return const SizedBox(height: 8);
            case 2:
              return Text(entry.grade, style: const TextStyle(fontSize: 14, color: sub));
            case 3:
              return const SizedBox(height: 20);
          }
          final i = index - 4;
          final (label, value) = rows[i];
          if (value.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(fontSize: 15, height: 1.7, color: ink),
              ),
              if (i < rows.length - 1) const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}

class EquipmentDetailPage extends StatelessWidget {
  const EquipmentDetailPage({super.key, required this.entry});

  final EquipmentEntry entry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(entry.name),
        actions: [FavoriteButton(id: 'equipment:${entry.id}')],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: entry.rows.length + 4,
        itemBuilder: (context, index) {
          switch (index) {
            case 0:
              return Text(
                entry.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              );
            case 1:
              return const SizedBox(height: 8);
            case 2:
              return Text(entry.grade.isEmpty ? '?' : entry.grade, style: const TextStyle(fontSize: 14, color: sub));
            case 3:
              return const SizedBox(height: 20);
          }
          final i = index - 4;
          final (label, value) = entry.rows[i];
          if (value.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(fontSize: 15, height: 1.7, color: ink),
              ),
              if (i < entry.rows.length - 1) const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}

class CraftDetailPage extends StatelessWidget {
  const CraftDetailPage({super.key, required this.entry});

  final CraftEntry entry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(entry.name),
        actions: [FavoriteButton(id: 'craft:${entry.id}')],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: entry.rows.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Text(
              entry.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            );
          }
          if (index == 1) return const SizedBox(height: 20);
          final i = index - 2;
          final (label, value) = entry.rows[i];
          if (value.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(fontSize: 15, height: 1.7, color: ink),
              ),
              if (i < entry.rows.length - 1) const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}

class TalentDetailPage extends StatelessWidget {
  const TalentDetailPage({super.key, required this.entry});

  final TalentEntry entry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(entry.name),
        actions: [FavoriteButton(id: 'talent:${entry.id}')],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: entry.rows.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Text(
              entry.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            );
          }
          if (index == 1) return const SizedBox(height: 20);
          final i = index - 2;
          final (label, value) = entry.rows[i];
          if (value.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(fontSize: 15, height: 1.7, color: ink),
              ),
              if (i < entry.rows.length - 1) const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}
