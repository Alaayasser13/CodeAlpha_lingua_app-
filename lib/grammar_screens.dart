import 'package:flutter/material.dart';
import 'data.dart';
import 'grammar_data.dart';
import 'study_screens.dart';
import 'widgets.dart';

/// Shows a sentence and highlights the [bracketed] grammar form.
Widget highlighted(String s, {double size = 20}) {
  final spans = <InlineSpan>[];
  var pos = 0;
  for (final m in RegExp(r'\[(.*?)\]').allMatches(s)) {
    if (m.start > pos) spans.add(TextSpan(text: s.substring(pos, m.start)));
    spans.add(TextSpan(
      text: m.group(1),
      style: TextStyle(color: kPurple, fontWeight: FontWeight.bold, backgroundColor: kPurple.withValues(alpha: .10)),
    ));
    pos = m.end;
  }
  if (pos < s.length) spans.add(TextSpan(text: s.substring(pos)));
  return Text.rich(TextSpan(style: TextStyle(fontSize: size, color: Colors.black87, height: 1.4), children: spans));
}

class GrammarScreen extends StatelessWidget {
  const GrammarScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('📘 Grammar · ${langOf(s.target).name}')),
      body: PageBody(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Text('Learn the rule, see examples, then practice.', style: TextStyle(color: Colors.grey.shade700)),
          const SizedBox(height: 16),
          for (final t in grammarTopics)
            _topicCard(context, t.emoji, t.title, t.subtitle, () => go(context, GrammarTopicScreen(topic: t))),
          _topicCard(context, '📝', 'Simple Sentences', 'Flashcards with everyday sentences',
              () => go(context, FlashcardScreen(deck: grammarDeck))),
        ]),
      ),
    );
  }

  Widget _topicCard(BuildContext c, String emoji, String title, String sub, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: AppCard(
          onTap: onTap,
          child: Row(children: [
            Container(
              width: 54,
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(16)),
              child: Text(emoji, style: const TextStyle(fontSize: 28)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(sub, style: TextStyle(color: Colors.grey.shade600)),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded),
          ]),
        ),
      );
}

class GrammarTopicScreen extends StatelessWidget {
  final GTopic topic;
  const GrammarTopicScreen({super.key, required this.topic});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('${topic.emoji} ${topic.title}'),
          bottom: const TabBar(
            labelColor: kPurple,
            indicatorColor: kPurple,
            tabs: [Tab(text: 'Learn'), Tab(text: 'Examples'), Tab(text: 'Practice')],
          ),
        ),
        body: PageBody(
          child: TabBarView(children: [_Learn(topic), _Examples(topic), _Practice(topic)]),
        ),
      ),
    );
  }
}

class _Learn extends StatelessWidget {
  final GTopic topic;
  const _Learn(this.topic);
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = topic.lessons[s.target]!;
    TableRow row(List<String> cells, {bool head = false}) => TableRow(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
          children: [
            for (var i = 0; i < cells.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                child: Text(cells[i],
                    style: TextStyle(
                        fontSize: head ? 13 : 18,
                        fontWeight: head || i == 1 ? FontWeight.bold : FontWeight.normal,
                        color: head ? Colors.grey.shade600 : (i == 1 ? kPurple : Colors.black87))),
              ),
          ],
        );
    return ListView(padding: const EdgeInsets.all(20), children: [
      AppCard(
        gradient: kGradient,
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('💡 How it works · ${langOf(s.target).flag}', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Text(l.rule, style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.45)),
        ]),
      ),
      const SizedBox(height: 18),
      AppCard(
        child: Table(
          columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(1.4)},
          children: [row(l.headers, head: true), for (final r in l.rows) row(r)],
        ),
      ),
    ]);
  }
}

class _Examples extends StatelessWidget {
  final GTopic topic;
  const _Examples(this.topic);
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return ListView(padding: const EdgeInsets.all(20), children: [
      for (final e in topic.examples)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  highlighted(e.t[s.target]!, size: 21),
                  const SizedBox(height: 6),
                  Text(e.plain(s.native), style: TextStyle(fontSize: 15, color: Colors.grey.shade700)),
                ]),
              ),
              SpeakButton(e.plain(s.target), s.target),
            ]),
          ),
        ),
    ]);
  }
}

class _Q {
  final String blanked, full, answer, hint;
  final List<String> options;
  _Q(this.blanked, this.full, this.answer, this.hint, this.options);
}

class _Practice extends StatefulWidget {
  final GTopic topic;
  const _Practice(this.topic);
  @override
  State<_Practice> createState() => _PracticeState();
}

class _PracticeState extends State<_Practice> {
  List<_Q>? qs;
  int i = 0, score = 0;
  String? picked;
  bool finished = false;

  List<_Q> _build(String target, String native) {
    final lesson = widget.topic.lessons[target]!;
    final forms = lesson.rows.map((r) => r[1]).toSet();
    final pronouns = lesson.rows.map((r) => r[0]).toSet();
    final list = [...widget.topic.examples]..shuffle();
    return list.map((ex) {
      final sentence = ex.t[target]!;
      final answer = RegExp(r'\[(.*?)\]').firstMatch(sentence)!.group(1)!;
      final pool = forms.contains(answer) ? forms : pronouns; // Arabic "to be" blanks the pronoun
      final wrong = ({...pool, ...lesson.extras}..remove(answer)).toList()..shuffle();
      return _Q(sentence.replaceFirst(RegExp(r'\[.*?\]'), '___'), sentence, answer, ex.plain(native),
          ([answer, ...wrong.take(2)])..shuffle());
    }).toList();
  }

  void _next() {
    if (i == qs!.length - 1) {
      setState(() => finished = true);
    } else {
      setState(() {
        i++;
        picked = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    qs ??= _build(s.target, s.native);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: finished ? _result(s.target) : _question(s.target),
      ),
    );
  }

  Widget _question(String target) {
    final q = qs![i];
    final answered = picked != null;
    final ok = picked == q.answer;
    return ListView(key: ValueKey(i), children: [
      LinearProgressIndicator(
          value: (i + 1) / qs!.length, minHeight: 10, borderRadius: BorderRadius.circular(10),
          color: kPurple, backgroundColor: Colors.white),
      const SizedBox(height: 8),
      Text('Question ${i + 1} of ${qs!.length}', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade700)),
      const SizedBox(height: 16),
      AppCard(
        gradient: kGradient,
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const Text('Complete the sentence', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          Text(answered ? q.full.replaceAll(RegExp(r'[\[\]]'), '') : q.blanked,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, height: 1.35)),
          const SizedBox(height: 8),
          Text('Meaning: ${q.hint}', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
        ]),
      ),
      const SizedBox(height: 16),
      for (final o in q.options)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _choice(o, answered, o == q.answer, o == picked, () => setState(() {
                picked = o;
                if (o == q.answer) score++;
              })),
        ),
      if (answered) ...[
        const SizedBox(height: 4),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Flexible(
            child: Text(ok ? '✅ Correct!' : '❌ Not quite. The correct answer is "${q.answer}".',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w600, color: ok ? Colors.green.shade700 : Colors.red.shade700)),
          ),
          SpeakButton(q.full.replaceAll(RegExp(r'[\[\]]'), ''), target, size: 22),
        ]),
        const SizedBox(height: 8),
        PrimaryButton(i == qs!.length - 1 ? 'See results' : 'Next question', Icons.arrow_forward_rounded, _next),
      ],
    ]);
  }

  Widget _choice(String text, bool answered, bool isCorrect, bool isPicked, VoidCallback onTap) {
    final color = !answered ? Colors.grey.shade300 : isCorrect ? Colors.green : isPicked ? Colors.red : Colors.grey.shade300;
    final filled = answered && (isCorrect || isPicked);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: filled ? color.withValues(alpha: .12) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: answered ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500))),
            if (answered && isCorrect) const Icon(Icons.check_circle, color: Colors.green),
            if (answered && isPicked && !isCorrect) const Icon(Icons.cancel, color: Colors.red),
          ]),
        ),
      ),
    );
  }

  Widget _result(String target) {
    final total = qs!.length;
    final pct = (score * 100 / total).round();
    return Center(
      key: const ValueKey('result'),
      child: AppCard(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(pct >= 60 ? '🏆' : '💪', style: const TextStyle(fontSize: 60)),
          Text('$score / $total', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold, color: kPurple)),
          const SizedBox(height: 12),
          Text(
            pct == 100
                ? 'Perfect! You really know this topic. 🌟'
                : pct >= 60
                    ? 'Good job! Check the Examples tab to fix the ones you missed.'
                    : 'Keep going! Re-read the Learn tab, then try again.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          PrimaryButton('Try again', Icons.replay_rounded, () => setState(() {
                qs = null;
                i = 0;
                score = 0;
                picked = null;
                finished = false;
              })),
        ]),
      ),
    );
  }
}
