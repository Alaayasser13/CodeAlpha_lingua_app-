import 'package:flutter/material.dart';
import 'data.dart';
import 'widgets.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final scores = s.quizPercents;
    return Scaffold(
      appBar: AppBar(title: Text('${langOf(s.target).flag} My Progress')),
      body: PageBody(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Row(children: [
            Expanded(child: StatTile(Icons.school_rounded, '${s.learnedCount}/${allItems.length}', 'Words learned')),
            const SizedBox(width: 12),
            Expanded(child: StatTile(Icons.check_circle_rounded, '${s.lessonsDoneCount}/${lessons.length}', 'Lessons done')),
            const SizedBox(width: 12),
            Expanded(child: StatTile(Icons.emoji_events_rounded, scores.isEmpty ? '–' : '${scores.reduce((a, b) => a > b ? a : b)}%', 'Best quiz')),
          ]),
          const SizedBox(height: 24),
          const Text('By category', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          AppCard(
            child: Column(children: [
              for (final d in allDecks)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(children: [
                    Text(d.emoji, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(d.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: d.items.where((i) => s.isLearned(i.id)).length / d.items.length,
                          minHeight: 8, borderRadius: BorderRadius.circular(8), color: kPurple, backgroundColor: kBg),
                      ]),
                    ),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 24),
          Text('Quiz history (avg ${s.averageScore}%)', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (scores.isEmpty)
            const AppCard(child: Text('No quizzes yet. Take one to see your scores here!'))
          else
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final p in scores.reversed.take(12))
                Chip(label: Text('$p%'), backgroundColor: p >= 60 ? Colors.green.shade50 : Colors.orange.shade50),
            ]),
          const SizedBox(height: 32),
          TextButton.icon(
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Reset all progress'),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Reset progress?'),
                  content: const Text('This clears learned words, lessons and quiz scores.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                    FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Reset')),
                  ],
                ),
              );
              if (ok == true) s.resetProgress();
            },
          ),
        ]),
      ),
    );
  }
}
