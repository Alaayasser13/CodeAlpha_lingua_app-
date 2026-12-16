import 'package:flutter/material.dart';
import 'data.dart';
import 'widgets.dart';

class _Question {
  final Item item;
  final String answer;
  final List<String> options;
  _Question(this.item, this.answer, this.options);
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const total = 5;
  List<_Question>? qs;
  int index = 0, score = 0;
  String? picked;
  bool finished = false;

  List<_Question> _build(String native) {
    final pool = [...allItems]..shuffle();
    return pool.take(total).map((item) {
      final answer = item.of(native);
      final wrong = (allItems.where((o) => o.id != item.id).map((o) => o.of(native)).toSet()..remove(answer)).toList()
        ..shuffle();
      return _Question(item, answer, ([answer, ...wrong.take(3)])..shuffle());
    }).toList();
  }

  void _next() {
    final s = AppScope.of(context);
    if (index == total - 1) {
      s.addQuiz(score, total);
      setState(() => finished = true);
    } else {
      setState(() {
        index++;
        picked = null;
      });
    }
  }

  String _feedback(int pct) => pct == 100
      ? 'Perfect score! Amazing work! 🌟'
      : pct >= 60
          ? 'Good job! Review the words you missed in Flashcards to reach 100%.'
          : 'Keep practicing! Try the Daily Lessons and listen to each word before retaking the quiz.';

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    qs ??= _build(s.native);
    return Scaffold(
      appBar: AppBar(title: const Text('Quick Quiz')),
      body: PageBody(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: finished ? _result(s.target) : _question(s.target, s.native),
          ),
        ),
      ),
    );
  }

  Widget _question(String target, String native) {
    final q = qs![index];
    final answered = picked != null;
    return Column(key: ValueKey(index), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LinearProgressIndicator(value: (index + 1) / total, minHeight: 10, borderRadius: BorderRadius.circular(10),
          color: kPurple, backgroundColor: Colors.white),
      const SizedBox(height: 8),
      Text('Question ${index + 1} of $total', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade700)),
      const SizedBox(height: 16),
      AppCard(
        gradient: kGradient,
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Text('What does this mean in ${langOf(native).name}?', style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          Text(q.item.of(target), textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          IconButton(onPressed: () => Speaker.say(q.item.of(target), target),
              icon: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 30)),
        ]),
      ),
      const SizedBox(height: 16),
      for (final o in q.options)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _Option(
            text: o,
            state: !answered
                ? _OptState.idle
                : o == q.answer
                    ? _OptState.correct
                    : o == picked
                        ? _OptState.wrong
                        : _OptState.idle,
            onTap: answered
                ? null
                : () => setState(() {
                      picked = o;
                      if (o == q.answer) score++;
                    }),
          ),
        ),
      if (answered) ...[
        Text(
          picked == q.answer
              ? '✅ Correct!'
              : '❌ Not quite. The correct answer is "${q.answer}".',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w600, color: picked == q.answer ? Colors.green.shade700 : Colors.red.shade700),
        ),
        const SizedBox(height: 12),
        PrimaryButton(index == total - 1 ? 'See results' : 'Next question', Icons.arrow_forward_rounded, _next),
      ],
    ]);
  }

  Widget _result(String target) {
    final pct = (score * 100 / total).round();
    return Center(
      key: const ValueKey('result'),
      child: AppCard(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(pct >= 60 ? '🏆' : '💪', style: const TextStyle(fontSize: 60)),
          const SizedBox(height: 8),
          Text('$score / $total', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold, color: kPurple)),
          Text('$pct%', style: TextStyle(fontSize: 18, color: Colors.grey.shade700)),
          const SizedBox(height: 16),
          Text(_feedback(pct), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 24),
          PrimaryButton('Try again', Icons.replay_rounded, () => setState(() {
                qs = null;
                index = 0;
                score = 0;
                picked = null;
                finished = false;
              })),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back to home')),
        ]),
      ),
    );
  }
}

enum _OptState { idle, correct, wrong }

class _Option extends StatelessWidget {
  final String text;
  final _OptState state;
  final VoidCallback? onTap;
  const _Option({required this.text, required this.state, this.onTap});
  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _OptState.correct => Colors.green,
      _OptState.wrong => Colors.red,
      _ => Colors.grey.shade300,
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: state == _OptState.idle ? Colors.white : color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500))),
            if (state == _OptState.correct) const Icon(Icons.check_circle, color: Colors.green),
            if (state == _OptState.wrong) const Icon(Icons.cancel, color: Colors.red),
          ]),
        ),
      ),
    );
  }
}
