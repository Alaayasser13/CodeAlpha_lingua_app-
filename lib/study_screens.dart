import 'package:flutter/material.dart';
import 'data.dart';
import 'widgets.dart';

/// Lists the vocabulary categories (Greetings, Food, Travel, Daily Life).
class VocabularyScreen extends StatelessWidget {
  const VocabularyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Vocabulary')),
      body: PageBody(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          for (final d in vocabDecks)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: AppCard(
                onTap: () => go(context, FlashcardScreen(deck: d)),
                child: Row(children: [
                  Text(d.emoji, style: const TextStyle(fontSize: 34)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(d.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: d.items.where((i) => s.isLearned(i.id)).length / d.items.length,
                        minHeight: 8, borderRadius: BorderRadius.circular(8), color: kPurple,
                        backgroundColor: kBg),
                    ]),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}

class FlashcardScreen extends StatefulWidget {
  final Deck deck;
  const FlashcardScreen({super.key, required this.deck});
  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  int i = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final items = widget.deck.items;
    final done = i >= items.length;
    return Scaffold(
      appBar: AppBar(title: Text('${widget.deck.emoji} ${widget.deck.title}')),
      body: PageBody(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            LinearProgressIndicator(
              value: (done ? items.length : i) / items.length,
              minHeight: 10, borderRadius: BorderRadius.circular(10), color: kPurple, backgroundColor: Colors.white),
            const SizedBox(height: 8),
            Text(done ? 'Finished' : 'Card ${i + 1} of ${items.length}', style: TextStyle(color: Colors.grey.shade700)),
            const SizedBox(height: 16),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, anim) => SlideTransition(
                  position: Tween(begin: const Offset(.3, 0), end: Offset.zero).animate(anim),
                  child: FadeTransition(opacity: anim, child: child)),
                child: done
                    ? _done(context, items.length)
                    : _card(items[i], s.target, s.native, KeyedSubtree(key: ValueKey(i), child: const SizedBox())),
              ),
            ),
            const SizedBox(height: 16),
            if (!done)
              PrimaryButton(i == items.length - 1 ? 'Finish' : 'Next Card', Icons.arrow_forward_rounded, () {
                s.markLearned(items[i].id);
                setState(() => i++);
              }),
          ]),
        ),
      ),
    );
  }

  Widget _card(Item item, String target, String native, Widget _) => AppCard(
        key: ValueKey(item.id),
        padding: const EdgeInsets.all(28),
        child: SizedBox.expand(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Chip(label: Text(item.kind), backgroundColor: kBg, side: BorderSide.none),
            const SizedBox(height: 20),
            Text(langOf(target).flag, style: const TextStyle(fontSize: 30)),
            const SizedBox(height: 8),
            Text(item.of(target), textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: kPurple)),
            const SizedBox(height: 12),
            SpeakButton(item.of(target), target, size: 34),
            const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Divider()),
            Text(langOf(native).name, style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 6),
            Text(item.of(native), textAlign: TextAlign.center, style: const TextStyle(fontSize: 24)),
          ]),
        ),
      );

  Widget _done(BuildContext context, int n) => AppCard(
        key: const ValueKey('done'),
        child: SizedBox.expand(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('🎉', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 12),
            const Text('Deck complete!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('You studied $n cards.', style: TextStyle(color: Colors.grey.shade700)),
            const SizedBox(height: 24),
            OutlinedButton.icon(onPressed: () => setState(() => i = 0), icon: const Icon(Icons.replay_rounded), label: const Text('Study again')),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back')),
          ]),
        ),
      );
}

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final today = todayLessonIndex();
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Lessons')),
      body: PageBody(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          for (var k = 0; k < lessons.length; k++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: AppCard(
                onTap: () => go(context, LessonDetailScreen(lesson: lessons[k])),
                child: Row(children: [
                  Text(lessons[k].emoji, style: const TextStyle(fontSize: 34)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (k == today)
                        const Text("TODAY'S LESSON", style: TextStyle(color: kBlue, fontSize: 11, fontWeight: FontWeight.bold)),
                      Text(lessons[k].title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(lessons[k].subtitle, style: TextStyle(color: Colors.grey.shade600)),
                    ]),
                  ),
                  Icon(s.lessonDone(lessons[k].id) ? Icons.check_circle_rounded : Icons.circle_outlined,
                      color: s.lessonDone(lessons[k].id) ? Colors.green : Colors.grey),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}

class LessonDetailScreen extends StatelessWidget {
  final Lesson lesson;
  const LessonDetailScreen({super.key, required this.lesson});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final done = s.lessonDone(lesson.id);
    return Scaffold(
      appBar: AppBar(title: Text('${lesson.emoji} ${lesson.title}')),
      body: PageBody(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.all(20), children: [
              for (final item in lesson.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppCard(
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(item.kind.toUpperCase(), style: const TextStyle(fontSize: 11, color: kBlue, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(item.of(s.target), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kPurple)),
                          Text(item.of(s.native), style: TextStyle(fontSize: 15, color: Colors.grey.shade700)),
                        ]),
                      ),
                      SpeakButton(item.of(s.target), s.target),
                    ]),
                  ),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: PrimaryButton(done ? 'Completed ✓ (tap to undo)' : 'Mark as completed',
                done ? Icons.undo_rounded : Icons.check_rounded, () => s.toggleLesson(lesson)),
          ),
        ]),
      ),
    );
  }
}
