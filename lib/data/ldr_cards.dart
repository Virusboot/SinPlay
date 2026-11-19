import '../models/models.dart';

class _R {
  const _R(this.text, [this.tags = const <String>[], this.seconds]);
  final String text;
  final List<String> tags;
  final int? seconds;
}

List<GameCard> _build(Realm realm, Level level, List<_R> raws) {
  return <GameCard>[
    for (var i = 0; i < raws.length; i++)
      GameCard(
        id: 'ldr-${realm.name}-${level.name}-$i',
        realm: realm,
        level: level,
        text: raws[i].text,
        tags: raws[i].tags,
        seconds: raws[i].seconds,
      ),
  ];
}

/// Cards for partners who are apart. Nothing needs physical touch: everything
/// works over a video call, voice note, text or selfie. Suggestive, never graphic.
final List<GameCard> kLdrCards = <GameCard>[
  // ───────────── TRUTH ─────────────
  ..._build(Realm.truth, Level.sweet, const <_R>[
    _R("{partner} se door rehke tumhe sabse zyada kis pal mein unki kami khalti hai?"),
    _R("Hamari kaun si call ya chat tumhe aaj bhi yaad hai? Kyun?"),
    _R("Jab hum mile, to sabse pehle kya karoge? Poora plan batao."),
    _R("{partner} ki awaaz mein aisa kya hai jo tumhe sukoon deta hai?"),
    _R("Is doori ne tumhe humare bare mein kya sikhaya?"),
    _R("Agar kal ek din ke liye teleport ho sakte, to {partner} ke saath kya karte?"),
  ]),
  ..._build(Realm.truth, Level.flirty, const <_R>[
    _R("{partner} ki kaun si photo tum chupke se baar baar dekhte ho?"),
    _R("Raat ko akele mein {partner} ke baare mein sabse zyada kya sochte ho?"),
    _R("{partner} ke kaun se message ne tumhe sabse zyada blush karaya?"),
    _R("Video call par {partner} ko dekhte hue dil mein kya aata hai? Seedha batao."),
    _R("Mulaqat ke baad pehla kiss kahan aur kaise hoga? Describe karo.", <String>[CardTags.fantasy]),
    _R("{partner} ki kaun si adaa screen ke us paar se bhi tumhe deewana kar deti hai?"),
  ]),
  ..._build(Realm.truth, Level.spicy, const <_R>[
    _R("Wo kaun si raat thi jab call khatam hone ke baad bhi tumhara dil tez dhadak raha tha?", <String>[CardTags.fantasy]),
    _R("Mulaqat ki pehli raat ka tumhara kalpana wala scene kya hai? Utna batao jitna comfortable ho.", <String>[CardTags.fantasy]),
    _R("{partner} ke baare mein tumhara sabse bold khayal kya raha hai jo tumne abhi tak bola nahi?", <String>[CardTags.fantasy]),
    _R("Kaunsa gaana tumhe {partner} ki yaad dilata hai aur kyun, itna charged?", <String>[CardTags.fantasy]),
    _R("{partner} ko door se tease karne ka tumhara favourite tareeka kya hai?"),
  ]),
  ..._build(Realm.truth, Level.forbidden, const <_R>[
    _R("Agar aaj raat hum saath hote to tum kya chahte? Apni comfort ke andar, bolo.", <String>[CardTags.fantasy]),
    _R("{partner} ki kaunsi baat sunke tum sabse zyada pighal jaate ho?", <String>[CardTags.fantasy, CardTags.voice]),
    _R("Tumhari sabse wild fantasy kya hai jo tum {partner} ke saath jeena chahte ho?", <String>[CardTags.fantasy]),
    _R("Mulaqat ke pehle 10 minute mein tum kya karna chahoge, sach sach.", <String>[CardTags.fantasy]),
  ]),

  // ───────────── DARE ─────────────
  ..._build(Realm.dare, Level.sweet, const <_R>[
    _R("{partner} ko ek pyaara sa 20 second ka voice note bhejo, sirf 'good night' mat bolna.", <String>[CardTags.voice], 20),
    _R("Ek selfie bhejo jisme tumhari sabse pyaari smile ho.", <String>[CardTags.photo]),
    _R("{partner} ke liye 1 minute ka gaana gungunao.", <String>[CardTags.voice], 60),
    _R("Call par 30 second bina bole sirf aankhon se pyaar jatao.", <String>[], 30),
    _R("Apne haath se dil banao aur camera ke saamne {partner} ko dikhao.", <String>[CardTags.photo]),
  ]),
  ..._build(Realm.dare, Level.flirty, const <_R>[
    _R("Camera ki taraf flying kiss bhejo, aur {partner} ke jawab ka wait karo.", <String>[CardTags.photo]),
    _R("{partner} ke naam ko slowly aur pyaar se 3 baar bolo, jaise pehli baar.", <String>[CardTags.voice, CardTags.whisper]),
    _R("Apni sabse achhi nazar wali selfie bhejo, jisme aankhon mein sharaarat ho.", <String>[CardTags.photo]),
    _R("1 minute ka slow dance call par karo. {partner} sirf dekhega.", <String>[CardTags.dance], 60),
    _R("{partner} ko ek voice note bhejo jisme batao ki aaj tumne unhe kitni baar yaad kiya.", <String>[CardTags.voice]),
    _R("Ek flirty line likho aur {partner} ko padh ke sunao.", <String>[CardTags.voice]),
  ]),
  ..._build(Realm.dare, Level.spicy, const <_R>[
    _R("Dheemi awaaz mein {partner} ko 3 baatein batao jo tumhe unke baare mein behad pasand hain.", <String>[CardTags.whisper, CardTags.voice]),
    _R("Lights dim karo, camera par apna sabse sensual dance 1 minute ke liye karo.", <String>[CardTags.dance], 60),
    _R("{partner} ko ek ankahi baat voice note mein phusphusao.", <String>[CardTags.whisper, CardTags.voice]),
    _R("Apni ek classy, mood banane wali photo bhejo (kapde pehne hue, sab kuch tasteful).", <String>[CardTags.photo]),
    _R("Aankhein band karke {partner} se kehlwao ki wo tumhe kya karte hue imagine karte hain. Sirf awaaz se.", <String>[CardTags.roleplay, CardTags.voice]),
  ]),
  ..._build(Realm.dare, Level.forbidden, const <_R>[
    _R("{partner} ko 2 minute ki aisi awaaz mein baat karo jaise wo tumhare kaan ke paas ho.", <String>[CardTags.whisper, CardTags.voice], 120),
    _R("Aankhein band karo aur {partner} ko hukum do ki wo tumhe kya sunaye. Sirf awaaz se tease.", <String>[CardTags.roleplay, CardTags.voice, CardTags.blindfold]),
    _R("Camera ke saamne apne aap ko aisa dikhao jaise tumne {partner} ko abhi bulaya ho. Tasteful, no nudity.", <String>[CardTags.roleplay]),
    _R("{partner} ko ek lamba voice note bhejo jisme batao ki mulaqat par tum unhe kaise welcome karoge.", <String>[CardTags.voice, CardTags.fantasy]),
  ]),

  // ───────────── CURSE ─────────────
  ..._build(Realm.curse, Level.sweet, const <_R>[
    _R("Agle 3 turns tak har baat ke baad 'meri jaan' lagana padega."),
    _R("Agle 2 turns tak sirf shayari ya filmi dialogues mein baat karo."),
    _R("Agle 3 turns tak {partner} ki har tareef par muskurana zaroori hai."),
    _R("Agle 2 turns tak call par camera se aankh nahi hata sakte."),
  ]),
  ..._build(Realm.curse, Level.flirty, const <_R>[
    _R("Agle 3 turns tak {partner} ko 'My Lord' ya 'My Lady' bolkar bulao.", <String>[CardTags.roleplay]),
    _R("Agle 2 turns tak sirf phusphusa kar bol sakte ho.", <String>[CardTags.whisper, CardTags.voice]),
    _R("Agle 3 turns tak har jawab se pehle ek flying kiss.", <String>[CardTags.photo]),
    _R("Agle 2 turns tak tum {partner} ke knight ho: unki har chhoti baat maanni hai.", <String>[CardTags.roleplay]),
  ]),
  ..._build(Realm.curse, Level.spicy, const <_R>[
    _R("Agle 5 minute tak jo {partner} kahe, apni limit ke andar wo karna hai (sirf call par).", <String>[CardTags.roleplay]),
    _R("Agle 3 turns tak har baat dheemi aur sharaarat bhari awaaz mein.", <String>[CardTags.whisper, CardTags.voice]),
    _R("Agle 3 turns tak tum sirf 'haan' ya 'na' bol sakte ho, baaki sab aankhon se.", <String>[]),
  ]),
  ..._build(Realm.curse, Level.forbidden, const <_R>[
    _R("Agle 5 minute tak {partner} tumhara 'Master/Mistress' hai. Har consensual hukum limits ke andar maanna hai.", <String>[CardTags.roleplay]),
    _R("Agle 3 turns tak aankhein band, sirf {partner} ki awaaz sunni hai.", <String>[CardTags.blindfold, CardTags.voice]),
    _R("Agle 3 turns tak tum {partner} ko ek khaas pyaar bhare laqab se bulaoge.", <String>[CardTags.roleplay]),
  ]),

  // ───────────── TEMPTATION ─────────────
  ..._build(Realm.temptation, Level.sweet, const <_R>[
    _R("{partner} ke liye ek chhota sa pyaar bhara message likho aur padh ke sunao.", <String>[CardTags.voice]),
    _R("Apni pasand ka ek gaana play karo aur kaho ki ye {partner} ke liye hai."),
    _R("{partner} ko wada do ki mulaqat par tum unke liye kya special banaoge."),
  ]),
  ..._build(Realm.temptation, Level.flirty, const <_R>[
    _R("Camera ke saamne apne hothon ko ungli se chhoote hue 10 second {partner} ko tease karo.", <String>[CardTags.photo], 10),
    _R("{partner} ke baare mein ek line bolo jo unhe sharma de.", <String>[CardTags.voice]),
    _R("Aankhon se hi ek flirty ishaara karo. {partner} guess kare ki matlab kya tha."),
  ]),
  ..._build(Realm.temptation, Level.spicy, const <_R>[
    _R("Apne kaan ke paas phone rakh ke {partner} se kaho ki wo tumhe ek raaz phusphusaye.", <String>[CardTags.whisper, CardTags.voice]),
    _R("Slowly muskurao, ek bhauh uthao, aur {partner} ko 10 second tak ghoor ke dekho.", <String>[], 10),
    _R("{partner} ko batao ki mulaqat par tum unke saath sabse pehle kya mehsoos karna chahte ho.", <String>[CardTags.fantasy, CardTags.voice]),
  ]),
  ..._build(Realm.temptation, Level.forbidden, const <_R>[
    _R("Lights dim, awaaz dheemi: {partner} ko batao ki unki yaad tumhe raat ko kaise tadpati hai.", <String>[CardTags.whisper, CardTags.voice, CardTags.fantasy]),
    _R("2 minute tak sirf aankhon aur saans se {partner} ko tease karo. Koi baat nahi.", <String>[], 120),
    _R("{partner} se kaho ki wo apni sabse kamzor jagah batayein, jahan unhe sabse zyada pyaar chahiye. Tum sirf sunoge.", <String>[CardTags.fantasy, CardTags.voice]),
  ]),

  // ───────────── WILD ─────────────
  ..._build(Realm.wild, Level.sweet, const <_R>[
    _R("Dono apne-apne screen par ek hi samay par 3 shabd bolo jo doosre ke baare mein sabse pehle yaad aaye."),
    _R("Ek chhota dark-fantasy scene 1 minute ke liye act karo, jaise vampire aur witch ki pehli mulaqat.", <String>[CardTags.roleplay], 60),
    _R("Dono apni ek-ek guilty pleasure batao."),
  ]),
  ..._build(Realm.wild, Level.flirty, const <_R>[
    _R("Dono 1 minute tak sirf aankhon se ek dusre ko love letter do.", <String>[], 60),
    _R("{partner} ke liye ek nickname banao jo sirf tum dono ke beech rahega."),
    _R("Bina bole batao ki tum abhi kya soch rahe ho. {partner} guess kare."),
  ]),
  ..._build(Realm.wild, Level.spicy, const <_R>[
    _R("Ek chhota roleplay: tum ek vampire ho jo {partner} ke saamne call par aaya hai. 2 minute ka scene.", <String>[CardTags.roleplay], 120),
    _R("Dono ek hi samay par ek dusre ko 'meri sabse badi chaahat' bolo (ya phusphusao).", <String>[CardTags.whisper, CardTags.voice, CardTags.fantasy]),
    _R("Dono ek dusre ko 3 secret batao jo sirf tumhe pata hain."),
  ]),
  ..._build(Realm.wild, Level.forbidden, const <_R>[
    _R("Dono sahmati se ek rule chuno jo agle 5 minute ke liye lagu hoga, jaise sirf whisper ya aankhein band.", <String>[CardTags.roleplay], 300),
    _R("{partner} ko apni kalpana ka 2 minute ka scene sunao, jisme dono ho aur sab kuch consensual ho.", <String>[CardTags.fantasy, CardTags.roleplay, CardTags.voice], 120),
    _R("Dono ek dusre ko 1 minute tak sirf awaaz se tease karo, camera band.", <String>[CardTags.voice], 60),
  ]),

  // ───────────── MERCY ─────────────
  ..._build(Realm.mercy, Level.sweet, const <_R>[
    _R("Mercy: {partner} ko batao ki aaj tumne unke baare mein kya accha socha."),
    _R("Mercy: dono 1 minute shant hokar sirf ek dusre ko dekho aur muskurao.", <String>[], 60),
    _R("Mercy: {partner} ke liye ek chhoti si tareef bolo."),
    _R("Mercy: paani ya chai ka break lo, phir aage badho."),
    _R("Mercy: {partner} ko batao ki unke saath tumhe sabse zyada safe kab laga."),
  ]),
  ..._build(Realm.mercy, Level.flirty, const <_R>[
    _R("Mercy: {partner} ko ek pyaara sa flying kiss bhejo aur Soul Token wapas lo.", <String>[CardTags.photo]),
    _R("Mercy: {partner} ke liye ek chhoti, pyaari line phusphusao.", <String>[CardTags.whisper, CardTags.voice]),
    _R("Mercy: apni pasand ka ek romantic gaana dono saath suno aur 30 second chup raho.", <String>[], 30),
  ]),
];
