// Grammar content: Verb "to be", Present Simple, Past Simple.
// Example sentences are written in all 5 languages. The word in [brackets]
// is the grammar form that gets highlighted and blanked out in exercises.

class GEx {
  final Map<String, String> t;
  const GEx(this.t);
  String plain(String l) => t[l]!.replaceAll(RegExp(r'[\[\]]'), '');
}

GEx _g(String en, String es, String fr, String de, String ar) =>
    GEx({'en': en, 'es': es, 'fr': fr, 'de': de, 'ar': ar});

class GLesson {
  final String rule;
  final List<String> headers;
  final List<List<String>> rows; // [pronoun, form]
  final List<String> extras; // extra wrong answers for exercises
  GLesson(this.rule, this.rows, {this.headers = const ['Pronoun', 'Form'], this.extras = const []});
}

List<List<String>> _r(List<String> s) => s.map((e) => e.split('|')).toList();

class GTopic {
  final String id, title, subtitle, emoji;
  final Map<String, GLesson> lessons;
  final List<GEx> examples;
  const GTopic(this.id, this.title, this.subtitle, this.emoji, this.lessons, this.examples);
}

final grammarTopics = <GTopic>[
  // ------------------------------------------------------------ TO BE
  GTopic('be', 'Verb "to be"', 'I am, you are, he is...', '🌟', {
    'en': GLesson(
        "'To be' says who or what someone is. It changes with the subject: I am, you are, he/she/it is, we are, they are. Short forms: I'm, you're, she's.",
        _r(['I|am', 'You|are', 'He / She / It|is', 'We|are', 'They|are'])),
    'es': GLesson(
        'Spanish has two verbs for "to be": SER (identity, job, origin) and ESTAR (feelings, location). This table shows SER, used in the examples to say who someone is.',
        _r(['Yo|soy', 'Tú|eres', 'Él / Ella|es', 'Nosotros|somos', 'Ellos|son'])),
    'fr': GLesson(
        'Être is the verb "to be". It is irregular, so learn the forms by heart. Use it for identity, jobs and descriptions.',
        _r(['Je|suis', 'Tu|es', 'Il / Elle|est', 'Nous|sommes', 'Ils / Elles|sont'])),
    'de': GLesson(
        'Sein is the verb "to be". It is irregular. Careful: "sie" can mean "she" (sie ist) or "they" (sie sind).',
        _r(['Ich|bin', 'Du|bist', 'Er / Sie / Es|ist', 'Wir|sind', 'Sie|sind'])),
    'ar': GLesson(
        'In the present tense Arabic has no verb "to be". Just put the pronoun and the noun or adjective together: أنا طالب = "I (am a) student".',
        _r(['أنا|أنا طالب', 'أنت|أنت طويل', 'هو|هو معلم', 'هي|هي معلمة', 'نحن|نحن مصريون', 'هم|هم أصدقاء']),
        headers: const ['Pronoun', 'Sentence']),
  }, [
    _g('I [am] a student.', 'Yo [soy] estudiante.', 'Je [suis] étudiant.', 'Ich [bin] Student.', '[أنا] طالب.'),
    _g('You [are] tall.', 'Tú [eres] alto.', 'Tu [es] grand.', 'Du [bist] groß.', '[أنت] طويل.'),
    _g('She [is] a teacher.', 'Ella [es] profesora.', 'Elle [est] professeure.', 'Sie [ist] Lehrerin.', '[هي] معلمة.'),
    _g('We [are] Egyptian.', 'Nosotros [somos] egipcios.', 'Nous [sommes] égyptiens.', 'Wir [sind] Ägypter.', '[نحن] مصريون.'),
    _g('They [are] friends.', 'Ellos [son] amigos.', 'Ils [sont] amis.', 'Sie [sind] Freunde.', '[هم] أصدقاء.'),
  ]),

  // ------------------------------------------------------------ PRESENT SIMPLE
  GTopic('present', 'Present Simple', 'Habits and facts: I work', '☀️', {
    'en': GLesson(
        'Use the present simple for habits and facts. Use the base verb, and add -s for he/she/it: I work, she works.',
        _r(['I|work', 'You|work', 'He / She / It|works', 'We|work', 'They|work']),
        headers: const ['Pronoun', 'Form (to work)'], extras: const ['working', 'worked']),
    'es': GLesson(
        'Drop -ar from the infinitive and add: -o, -as, -a, -amos, -an. Used for habits and facts. The pronoun is often left out: "Trabajo en casa."',
        _r(['Yo|trabajo', 'Tú|trabajas', 'Él / Ella|trabaja', 'Nosotros|trabajamos', 'Ellos|trabajan']),
        headers: const ['Pronoun', 'Form (trabajar)']),
    'fr': GLesson(
        'For -er verbs, drop -er and add: -e, -es, -e, -ons, -ent. Used for habits and facts.',
        _r(['Je|travaille', 'Tu|travailles', 'Il / Elle|travaille', 'Nous|travaillons', 'Ils / Elles|travaillent']),
        headers: const ['Pronoun', 'Form (travailler)']),
    'de': GLesson(
        'Drop -en and add: -e, -st, -t, -en, -en. Stems ending in -t or -d add an extra e: du arbeitest, er arbeitet.',
        _r(['Ich|arbeite', 'Du|arbeitest', 'Er / Sie / Es|arbeitet', 'Wir|arbeiten', 'Sie|arbeiten']),
        headers: const ['Pronoun', 'Form (arbeiten)']),
    'ar': GLesson(
        'Present verbs start with a prefix that matches the subject: أ (I), ت (you / she), ي (he / they), ن (we).',
        _r(['أنا|أعمل', 'أنت|تعمل', 'هو|يعمل', 'هي|تعمل', 'نحن|نعمل', 'هم|يعملون']),
        headers: const ['Pronoun', 'Form (يعمل)']),
  }, [
    _g('I [work] every day.', 'Yo [trabajo] todos los días.', 'Je [travaille] tous les jours.', 'Ich [arbeite] jeden Tag.', 'أنا [أعمل] كل يوم.'),
    _g('You [work] in a shop.', 'Tú [trabajas] en una tienda.', 'Tu [travailles] dans un magasin.', 'Du [arbeitest] in einem Geschäft.', 'أنت [تعمل] في متجر.'),
    _g('He [works] at home.', 'Él [trabaja] en casa.', 'Il [travaille] à la maison.', 'Er [arbeitet] zu Hause.', 'هو [يعمل] في المنزل.'),
    _g('We [work] together.', 'Nosotros [trabajamos] juntos.', 'Nous [travaillons] ensemble.', 'Wir [arbeiten] zusammen.', 'نحن [نعمل] معًا.'),
    _g('They [work] in the city.', 'Ellos [trabajan] en la ciudad.', 'Ils [travaillent] dans la ville.', 'Sie [arbeiten] in der Stadt.', 'هم [يعملون] في المدينة.'),
  ]),

  // ------------------------------------------------------------ PAST SIMPLE
  GTopic('past', 'Past Simple', 'Finished actions: I worked', '⏪', {
    'en': GLesson(
        'Add -ed to regular verbs to talk about finished actions: worked, played. The form is the same for every subject. Irregular verbs change: go → went.',
        _r(['I|worked', 'You|worked', 'He / She / It|worked', 'We|worked', 'They|worked']),
        headers: const ['Pronoun', 'Form (to work)'], extras: const ['work', 'works', 'working']),
    'es': GLesson(
        'Drop -ar and add the past endings: -é, -aste, -ó, -amos, -aron. Used for finished actions in the past.',
        _r(['Yo|trabajé', 'Tú|trabajaste', 'Él / Ella|trabajó', 'Nosotros|trabajamos', 'Ellos|trabajaron']),
        headers: const ['Pronoun', 'Form (trabajar)']),
    'fr': GLesson(
        'The passé composé = avoir (j\'ai, tu as, il a, nous avons, ils ont) + past participle (travaillé).',
        _r(["J'|ai travaillé", 'Tu|as travaillé', 'Il / Elle|a travaillé', 'Nous|avons travaillé', 'Ils / Elles|ont travaillé']),
        headers: const ['Pronoun', 'Form (travailler)']),
    'de': GLesson(
        'Everyday German uses the Perfekt: haben (habe, hast, hat, haben) + past participle (gearbeitet).',
        _r(['Ich|habe gearbeitet', 'Du|hast gearbeitet', 'Er / Sie / Es|hat gearbeitet', 'Wir|haben gearbeitet', 'Sie|haben gearbeitet']),
        headers: const ['Pronoun', 'Form (arbeiten)']),
    'ar': GLesson(
        'The past tense uses endings that match the subject: عملتُ (I), عملتَ (you), عمل (he), عملت (she), عملنا (we), عملوا (they).',
        _r(['أنا|عملتُ', 'أنتَ|عملتَ', 'هو|عمل', 'هي|عملت', 'نحن|عملنا', 'هم|عملوا']),
        headers: const ['Pronoun', 'Form (عمل)']),
  }, [
    _g('I [worked] yesterday.', 'Yo [trabajé] ayer.', "J'[ai travaillé] hier.", 'Ich [habe gearbeitet] gestern.', 'أنا [عملتُ] أمس.'),
    _g('You [worked] a lot.', 'Tú [trabajaste] mucho.', 'Tu [as travaillé] beaucoup.', 'Du [hast gearbeitet] viel.', 'أنتَ [عملتَ] كثيرًا.'),
    _g('She [worked] at school.', 'Ella [trabajó] en la escuela.', "Elle [a travaillé] à l'école.", 'Sie [hat gearbeitet] in der Schule.', 'هي [عملت] في المدرسة.'),
    _g('We [worked] last week.', 'Nosotros [trabajamos] la semana pasada.', 'Nous [avons travaillé] la semaine dernière.', 'Wir [haben gearbeitet] letzte Woche.', 'نحن [عملنا] الأسبوع الماضي.'),
    _g('They [worked] together.', 'Ellos [trabajaron] juntos.', 'Ils [ont travaillé] ensemble.', 'Sie [haben gearbeitet] zusammen.', 'هم [عملوا] معًا.'),
  ]),
];
