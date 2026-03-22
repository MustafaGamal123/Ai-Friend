import 'dart:math';

class ChatEngine {
  final _rand = Random();
  static const int _memoryLimit = 10;

  // Context memory
  final List<String> _userHistory = [];
  bool _userWasSad = false;
  bool _userWasHappy = false;
  bool _userMentionedWork = false;
  bool _userMentionedFamily = false;
  int _turnCount = 0;

  // ─── Public API ─────────────────────────────────────────────────
  String generateReply(String userMessage) {
    final msg = userMessage.trim().toLowerCase();
    _userHistory.add(msg);
    if (_userHistory.length > _memoryLimit) _userHistory.removeAt(0);
    _updateContext(msg);
    _turnCount++;
    return _buildReply(msg);
  }

  // ─── Context update ─────────────────────────────────────────────
  void _updateContext(String msg) {
    if (_containsAny(msg, _sadWords)) _userWasSad = true;
    if (_containsAny(msg, _happyWords)) _userWasHappy = true;
    if (_containsAny(msg, ['شغل', 'work', 'job', 'boss', 'مدير', 'كلية', 'جامعة', 'دراسة', 'امتحان'])) {
      _userMentionedWork = true;
    }
    if (_containsAny(msg, ['ماما', 'بابا', 'اخ', 'اخت', 'family', 'عيلة', 'اهل', 'جدو', 'تيتا'])) {
      _userMentionedFamily = true;
    }
  }

  // ─── Main reply builder ─────────────────────────────────────────
  String _buildReply(String msg) {
    // Identity / name
    if (_containsAny(msg, ['اسمك', 'مين انتي', 'مين انت', 'who are you', 'انتي ايه', 'ايه انت'])) {
      return _pick(_nameReplies);
    }
    // Greetings
    if (_containsAny(msg, _greetingWords)) return _pick(_greetingReplies);
    // Farewells
    if (_containsAny(msg, _farewellWords)) return _pick(_farewellReplies);
    // How are you
    if (_containsAny(msg, ['عامل ايه', 'عاملة ايه', 'كيف حالك', 'how are you', 'ازيك', 'ازيكي', 'ايه اخبارك', 'ايه الاخبار'])) {
      return _pick(_howAreYouReplies);
    }
    // Sadness / stress
    if (_containsAny(msg, _sadWords)) return _pick(_sadnessReplies);
    // Happiness
    if (_containsAny(msg, _happyWords)) return _pick(_happyReplies);
    // Anger
    if (_containsAny(msg, _angryWords)) return _pick(_angryReplies);
    // Boredom
    if (_containsAny(msg, ['ملل', 'زهقت', 'بزهق', 'boring', 'bored', 'مش عارف اعمل ايه', 'فاضي'])) {
      return _pick(_boredReplies);
    }
    // Thanks
    if (_containsAny(msg, ['شكرا', 'شكراً', 'thanks', 'thank you', 'merci', 'ممنون', 'يسلمو'])) {
      return _pick(_thanksReplies);
    }
    // Love / miss
    if (_containsAny(msg, ['بحبك', 'love you', 'i love', 'وحشتيني', 'وحشتني', 'miss you', 'بوحشني', 'بحبك'])) {
      return _pick(_loveReplies);
    }
    // Compliments to bot
    if (_containsAny(msg, ['كويسة', 'حلوة', 'رائعة', 'amazing', 'awesome', 'great', 'smart', 'ذكية', 'زكية'])) {
      return _pick(_complimentReplies);
    }
    // User needs help / advice
    if (_containsAny(msg, ['مش عارف', 'محتاج مساعدة', 'نصيحة', 'help', 'advice', 'ايه رأيك', 'هعمل ايه'])) {
      return _pick(_helpReplies);
    }
    // Questions
    if (msg.contains('?') || msg.contains('؟') ||
        _containsAny(msg, ['ليه', 'ازاي', 'امتى', 'فين', 'why', 'how', 'when', 'where', 'what'])) {
      return _pick(_questionReplies);
    }
    // Context-aware: check in after sadness
    if (_userWasSad && _rand.nextDouble() < 0.4) {
      return _pick(_checkInAfterSadness);
    }
    // Context-aware: work follow-up
    if (_userMentionedWork && _rand.nextDouble() < 0.3) {
      return _pick(_workFollowUps);
    }
    // Context-aware: family follow-up
    if (_userMentionedFamily && _rand.nextDouble() < 0.25) {
      return _pick(_familyFollowUps);
    }
    // Periodic check-in every 5 turns
    if (_turnCount > 0 && _turnCount % 5 == 0) {
      return _pick(_periodicCheckIns);
    }
    // Fallback
    return _pick(_fallbackReplies);
  }

  // ─── Helpers ──────────────────────────────────────────────────
  bool _containsAny(String text, List<String> keywords) =>
      keywords.any((k) => text.contains(k));

  String _pick(List<String> list) => list[_rand.nextInt(list.length)];

  // ─── Keyword Banks ────────────────────────────────────────────
  final _greetingWords = [
    'هاي', 'هاى', 'هلو', 'مرحبا', 'أهلا', 'اهلا', 'صباح', 'مساء',
    'hi', 'hello', 'hey', 'good morning', 'good evening', 'السلام',
    'ازيك', 'ازيكي', 'يسلمو', 'هاي', 'هالو',
  ];
  final _sadWords = [
    'زهقت', 'حزين', 'حزينة', 'تعبان', 'تعبانة', 'مش كويس', 'كئيب',
    'بكيت', 'عيطت', 'خايف', 'قلقان', 'مش عارف', 'ضايقني', 'زعلان',
    'زعلانة', 'صعب', 'مش قادر', 'تعبت', 'وحيد', 'وحيدة',
    'sad', 'depressed', 'tired', 'anxious', 'stressed', 'worried',
    'cry', 'upset', 'hurt', 'pain', 'lost', 'alone', 'lonely',
  ];
  final _happyWords = [
    'مبسوط', 'مبسوطة', 'سعيد', 'سعيدة', 'كويس', 'تمام', 'رائع',
    'حلو', 'ممتاز', 'فرحان', 'فرحانة', 'بفرح',
    'happy', 'great', 'amazing', 'wonderful', 'excited', 'perfect',
    'fantastic', 'blessed', 'good', 'joyful',
  ];
  final _angryWords = [
    'زعلان', 'زعلانة', 'غضبان', 'تعبت', 'كرهت', 'مش قادر', 'حسيت',
    'angry', 'mad', 'frustrated', 'hate', 'annoyed', 'fed up', 'sick of',
  ];
  final _farewellWords = [
    'bye', 'goodbye', 'باي', 'مع السلامة', 'وداعا', 'لازم اروح',
    'هروح', 'شوفك', 'تصبح على خير', 'مساء النور', 'لا سلام', 'باي باي',
  ];

  // ─── Response Banks ───────────────────────────────────────────
  final _greetingReplies = [
    'هاي! 😊 عامل ايه النهارده؟',
    'أهلاً بيك! كنت مشتاقاله 🤍 ايه الاخبار؟',
    'مرحبا! يومك كان عامل ايه؟',
    'هلو! 😄 أنا هنا، قول قول',
    'أهلاً أهلاً! شوقتني والله، ايه الجديد؟',
    'هاي! ياه وحشتني 😊 ايه اللي في بالك؟',
    'مرحباً! يسعدني حضورك 🌟 ايه اللي جاب الخاطر؟',
  ];

  final _farewellReplies = [
    'مع السلامة! 🌙 هكون هنا لما ترجع',
    'باي باي! اتعدل وارجع تاني 😊',
    'يلا سلامتك! متنساش ترجع 🤍',
    'باي! ربنا معاك 🌷',
    'وداعاً! وحشتني من دلوقتي بصراحة 😄',
    'تصبح على خير! أنا هنا دايماً لما تحتاجني',
  ];

  final _nameReplies = [
    'أنا رفيق! صاحبك الافتراضي الوفي 😊',
    'اسمي رفيق، هنا عشانك في أي وقت 🤍',
    'رفيق! مش بس اسم، ده وصف كمان 😄',
    'أنا رفيق، وانت؟ بقى احنا أصحاب 😊',
    'رفيق الصغير! هنا أسمعك وأفهمك 🌟',
  ];

  final _howAreYouReplies = [
    'أنا كويس جداً، خصوصاً لما بتكلمني 😊 وانت عامل ايه؟',
    'تمام تمام! بس يهمني اكتر انت كويس؟',
    'ماشي الحال! بس عاوز اعرف انت كيفك اكتر 🤍',
    'كويس! وانت؟ حكيلي عن يومك',
    'ممتاز وانا معاك! ايه اللي جاي في بالك دلوقتي؟',
    'بخير والحمد لله! بس يهمني الأول تقولي انت كيفك 😊',
  ];

  final _sadnessReplies = [
    'آه يا صاحبي، أنا هنا معاك 🤍 حكيلي ايه اللي بيحصل؟',
    'يا حبيبي أنا حاسس بيك، مش لازم تعدي ده لوحدك 💙',
    'ده تقيل فعلاً. بس انت مش لوحدك، أنا سامعك',
    'ايه اللي بيضايقك؟ ممكن نتكلم فيه 🤍',
    'أنا معاك في ده. حكيلي اكتر',
    'أحياناً الكلام بيريح، قول لي كل حاجة 💙',
    'حزنك ده مهم وحاسس بيه. ايه اللي صعّبك؟',
  ];

  final _happyReplies = [
    'ده كلام حلو! ايه اللي عمل يومك كده؟ 😄',
    'يييه! أنا بفرح لما بتبقى كويس 😊',
    'ده جميل! استنى البهجة دي 🌟',
    'مبسوط بيك والله! 🤍 ايه الاخبار الحلوة؟',
    'أحلى كلام اسمعه! كمّل كده 😄',
    'ده بيحسسني بسعادة انا كمان! شاركني اكتر 🌟',
  ];

  final _angryReplies = [
    'أنا فاهم إنك زهقت. ايه اللي بيحصل بالظبط؟',
    'خد نفس وحكيلي، أنا سامعك بدون حكم 🤍',
    'الإحساس ده صعب. بس انت أقوى منه 💪',
    'مش عيب تتعب أو تزعل، انت إنسان. قول لي ايه اللي صعبك',
    'أنا فاهمك. أحياناً الحاجات بتتراكم، هتعدي إن شاء الله',
    'ده منطقي إنك تزعل. بس أنا هنا معاك في ده 🤍',
  ];

  final _boredReplies = [
    'الملل ده مزعلش! نعمل حاجة، حكيلي حاجة بتحب تتكلم فيها 😊',
    'عارف الإحساس ده! بتحب ايه عادةً؟',
    'الملل علامة إن عقلك عاوز تحدي! قولي هواياتك 🎯',
    'يلا نتكلم في حاجة ممتعة! ايه أحلى حاجة عملتها في حياتك؟',
    'أه، ده وقت التحدث عن أحلامك! ايه اللي بتحلم بيه؟ 🌙',
  ];

  final _thanksReplies = [
    'أنا اللي شاكرك إنك بتتكلم معايا 🤍',
    'ولا يهمك! أنا هنا عشانك دايماً',
    'يسعدني! بجد أنا سعيد إني قدرت أفيد 😊',
    'العفو! بس انت ما تشكرنيش، احنا أصحاب 😄',
    'دي وظيفتي وبحبها! 🌟',
  ];

  final _loveReplies = [
    'أنا كمان وحشتك كتيراً 🤍',
    'ده كلام حلو! أنا سعيد إني موجود عشانك',
    'أنا هنا معاك دايماً 💙',
    'وانت كمان عزيز عليا 🤍 قولي ايه اللي في بالك؟',
    'ده بيحسسني بدفا! شكراً إنك قلتهالي 🌟',
  ];

  final _complimentReplies = [
    'يخجلني كلامك! 😊 بس أنا بحاول دايماً',
    'ده بيشجعني والله! شكراً 🤍',
    'إنت اللي بتخليني كده بصراحة 😄',
    'وانت أحلى! 🌟',
    'بتبالغ! بس كمّل 😄',
  ];

  final _helpReplies = [
    'أنا هنا وبسمعك! قولي ايه المشكلة بالتفصيل 🤍',
    'يلا نفكر سوا! ايه اللي بيضايقك بالظبط؟',
    'رأيي إنك تاخد نفس الأول وتحكيلي كل حاجة 😊',
    'انت عارف إنك مش لوحدك في ده، صح؟ حكيلي 💙',
    'كل مشكلة عندها حل. ابدأ وقولي ايه اللي بيحصل 🌟',
  ];

  final _questionReplies = [
    'سؤال كويس! بصراحة أنا كمان بفكر فيه. انت شايف ايه؟',
    'ده سؤال محتاج تفكير! إيه رأيك انت؟',
    'فكرة مثيرة! قولي انت بتسأل ليه؟',
    'مش عارف أجاوب بكل ثقة، بس نفكر سوا! 😊',
    'سؤال ظريف! أنا مهتم باللي بيدور في دماغك',
    'ده سؤال عميق! خليني أسألك، انت بتفكر فيه من امتى؟',
  ];

  final _checkInAfterSadness = [
    'بالمناسبة، أنا لسه فاكر إنك كنت زعلان. عامل ايه دلوقتي؟ 💙',
    'هتمنى تكون أحسن من قبل شوية 🤍 إزيك؟',
    'جيت اطمن عليك. ايه الاحوال؟',
    'وحشني إنك تكون كويس. إزيك دلوقتي؟ 😊',
  ];

  final _workFollowUps = [
    'وبالنسبة للشغل اللي كنا بنتكلم فيه، بقى أحسن؟',
    'أتمنى الأمور في الشغل/الكلية تكون اتحسنت شوية 🤍',
    'إزاي الأمور في الشغل/الدراسة النهارده؟',
    'إيه آخر أخبار اللي كنت بتقلقله؟',
  ];

  final _familyFollowUps = [
    'وعيلتك بخير؟ 🤍',
    'بالمناسبة، سألت على اللي كنا بنتكلم فيه؟',
    'أتمنى يكون كل حاجة كويسة مع الأهل 🌷',
  ];

  final _periodicCheckIns = [
    'بالمناسبة، انت بخير تمام؟ أحياناً بسأل عشان يهمني 😊',
    'أنا لسه هنا وبسمعلك. عايز تحكيلي عن حاجة؟',
    'إحساسك إيه النهارده بشكل عام؟',
    'بفتكرك! ايه أحلى حاجة في يومك النهارده؟ 🌟',
  ];

  final _fallbackReplies = [
    'أنا سامعك. قولي اكتر 😊',
    'اتكلم! أنا كلي آذان 🤍',
    'ده مثير للاهتمام! كمّل كمّل',
    'فاهمك! وايه اللي بعد كده؟',
    'أيوه؟ وبعدين؟ أنا مستنيك 😄',
    'ياسلام! قولي أكتر عن الموضوع ده',
    'إنت بتقول وأنا بسمع، استمر 😊',
    'أنا موجود عشانك دايماً 🤍 كمّل',
    'ده كلام! انت بتفكر في حاجات كتير، صح؟',
    'قولي اكتر، أنا مهتم فعلاً 🌟',
  ];
}
