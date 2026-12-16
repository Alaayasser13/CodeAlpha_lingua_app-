import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'data.dart';
import 'store.dart';

const kPurple = Color(0xFF6C4DFF);
const kBlue = Color(0xFF3D7BFF);
const kBg = Color(0xFFF5F4FF);
const kGradient = LinearGradient(
  colors: [kPurple, kBlue],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

/// Gives every widget access to the AppStore.
class AppScope extends InheritedNotifier<AppStore> {
  const AppScope({super.key, required AppStore store, required super.child})
      : super(notifier: store);
  static AppStore of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

void go(BuildContext c, Widget page) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => page));

/// Text-to-speech wrapper (works offline on device).
class Speaker {
  static final _tts = FlutterTts();
  static Future<void> say(String text, String langCode) async {
    try {
      await _tts.setLanguage(langOf(langCode).tts);
      await _tts.setSpeechRate(0.45);
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
  }
}

class SpeakButton extends StatelessWidget {
  final String text, lang;
  final double size;
  const SpeakButton(this.text, this.lang, {super.key, this.size = 28});
  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
        tooltip: 'Pronounce',
        iconSize: size,
        onPressed: () => Speaker.say(text, lang),
        icon: const Icon(Icons.volume_up_rounded, color: kPurple),
      );
}

/// Keeps content readable on wide screens.
class PageBody extends StatelessWidget {
  final Widget child;
  const PageBody({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Center(
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: child));
}

class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Gradient? gradient;
  const AppCard({super.key, required this.child, this.onTap, this.gradient,
      this.padding = const EdgeInsets.all(16)});
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: gradient == null ? Colors.white : null,
          gradient: gradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: kPurple.withValues(alpha: .10), blurRadius: 18, offset: const Offset(0, 6))],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  const PrimaryButton(this.label, this.icon, this.onPressed, {super.key});
  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        style: FilledButton.styleFrom(
          backgroundColor: kPurple,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      );
}

class StatTile extends StatelessWidget {
  final IconData icon;
  final String value, label;
  const StatTile(this.icon, this.value, this.label, {super.key});
  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(children: [
          Icon(icon, color: kPurple),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        ]),
      );
}
