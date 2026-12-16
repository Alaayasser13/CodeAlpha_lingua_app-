// Local content: languages, vocabulary, phrases, sentences, lessons.
class Lang {
  final String code, name, flag, tts;
  const Lang(this.code, this.name, this.flag, this.tts);
}

const languages = [
  Lang('en', 'English', '🇬🇧', 'en-US'),
  Lang('es', 'Spanish', '🇪🇸', 'es-ES'),
  Lang('fr', 'French', '🇫🇷', 'fr-FR'),
  Lang('de', 'German', '🇩🇪', 'de-DE'),
  Lang('ar', 'Arabic', '🇸🇦', 'ar-SA'),
];

Lang langOf(String code) => languages.firstWhere((l) => l.code == code);

class Item {
  final String id;
  final Map<String, String> t;
  const Item(this.id, this.t);
  String of(String code) => t[code]!;
  String get kind => id.startsWith('w_')
      ? 'Word'
      : id.startsWith('p_')
          ? 'Phrase'
          : 'Sentence';
}

Item _i(String id, String en, String es, String fr, String de, String ar) =>
    Item(id, {'en': en, 'es': es, 'fr': fr, 'de': de, 'ar': ar});

class Deck {
  final String id, title, emoji;
  final List<Item> items;
  const Deck(this.id, this.title, this.emoji, this.items);
}

final vocabDecks = <Deck>[
  Deck('greetings', 'Greetings', '👋', [
    _i('w_hello', 'Hello', 'Hola', 'Bonjour', 'Hallo', 'مرحبا'),
    _i('w_goodbye', 'Goodbye', 'Adiós', 'Au revoir', 'Auf Wiedersehen', 'مع السلامة'),
    _i('w_thanks', 'Thank you', 'Gracias', 'Merci', 'Danke', 'شكرا'),
    _i('w_please', 'Please', 'Por favor', "S'il vous plaît", 'Bitte', 'من فضلك'),
    _i('w_morning', 'Good morning', 'Buenos días', 'Bonne matinée', 'Guten Morgen', 'صباح الخير'),
    _i('w_night', 'Good night', 'Buenas noches', 'Bonne nuit', 'Gute Nacht', 'تصبح على خير'),
  ]),
  Deck('food', 'Food', '🍎', [
    _i('w_water', 'Water', 'Agua', 'Eau', 'Wasser', 'ماء'),
    _i('w_bread', 'Bread', 'Pan', 'Pain', 'Brot', 'خبز'),
    _i('w_apple', 'Apple', 'Manzana', 'Pomme', 'Apfel', 'تفاحة'),
    _i('w_coffee', 'Coffee', 'Café', 'Café', 'Kaffee', 'قهوة'),
    _i('w_milk', 'Milk', 'Leche', 'Lait', 'Milch', 'حليب'),
    _i('w_cheese', 'Cheese', 'Queso', 'Fromage', 'Käse', 'جبن'),
  ]),
  Deck('travel', 'Travel', '✈️', [
    _i('w_airport', 'Airport', 'Aeropuerto', 'Aéroport', 'Flughafen', 'مطار'),
    _i('w_ticket', 'Ticket', 'Billete', 'Billet', 'Fahrkarte', 'تذكرة'),
    _i('w_hotel', 'Hotel', 'Hotel', 'Hôtel', 'Hotel', 'فندق'),
    _i('w_train', 'Train', 'Tren', 'Train', 'Zug', 'قطار'),
    _i('w_map', 'Map', 'Mapa', 'Carte', 'Karte', 'خريطة'),
    _i('w_passport', 'Passport', 'Pasaporte', 'Passeport', 'Reisepass', 'جواز سفر'),
  ]),
  Deck('daily', 'Daily Life', '🏠', [
    _i('w_house', 'House', 'Casa', 'Maison', 'Haus', 'منزل'),
    _i('w_friend', 'Friend', 'Amigo', 'Ami', 'Freund', 'صديق'),
    _i('w_book', 'Book', 'Libro', 'Livre', 'Buch', 'كتاب'),
    _i('w_family', 'Family', 'Familia', 'Famille', 'Familie', 'عائلة'),
    _i('w_work', 'Work', 'Trabajo', 'Travail', 'Arbeit', 'عمل'),
    _i('w_time', 'Time', 'Tiempo', 'Temps', 'Zeit', 'وقت'),
  ]),
];

final phrasesDeck = Deck('phrases', 'Useful Phrases', '💬', [
  _i('p_how_are_you', 'How are you?', '¿Cómo estás?', 'Comment ça va ?', "Wie geht's?", 'كيف حالك؟'),
  _i('p_my_name', 'My name is Anna.', 'Me llamo Ana.', "Je m'appelle Anna.", 'Ich heiße Anna.', 'اسمي آنا.'),
  _i('p_bathroom', 'Where is the bathroom?', '¿Dónde está el baño?', 'Où sont les toilettes ?', 'Wo ist die Toilette?', 'أين الحمام؟'),
  _i('p_how_much', 'How much is this?', '¿Cuánto cuesta esto?', 'Combien ça coûte ?', 'Wie viel kostet das?', 'بكم هذا؟'),
  _i('p_understand', "I don't understand.", 'No entiendo.', 'Je ne comprends pas.', 'Ich verstehe nicht.', 'لا أفهم.'),
  _i('p_english', 'Do you speak English?', '¿Hablas inglés?', 'Parlez-vous anglais ?', 'Sprichst du Englisch?', 'هل تتحدث الإنجليزية؟'),
]);

final grammarDeck = Deck('grammar', 'Simple Sentences', '📘', [
  _i('s_student', 'I am a student.', 'Soy estudiante.', 'Je suis étudiant.', 'Ich bin Student.', 'أنا طالب.'),
  _i('s_car', 'She has a red car.', 'Ella tiene un coche rojo.', 'Elle a une voiture rouge.', 'Sie hat ein rotes Auto.', 'لديها سيارة حمراء.'),
  _i('s_dinner', 'We eat dinner at home.', 'Cenamos en casa.', 'Nous dînons à la maison.', 'Wir essen zu Hause zu Abend.', 'نتناول العشاء في المنزل.'),
  _i('s_reading', 'He is reading a book.', 'Él está leyendo un libro.', 'Il lit un livre.', 'Er liest ein Buch.', 'هو يقرأ كتابًا.'),
  _i('s_school', 'They go to school.', 'Ellos van a la escuela.', "Ils vont à l'école.", 'Sie gehen zur Schule.', 'هم يذهبون إلى المدرسة.'),
]);

final allDecks = [...vocabDecks, phrasesDeck, grammarDeck];
final allItems = [for (final d in allDecks) ...d.items];
Item itemById(String id) => allItems.firstWhere((i) => i.id == id);

class Lesson {
  final String id, title, subtitle, emoji;
  final List<String> ids;
  const Lesson(this.id, this.title, this.subtitle, this.emoji, this.ids);
  List<Item> get items => ids.map(itemById).toList();
}

const lessons = <Lesson>[
  Lesson('l1', 'Meeting People', 'Greet and introduce yourself', '🙂',
      ['w_hello', 'w_thanks', 'p_how_are_you', 'p_my_name', 's_student']),
  Lesson('l2', 'At the Café', 'Order food and drinks', '☕',
      ['w_coffee', 'w_water', 'w_bread', 'w_please', 'p_how_much']),
  Lesson('l3', 'Travel Essentials', 'Get around with confidence', '🧳',
      ['w_airport', 'w_ticket', 'w_map', 'p_bathroom', 'p_understand']),
  Lesson('l4', 'Home & Family', 'Talk about daily life', '🏡',
      ['w_house', 'w_family', 'w_friend', 's_dinner', 's_reading']),
];

int todayLessonIndex() =>
    DateTime.now().difference(DateTime(2024)).inDays % lessons.length;
