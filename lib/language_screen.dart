import 'package:flutter/material.dart';
import 'data.dart';
import 'widgets.dart';

class LanguageScreen extends StatefulWidget {
  final bool firstRun;
  const LanguageScreen({super.key, this.firstRun = false});
  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String? t, n;

  String _other(String code) => languages.firstWhere((l) => l.code != code).code;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    t ??= s.target;
    n ??= s.native;
    return Scaffold(
      appBar: widget.firstRun ? null : AppBar(title: const Text('Languages')),
      body: SafeArea(
        child: PageBody(
          child: ListView(padding: const EdgeInsets.all(20), children: [
            if (widget.firstRun) ...[
              const SizedBox(height: 16),
              const Text('🌍', style: TextStyle(fontSize: 56), textAlign: TextAlign.center),
              const Text('Welcome to Lingua',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Choose your languages to get started.',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 24),
            ],
            const Text('I want to learn', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _choices(t!, (c) => setState(() {
                  t = c;
                  if (n == c) n = _other(c);
                })),
            const SizedBox(height: 24),
            const Text('My native language', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _choices(n!, (c) => setState(() {
                  n = c;
                  if (t == c) t = _other(c);
                })),
            const SizedBox(height: 32),
            PrimaryButton(widget.firstRun ? 'Start learning' : 'Save', Icons.check_rounded, () {
              s.setLanguages(t!, n!);
              if (!widget.firstRun) Navigator.pop(context);
            }),
          ]),
        ),
      ),
    );
  }

  Widget _choices(String selected, ValueChanged<String> onPick) => Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final l in languages)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 150,
              decoration: BoxDecoration(
                color: selected == l.code ? kPurple : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: selected == l.code ? kPurple : Colors.grey.shade300, width: 2),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onPick(l.code),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                  child: Row(children: [
                    Text(l.flag, style: const TextStyle(fontSize: 26)),
                    const SizedBox(width: 10),
                    Text(l.name,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: selected == l.code ? Colors.white : Colors.black87)),
                  ]),
                ),
              ),
            ),
        ],
      );
}
