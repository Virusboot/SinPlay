import '../models/models.dart';
import 'couple_deck_data.dart';

/// Compact raw card used only to keep the data below readable.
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
        id: '${realm.name}-${level.name}-$i',
        realm: realm,
        level: level,
        text: raws[i].text,
        tags: raws[i].tags,
        seconds: raws[i].seconds,
      ),
  ];
}

/// Built-in cards. Sensual and suggestive, never graphic.
/// `{partner}` is replaced by the other player's name.
final List<GameCard> kBuiltInCards = <GameCard>[
  // ───────────────────────── 200 CURATED 2-PLAYER COUPLE DECK ─────────────────────────
  ...kCoupleDeck.map((c) => c.toGameCard()),
  // ───────────────────────── TRUTH ─────────────────────────
  ..._build(Realm.truth, Level.sweet, const <_R>[
    _R("{partner} ki wo kaun si baat hai jo tumhe pehli mulaqat mein hi pasand aayi thi?"),
    _R("Hamari saath ki sabse pyaari yaad kaun si hai? Poori kahani sunao."),
    _R("{partner} ke saath tum kahan sabse zyada sukoon mehsoos karte ho, aur kyun?"),
    _R("Wo kaun sa pal tha jab tumhe laga ki haan, yahi mera insaan hai?"),
    _R("{partner} ki ek aadat batao jo tumhe chupke se bahut pyaari lagti hai."),
    _R("Agar ek poora din bina kisi kaam ke {partner} ke saath mile, to kya karoge?"),
  ]),
  ..._build(Realm.truth, Level.flirty, const <_R>[
    _R("{partner} ko pehli baar dekh kar tumhare dimaag mein sabse pehle kya aaya tha? Imaandari se."),
    _R("{partner} ki kaun si adaa tumhe sabse zyada deewana banati hai?"),
    _R("Kab tumne {partner} ko chupke se dekha aur khud muskura diye?"),
    _R("Hamari pehli kiss ke baare mein tumhe sabse zyada kya yaad hai?", <String>[CardTags.kiss]),
    _R("{partner} ka kaun sa look tumhare dil ki dhadkan badha deta hai?"),
    _R("Aisi kaun si baat hai jo tum {partner} se bolna chahte ho par sharm se bol nahi paate?"),
  ]),
  ..._build(Realm.truth, Level.spicy, const <_R>[
    _R("Hamare beech ka kaun sa pal sabse zyada charged tha, jab laga tha ki ab kuch ho jayega?", <String>[CardTags.fantasy]),
    _R("{partner} ke saath ek romantic raat ka tumhara perfect plan kya hoga? Detail mein batao.", <String>[CardTags.fantasy]),
    _R("{partner} mein tumhe sabse attractive kya lagta hai? Tareef ke andaaz mein, respect ke saath.", <String>[CardTags.fantasy]),
    _R("Kya kabhi kisi sapne mein {partner} ke saath kuch romantic hua hai? Utna hi batao jitna comfortable ho.", <String>[CardTags.fantasy]),
    _R("Kaun si jagah par {partner} ke saath akele hone ki tum kalpana karte ho?", <String>[CardTags.fantasy]),
    _R("{partner} se tumhe kis tarah ka touch sabse zyada achha lagta hai? Samjhao.", <String>[CardTags.touch]),
  ]),
  ..._build(Realm.truth, Level.forbidden, const <_R>[
    _R("Aisi kaun si fantasy hai jo tum {partner} ke saath try karna chahte ho par abhi tak batayi nahi? Apni comfort ke andar.", <String>[CardTags.fantasy]),
    _R("{partner} ko kab sabse zyada 'chahne' ka mann hua, aur tab tum kya soch rahe the?", <String>[CardTags.fantasy]),
    _R("Agar aaj raat dono ki razamandi ke saath koi rule na ho, to tum kaisi raat chahoge?", <String>[CardTags.fantasy]),
    _R("Wo kaun si cheez hai jo {partner} ek baar kar de to tum pighal jaoge?", <String>[CardTags.fantasy]),
    _R("{partner} ke kaan mein dheere se bolo ki tum aaj raat unse kya chahte ho.", <String>[CardTags.whisper, CardTags.fantasy]),
  ]),

  // ───────────────────────── DARE ─────────────────────────
  ..._build(Realm.dare, Level.sweet, const <_R>[
    _R("{partner} ko 20 second ka tight hug do, bina kuch bole.", <String>[CardTags.touch], 20),
    _R("{partner} ke liye apne shabdon mein do pyaari line bolo."),
    _R("{partner} ka haath pakad kar 30 second aankhon mein dekho, bina hanse.", <String>[CardTags.touch], 30),
    _R("{partner} ke baal ya cheek ko pyaar se sehlao aur ek compliment do.", <String>[CardTags.touch]),
    _R("{partner} ke maathe par ek soft kiss karo.", <String>[CardTags.kiss]),
  ]),
  ..._build(Realm.dare, Level.flirty, const <_R>[
    _R("{partner} ki gardan par dheere se ek kiss karo.", <String>[CardTags.kiss]),
    _R("{partner} ko 1 minute ke slow dance ke liye kheencho. Koi bhi gaana chalao.", <String>[CardTags.dance], 60),
    _R("{partner} ke kaan ke paas jaakar dheere se unka naam pukaro, jaise pehli baar bol rahe ho.", <String>[CardTags.whisper]),
    _R("{partner} ki ungliyon par ek halka sa kiss karo.", <String>[CardTags.kiss]),
    _R("{partner} ki aankhon mein dekhte hue 10 second mein apne dil ki ek baat bolo.", <String>[], 10),
    _R("{partner} ki god mein sar rakho (ya unhe apni god mein bithao) aur 1 minute sirf baatein karo.", <String>[CardTags.touch], 60),
  ]),
  ..._build(Realm.dare, Level.spicy, const <_R>[
    _R("{partner} ki peeth par 1 minute ka slow massage do.", <String>[CardTags.touch], 60),
    _R("{partner} ke hothon ke paas jao, par 10 second tak kiss mat karo. Phir decide {partner} karega.", <String>[CardTags.kiss], 10),
    _R("{partner} ke haath, kandhe aur gardan par fingertips se ek dheemi lakeer kheencho.", <String>[CardTags.touch]),
    _R("{partner} ke kaan ke paas jaakar 3 baatein bolo jo tumhe unke baare mein behad pasand hain.", <String>[CardTags.whisper]),
    _R("Lights dim karo aur {partner} ke saath 2 minute ka sensual dance karo.", <String>[CardTags.dance], 120),
    _R("{partner} ko ek lamba, dheere wala kiss do. Jaldi nahi.", <String>[CardTags.kiss]),
  ]),
  ..._build(Realm.dare, Level.forbidden, const <_R>[
    _R("{partner} ki aankhon par patti bandho aur 1 minute tak sirf fingertips se unhe tease karo. {partner} guess kare tum kahan chhoo rahe ho.", <String>[CardTags.blindfold, CardTags.touch], 60),
    _R("{partner} ko 2 minute ka slow massage do, unki pasand ke pressure par.", <String>[CardTags.touch], 120),
    _R("{partner} ki gardan aur kandhe par kiss ki dheemi kadi banao, jab tak wo 'ruko' ya 'aur' na bole.", <String>[CardTags.kiss, CardTags.touch]),
    _R("{partner} ki aankhein apne haathon se band karo aur kaan mein ek raaz phusphusao.", <String>[CardTags.whisper, CardTags.blindfold]),
    _R("Lights band karo, ek candle jalao (door rakho, safety dhyan mein) aur {partner} ko slow massage do jab tak mann kare.", <String>[CardTags.touch]),
  ]),

  // ───────────────────────── CURSE ─────────────────────────
  ..._build(Realm.curse, Level.sweet, const <_R>[
    _R("Agle 3 turns tak tum {partner} ko 'My Lord' ya 'My Lady' bolkar hi bulaoge.", <String>[CardTags.roleplay]),
    _R("Agle 2 turns tak har baat ke baad 'meri jaan' lagana padega."),
    _R("Agle 3 turns tak {partner} ki har tareef par muskurana zaroori hai."),
    _R("Agle 2 turns tak sirf ishaaron mein baat karo, bol nahi sakte."),
  ]),
  ..._build(Realm.curse, Level.flirty, const <_R>[
    _R("Agle 3 turns tak jab bhi {partner} bole 'meri taraf dekho', tumhe 5 second aankhon mein dekhna hai."),
    _R("Agle 2 turns tak tumhara har compliment kaan mein dheere se bolna hoga.", <String>[CardTags.whisper]),
    _R("Agle 3 turns tak bolne se pehle {partner} ka haath chhoona padega.", <String>[CardTags.touch]),
    _R("Agle 2 turns tak tum {partner} ke 'knight' ho: unki har chhoti baat maanni hai.", <String>[CardTags.roleplay]),
  ]),
  ..._build(Realm.curse, Level.spicy, const <_R>[
    _R("Agle 5 minute tak jo {partner} kahe, apni limit ke andar wo karna hai.", <String>[CardTags.roleplay, CardTags.touch]),
    _R("Agle 3 turns tak har baat ek halke kiss ya touch se khatam karni hogi.", <String>[CardTags.kiss, CardTags.touch]),
    _R("Agle 3 turns tak tum sirf phusphusa kar bol sakte ho.", <String>[CardTags.whisper]),
    _R("Agle 2 turns tak {partner} tumhe pyaar se halka sa tease kar sakta hai. Tum sirf muskuraoge.", <String>[CardTags.touch, CardTags.roleplay]),
  ]),
  ..._build(Realm.curse, Level.forbidden, const <_R>[
    _R("Agle 5 minute tak {partner} tumhara 'Master/Mistress' hai. Uske har consensual command ko limits ke andar maanna hai.", <String>[CardTags.roleplay]),
    _R("Agle 3 turns tak tumhari aankhein band rahengi aur {partner} tumhe guide karega.", <String>[CardTags.blindfold]),
    _R("Agle 3 turns tak tum {partner} ko apne pasand ke ek khaas laqab se bulaoge.", <String>[CardTags.roleplay]),
  ]),

  // ───────────────────────── TEMPTATION ─────────────────────────
  ..._build(Realm.temptation, Level.sweet, const <_R>[
    _R("{partner} ki pasand ka ek gaana chalao aur saath gungunao."),
    _R("{partner} ko apne haath se kuch meetha khilao (chocolate ya mithai)."),
    _R("{partner} ke saamne ek wada karo jo tum is hafte poora karoge."),
  ]),
  ..._build(Realm.temptation, Level.flirty, const <_R>[
    _R("{partner} ki ungliyon mein apni ungliyan phasa kar 1 minute chup baitho.", <String>[CardTags.touch], 60),
    _R("Apni ungli apne hothon par rakh kar {partner} ko 10 second tak tease karo, kiss mat dena.", <String>[CardTags.kiss], 10),
    _R("{partner} ki taraf dheere se jhuko aur ruk jao, hothon se bas 1 inch door. Decide {partner} karega.", <String>[CardTags.kiss]),
    _R("{partner} ke kandhe par sar rakh do aur ek romantic gaana suno.", <String>[CardTags.touch]),
  ]),
  ..._build(Realm.temptation, Level.spicy, const <_R>[
    _R("{partner} ki aankhein band karo aur unhe chocolate ya fruit ka tukda khilao, phir halke se ek kiss do.", <String>[CardTags.blindfold, CardTags.kiss]),
    _R("{partner} ke kaan ke paas apni saans mehsoos karao aur 10 second kuch mat bolo.", <String>[CardTags.whisper], 10),
    _R("{partner} ki gardan par ungli se apna naam likho. {partner} guess kare.", <String>[CardTags.touch]),
    _R("{partner} ko dheere se apni taraf kheencho aur bolo: 'Aaj raat ka plan sirf mere paas hai.'", <String>[CardTags.roleplay]),
    _R("{partner} ke haath ko chum kar kalaai tak dheere dheere kiss karo.", <String>[CardTags.kiss]),
  ]),
  ..._build(Realm.temptation, Level.forbidden, const <_R>[
    _R("{partner} ki aankhon par patti baandho aur har baar alag jagah ek halka kiss rakho. {partner} ginti kare.", <String>[CardTags.blindfold, CardTags.kiss]),
    _R("{partner} ke kaan mein batao ki unke saath tumhari sabse pasandida jagah kaun si hai, phir wahan ek kiss do.", <String>[CardTags.whisper, CardTags.kiss]),
    _R("Ek ice cube ya thande paani ki boond {partner} ki gardan par rakho aur uske peeche kiss karo.", <String>[CardTags.touch, CardTags.kiss]),
    _R("2 minute tak {partner} ko sirf hothon aur saans se tease karo, haath nahi.", <String>[CardTags.kiss, CardTags.touch], 120),
    _R("Dono ek dusre ki aankhon mein dekho. Jo pehle nazar hataye, wo ek forfeit dega jo doosra chune, limits ke andar.", <String>[CardTags.roleplay]),
  ]),

  // ───────────────────────── WILD ─────────────────────────
  ..._build(Realm.wild, Level.sweet, const <_R>[
    _R("Dono peeth se peeth lagakar baitho aur ek saath 3 shabd bolo jo tumhe doosre ke baare mein sabse pehle yaad aaye."),
    _R("Ek chhota dark-fantasy scene 1 minute ke liye act karo, jaise vampire aur witch ki pehli mulaqat.", <String>[CardTags.roleplay], 60),
    _R("Dono apni ek-ek guilty pleasure batao."),
  ]),
  ..._build(Realm.wild, Level.flirty, const <_R>[
    _R("Dono 1 minute tak sirf aankhon se ek dusre ko love letter do.", <String>[], 60),
    _R("{partner} ke liye ek nickname banao jo sirf tum dono ke beech rahega."),
    _R("Dono bari-bari 3 compliment do, har ek pichle se zyada bold ho."),
    _R("Bina bole batao ki tum abhi kya soch rahe ho. {partner} guess kare."),
  ]),
  ..._build(Realm.wild, Level.spicy, const <_R>[
    _R("Ek chhota roleplay: tum ek vampire ho jo {partner} ke saamne pehli baar aaya hai. 2 minute ka scene.", <String>[CardTags.roleplay], 120),
    _R("Dono bari-bari 20 second ke liye ek dusre ko unki pasand ki jagah par touch karo.", <String>[CardTags.touch], 20),
    _R("Dono ek dusre ko 3 secret batao jo sirf tumhe pata hain."),
    _R("Dono ek hi samay par ek dusre ke kaan mein 'meri sabse badi chaahat' phusphusao.", <String>[CardTags.whisper, CardTags.fantasy]),
  ]),
  ..._build(Realm.wild, Level.forbidden, const <_R>[
    _R("Dono sahmati se ek rule chuno jo agle 5 minute ke liye lagu hoga, jaise sirf whisper ya aankhein band.", <String>[CardTags.roleplay], 300),
    _R("Do dice ghumao: ek body part (haath, kandhe, gardan, kamar) aur ek action (kiss, trace, tease, massage). Wo karo.", <String>[CardTags.touch, CardTags.kiss]),
    _R("{partner} ko apni kalpana ka 2 minute ka scene sunao, jisme dono ho aur sab kuch consensual ho.", <String>[CardTags.fantasy, CardTags.roleplay], 120),
    _R("Dono 1 minute ke liye sirf aankhon aur saans se ek dusre ko tease karo, haath nahi.", <String>[], 60),
  ]),

  // ───────────────────────── MERCY ─────────────────────────
  ..._build(Realm.mercy, Level.sweet, const <_R>[
    _R("Mercy mili! {partner} ko ek tight hug do aur ek Soul Token wapas lo.", <String>[CardTags.touch]),
    _R("Mercy: {partner} ko batao ki aaj tumne unke baare mein kya accha socha."),
    _R("Mercy: dono 1 minute shant ho kar haath pakad kar gehri saans lo.", <String>[CardTags.touch], 60),
    _R("Mercy: {partner} ke liye ek chhoti si tareef bolo."),
    _R("Mercy: paani ya chai ka break lo, phir aage badho."),
    _R("Mercy: {partner} ko batao ki unke saath tumhe sabse zyada safe kab laga."),
  ]),
  ..._build(Realm.mercy, Level.flirty, const <_R>[
    _R("Mercy: {partner} ke maathe par ek soft kiss karo aur Soul Token wapas lo.", <String>[CardTags.kiss]),
    _R("Mercy: {partner} ke kaan mein dil ki ek pyaari baat phusphusao.", <String>[CardTags.whisper]),
    _R("Mercy: {partner} ke saath 30 second slow dance karo.", <String>[CardTags.dance], 30),
    _R("Mercy: {partner} ke baalon mein haath fero aur 20 second shant raho.", <String>[CardTags.touch], 20),
  ]),
];
