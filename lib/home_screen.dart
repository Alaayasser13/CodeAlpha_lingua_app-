import 'package:flutter/material.dart';
import 'data.dart';
import 'grammar_screens.dart';
import 'language_screen.dart';
import 'progress_screen.dart';
import 'quiz_screen.dart';
import 'study_screens.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final tl = langOf(s.target), nl = langOf(s.native);
    final progress = (s.todayCount / s.dailyGoal).clamp(0.0, 1.0);

    final categories = <_Cat>[
      _Cat('Vocabulary', Icons.abc_rounded, kPurple, const VocabularyScreen()),
      _Cat('Phrases', Icons.chat_bubble_rounded, kBlue, FlashcardScreen(deck: phrasesDeck)),
      _Cat('Grammar', Icons.menu_book_rounded, const Color(0xFF8E5CF7), const GrammarScreen()),
      _Cat('Daily Lessons', Icons.today_rounded, const Color(0xFF2F9BFF), const LessonsScreen()),
      _Cat('Quiz', Icons.quiz_rounded, const Color(0xFF5B5BE0), const QuizScreen()),
      _Cat('Progress', Icons.insights_rounded, const Color(0xFF4A6CF7), const ProgressScreen()),
    ];

    return Scaffold(
      body: SafeArea(
        child: PageBody(
          child: ListView(padding: const EdgeInsets.all(20), children: [
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Welcome back! 👋',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Learning ${tl.name} from ${nl.name}',
                      style: TextStyle(color: Colors.grey.shade700)),
                ]),
              ),
              ActionChip(
                avatar: Text(tl.flag, style: const TextStyle(fontSize: 18)),
                label: const Text('Change'),
                onPressed: () => go(context, const LanguageScreen()),
              ),
            ]),
            const SizedBox(height: 20),
            AppCard(
              gradient: kGradient,
              padding: const EdgeInsets.all(20),
              child: Row(children: [
                SizedBox(
                  width: 84,
                  height: 84,
                  child: Stack(alignment: Alignment.center, children: [
                    SizedBox.expand(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 800),
                        builder: (_, v, __) => CircularProgressIndicator(
                          value: v, strokeWidth: 9, strokeCap: StrokeCap.round,
                          color: Colors.white, backgroundColor: Colors.white24),
                      ),
                    ),
                    Text('${(progress * 100).round()}%',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                  ]),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Daily goal', style: TextStyle(color: Colors.white70)),
                    Text('${s.todayCount} / ${s.dailyGoal} words',
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    Text(progress >= 1 ? 'Goal reached! 🎉' : 'Keep going, you can do it!',
                        style: const TextStyle(color: Colors.white70)),
                  ]),
                ),
                PopupMenuButton<int>(
                  icon: const Icon(Icons.tune_rounded, color: Colors.white),
                  tooltip: 'Change daily goal',
                  onSelected: s.setGoal,
                  itemBuilder: (_) => [for (final g in [3, 5, 10, 15]) PopupMenuItem(value: g, child: Text('$g words / day'))],
                ),
              ]),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: StatTile(Icons.check_circle_rounded, '${s.lessonsDoneCount}/${lessons.length}', 'Lessons completed')),
              const SizedBox(width: 12),
              Expanded(child: StatTile(Icons.school_rounded, '${s.learnedCount}', 'Words learned')),
              const SizedBox(width: 12),
              Expanded(child: StatTile(Icons.emoji_events_rounded, '${s.averageScore}%', 'Avg quiz score')),
            ]),
            const SizedBox(height: 24),
            const Text('Categories', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.25,
              children: [for (final c in categories) _CategoryCard(c)],
            ),
          ]),
        ),
      ),
    );
  }
}

class _Cat {
  final String title;
  final IconData icon;
  final Color color;
  final Widget page;
  _Cat(this.title, this.icon, this.color, this.page);
}

class _CategoryCard extends StatelessWidget {
  final _Cat c;
  const _CategoryCard(this.c);
  @override
  Widget build(BuildContext context) => AppCard(
        onTap: () => go(context, c.page),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: c.color.withValues(alpha: .12), borderRadius: BorderRadius.circular(14)),
            child: Icon(c.icon, color: c.color, size: 28),
          ),
          Text(c.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ]),
      );
}
