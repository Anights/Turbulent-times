import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'compendium_page.dart' show formatCoef;

class CharacterDetailPage extends StatelessWidget {
  const CharacterDetailPage({super.key, required this.character});

  final CharacterInfo character;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(character.name),
        actions: [FavoriteButton(id: 'char:${character.id}')],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDF1E7),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  character.name.characters.first,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF5A7A3A),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      character.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            character.role,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '综合成长 ${formatCoef(character.totalCoef)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: sub,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            character.bio,
            style: const TextStyle(fontSize: 15, height: 1.7, color: ink),
          ),
          const SizedBox(height: 20),
          const Text(
            '技能',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          const SizedBox(height: 10),
          for (final (i, skill) in character.skills.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            ListCard(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      skill.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      skill.desc,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class SkillDetailPage extends StatelessWidget {
  const SkillDetailPage({super.key, required this.skill});

  final SkillEntry skill;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(skill.name),
        actions: [FavoriteButton(id: 'skill:${skill.id}')],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            skill.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${skill.profession} · ${skill.grade.isEmpty ? '?' : skill.grade} · 威力 ${skill.power} · 速度 ${skill.speed} · ${skill.range}',
            style: const TextStyle(fontSize: 14, color: sub),
          ),
          const SizedBox(height: 20),
          const Text(
            '效果',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            skill.effect,
            style: const TextStyle(fontSize: 15, height: 1.7, color: ink),
          ),
          const SizedBox(height: 20),
          const Text(
            '获取途径',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            skill.obtain,
            style: const TextStyle(fontSize: 15, height: 1.7, color: ink),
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
    return Scaffold(
      appBar: AppBar(
        title: Text(entry.name),
        actions: [FavoriteButton(id: 'neigong:${entry.id}')],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            entry.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(entry.grade, style: const TextStyle(fontSize: 14, color: sub)),
          const SizedBox(height: 20),
          for (final (i, (label, value)) in entry.rows.indexed) ...[
            if (value.isEmpty) const SizedBox.shrink() else ...[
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
          ],
        ],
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
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            entry.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(entry.grade.isEmpty ? '?' : entry.grade, style: const TextStyle(fontSize: 14, color: sub)),
          const SizedBox(height: 20),
          for (final (i, (label, value)) in entry.rows.indexed) ...[
            if (value.isEmpty) const SizedBox.shrink() else ...[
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
          ],
        ],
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
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            entry.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          const SizedBox(height: 20),
          for (final (i, (label, value)) in entry.rows.indexed) ...[
            if (value.isEmpty) const SizedBox.shrink() else ...[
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
          ],
        ],
      ),
    );
  }
}
