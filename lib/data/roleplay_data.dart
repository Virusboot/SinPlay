import 'package:flutter/material.dart';

class RoleplayCharacter {
  const RoleplayCharacter({
    required this.name,
    required this.title,
    required this.genderHint,
    required this.avatar,
    required this.description,
    required this.mindset,
    required this.dressTip,
  });

  final String name;
  final String title;
  final String genderHint; // 'He/Him', 'She/Her', 'Any'
  final String avatar;
  final String description;
  final String mindset;
  final String dressTip;
}

class RoleplayAct {
  const RoleplayAct({
    required this.actNumber,
    required this.title,
    required this.atmosphere,
    required this.char1Line,
    required this.char2Line,
    required this.actionCommand,
    required this.durationSeconds,
  });

  final int actNumber;
  final String title;
  final String atmosphere;
  final String char1Line; // Dialogue to say out loud
  final String char2Line; // Dialogue to say out loud
  final String actionCommand; // What they must physically do
  final int durationSeconds;
}

class RoleplayStory {
  const RoleplayStory({
    required this.id,
    required this.title,
    required this.tagline,
    required this.icon,
    required this.badge,
    required this.char1,
    required this.char2,
    required this.synopsis,
    required this.acts,
  });

  final String id;
  final String title;
  final String tagline;
  final IconData icon;
  final String badge;
  final RoleplayCharacter char1;
  final RoleplayCharacter char2;
  final String synopsis;
  final List<RoleplayAct> acts;
}

/// Rich romantic and sensual roleplay stories for SinPlay
final List<RoleplayStory> kRoleplayStories = <RoleplayStory>[
  // Story 1: The Late Night Office
  const RoleplayStory(
    id: 'office_after_hours',
    title: 'The Late Night Office',
    tagline: 'Strict CEO & Seductive Secretary',
    icon: Icons.business_center_rounded,
    badge: 'Popular',
    char1: RoleplayCharacter(
      name: 'The Billionaire CEO',
      title: 'Dominant & Commanding',
      genderHint: 'Player 1',
      avatar: '👔',
      description: 'Har cheez par control rakhne wala powerful boss jo aaj tak kisi ke aage nahi jhuka.',
      mindset: 'Confident, assertive, commanding voice, direct eye contact.',
      dressTip: 'Formal shirt, tie loosened slightly, sleeves rolled up.',
    ),
    char2: RoleplayCharacter(
      name: 'The Seductive Secretary',
      title: 'Daring & Irresistible',
      genderHint: 'Player 2',
      avatar: '👠',
      description: 'Chalaak aur beinteha attractive secretary jo boss ki saari kamzoriyan jaanti hai.',
      mindset: 'Playful, whispering, seductive smile, defiant attitude.',
      dressTip: 'Fitted top, skirt or formal dress, untied hair.',
    ),
    synopsis: 'Raat ke 11 baje office ki light band ho chuki hai. Sirf boss ke cabin me dim lamp jal raha hai. Files submit karne ke bahane shuru hoti hai ek aisi daastan jaha authority surrender me badal jaati hai.',
    acts: <RoleplayAct>[
      RoleplayAct(
        actNumber: 1,
        title: 'Act 1: The Urgent Report',
        atmosphere: 'Dim lit cabin, clock ticking on the wall. Secretary enters holding imaginary files.',
        char1Line: '"Aap itni der se yaha kya kar rahi hain? Main aapse akele me kaam karne ko nahi kaha tha."',
        char2Line: '"Lekin Sir, ye contract bohot urgent tha... Aur waise bhi, aapse mile bina mera din poora kaha hota hai?"',
        actionCommand: 'Secretary boss ki table/bed ke kareeb aakar unke shoulder par ek haath rakhe. Boss unki wrist pakad kar aakhon me dekhe.',
        durationSeconds: 90,
      ),
      RoleplayAct(
        actNumber: 2,
        title: 'Act 2: Crossing The Line',
        atmosphere: 'Tension builds up. File dropped on the floor.',
        char1Line: '"Aap jaanti hain agar kisi ne hume is halat me dekh liya toh kya hoga?"',
        char2Line: '"Door already locked hai Mr. Boss... Ab authority ki baatein band kijiye aur mujhe dekhiye."',
        actionCommand: 'Secretary boss ke lap/godi me baith jaye. Boss unke baalo ko ungliyo se piche karte hue unki jawline ko touch kare.',
        durationSeconds: 120,
      ),
      RoleplayAct(
        actNumber: 3,
        title: 'Act 3: The Boardroom Pact',
        atmosphere: 'Passions explode. Words become whispers and breath gets heavy.',
        char1Line: '"Tumne mujhe har rules todne par majboor kar diya hai."',
        char2Line: '"Toh fir pehla rule tod hi dijiye Sir... Kiss me like you own me."',
        actionCommand: 'Boss secretary ko deewar ya bed par gently pin kare aur unki neck par 60 seconds tak deep kisses aur soft bites de.',
        durationSeconds: 120,
      ),
      RoleplayAct(
        actNumber: 4,
        title: 'Act 4: Midnight Surrender',
        atmosphere: 'Complete passionate abandonment. No more ranks, only lovers.',
        char1Line: '"Aaj raat tum boss ho... Jo kahogi wahi hoga."',
        char2Line: '"Toh fir mujhse ek waada karo, kal subah tak hum dono yaha se bahar nahi jayenge."',
        actionCommand: 'Full passionate romantic intimacy! Dono ek dusre ko baahon me jakad kar unki manpasand position me connect karein.',
        durationSeconds: 180,
      ),
    ],
  ),

  // Story 2: The Doctor's Private Clinic
  const RoleplayStory(
    id: 'clinic_checkup',
    title: "Doctor's Private Clinic",
    tagline: 'Caring Doctor & Bold Patient',
    icon: Icons.local_hospital_rounded,
    badge: 'Sensual',
    char1: RoleplayCharacter(
      name: 'Dr. Sebastian / Dr. Elena',
      title: 'Professional & Methodical',
      genderHint: 'Player 1',
      avatar: '🩺',
      description: 'Ek calm aur professional doctor jiska heart-rate patient ke aane par tez ho jata hai.',
      mindset: 'Inquiring, gentle hands, stethoscope or touch testing heartbeat.',
      dressTip: 'Clean buttoned shirt, clinical calmness.',
    ),
    char2: RoleplayCharacter(
      name: 'The Mysterious Patient',
      title: 'Teasing & Vulnerable',
      genderHint: 'Player 2',
      avatar: '🌡️',
      description: 'Ek attractive patient jo kisi bimari se nahi balki bechaini se doctor ke paas aayi/aaya hai.',
      mindset: 'Naughty complaints, sighing, guiding doctor to sensitive spots.',
      dressTip: 'Loose clothes easy to undo.',
    ),
    synopsis: 'Private clinic me aakhri appointment. Patient complaint karta hai ki unki heartbeat bohot unusual hai. Checkup ke dauran haath physical touch me badal jaate hain.',
    acts: <RoleplayAct>[
      RoleplayAct(
        actNumber: 1,
        title: 'Act 1: Unusual Symptoms',
        atmosphere: 'Doctor stands with an imaginary stethoscope. Patient sits on the bed.',
        char1Line: '"Aapki breathing thodi fast lag rahi hai. Deep breath lijiye aur mujhe check karne dijiye."',
        char2Line: '"Doctor sahab, jabse aapne room me kadam rakha hai tabse saans lena aur mushkil ho gaya hai."',
        actionCommand: 'Doctor patient ke nange chest ya back par dono haath rakh kar pulse aur breathing check kare aur aakhon me dekhe.',
        durationSeconds: 90,
      ),
      RoleplayAct(
        actNumber: 2,
        title: 'Act 2: Temperature Rising',
        atmosphere: 'Doctor leans closer to listen to the heartbeat.',
        char1Line: '"Aapka temperature bohot high hai... Iska ilaaj medicine me nahi hai."',
        char2Line: '"Toh fir physical therapy shuru kijiye doctor... Kaha dard hai main batata/batati hu."',
        actionCommand: 'Patient doctor ka haath pakad kar apne dil, neck aur waist par guide kare. Doctor unke kaan me whisper kare.',
        durationSeconds: 120,
      ),
      RoleplayAct(
        actNumber: 3,
        title: 'Act 3: Intensive Care',
        atmosphere: 'Medical protocols completely forgotten.',
        char1Line: '"Aapki heartbeat ko normal karne ke liye mujhe mouth-to-mouth resuscitation dena hoga."',
        char2Line: '"Toh der kis baat ki hai Doctor? Mujhe bacha lijiye."',
        actionCommand: 'Doctor patient ko laydown karke passionate French kiss kare aur unke collarbone ko touch kare.',
        durationSeconds: 120,
      ),
      RoleplayAct(
        actNumber: 4,
        title: 'Act 4: The Ultimate Prescription',
        atmosphere: 'Full intimacy unleashed.',
        char1Line: '"Mera final diagnosis ye hai ki aapko poori raat mere saath rehna padega."',
        char2Line: '"Aur ye prescription main khushi-khushi follow karunga/karungi."',
        actionCommand: 'Dono partners ek dusre ke kapde gently remove karein aur tantric connection me leen ho jayein.',
        durationSeconds: 180,
      ),
    ],
  ),

  // Story 3: Hotel Bar Rendezvous
  const RoleplayStory(
    id: 'hotel_bar_strangers',
    title: 'Hotel Bar Rendezvous',
    tagline: 'Two Mysterious Strangers',
    icon: Icons.nightlife_rounded,
    badge: 'Exciting',
    char1: RoleplayCharacter(
      name: 'The Mysterious Gentleman / Lady',
      title: 'Charismatic & Charming',
      genderHint: 'Player 1',
      avatar: '🍸',
      description: 'Ek anjaan shaks jo 5-star hotel bar me akela baitha hai aur kisi ka intezar kar raha hai.',
      mindset: 'Smooth talker, smiling with eyes, holding a drink, intriguing.',
      dressTip: 'Sharp, perfume on neck, seductive smile.',
    ),
    char2: RoleplayCharacter(
      name: 'The Glamorous Stranger',
      title: 'Bold & Irresistible',
      genderHint: 'Player 2',
      avatar: '✨',
      description: 'Bar me aane wala sabse attractive person jo pehli nazar me charm kar leta hai.',
      mindset: 'Flirty glance, playing with hair, sitting close on bar stool.',
      dressTip: 'Glamorous outfit, bold lip color, high confidence.',
    ),
    synopsis: 'Ek anjaan sheher, luxury hotel bar. Dono ek dusre ko pehle kabhi nahi mile (pretend). Ek drink order hoti hai aur baaton-baaton me room keycard samne aa jaata hai.',
    acts: <RoleplayAct>[
      RoleplayAct(
        actNumber: 1,
        title: 'Act 1: The First Glance',
        atmosphere: 'Smooth jazz playing, warm bar lighting. Eye contact across imaginary glasses.',
        char1Line: '"Kya ye seat reserved hai? Kyunki pure bar me aapke alawa mujhe koi aur dikh hi nahi raha."',
        char2Line: '"Seat toh khali hai... Lekin is drink ke sath meri company bohot mehengi padegi."',
        actionCommand: 'Dono ek dusre ke kareeb baith kar drink cheers karein aur ek dusre ke haathon ko table par touch karein.',
        durationSeconds: 90,
      ),
      RoleplayAct(
        actNumber: 2,
        title: 'Act 2: Dirty Secrets Over Cocktails',
        atmosphere: 'Whispering close so the bartender won\'t hear.',
        char1Line: '"Ek anjaan shaks se sabse sachhi baatein hoti hain. Mujhe apni sabse wild fantasy batao."',
        char2Line: '"Meri fantasy abhi yahi hai... Ek aise anjaan ke sath room me jana jiska naam tak main na jaanu."',
        actionCommand: 'Player 2 Player 1 ke kaan me apni secret fantasy whisper kare aur unke neck par warm breath phoonke.',
        durationSeconds: 120,
      ),
      RoleplayAct(
        actNumber: 3,
        title: 'Act 3: The Penthouse Suite',
        atmosphere: 'Elevator doors close. Penthouse suite door unlocks.',
        char1Line: '"Room keycard mere paas hai... Suite 707. Are you brave enough to enter?"',
        char2Line: '"Main darne waalo me se nahi hu... Pehle aap andar chaliye Mr. Stranger."',
        actionCommand: 'Dono khade hokar passionate standing kiss karein aur ek dusre ko bed ki taraf push karein.',
        durationSeconds: 120,
      ),
      RoleplayAct(
        actNumber: 4,
        title: 'Act 4: No Names, Only Passion',
        atmosphere: 'The city lights shine through the window.',
        char1Line: '"Kal subah hum phir se anjaan honge... Lekin aaj raat hum ek hain."',
        char2Line: '"Toh fir is raat ko aisi banao jo hum zindagi bhar na bhool sakein."',
        actionCommand: 'Passionate intimacy with full surrender! Jenga ya Love dice ki kisi wild challenge ko perform karo.',
        durationSeconds: 180,
      ),
    ],
  ),

  // Story 4: Royal Court & Captive Rebel
  const RoleplayStory(
    id: 'royal_captive',
    title: 'The Royal Chambers',
    tagline: 'Dominant Monarch & Defiant Captive',
    icon: Icons.castle_rounded,
    badge: 'Kinky Taboo',
    char1: RoleplayCharacter(
      name: 'The King / Queen',
      title: 'All-Powerful Ruler',
      genderHint: 'Player 1',
      avatar: '👑',
      description: 'Ek majestic aur ruthless shaasak jiske aage poori riyasat sar jhukati hai.',
      mindset: 'Dominant, royalty posture, demanding obedience and tribute.',
      dressTip: 'Royal posture, bold commanding voice.',
    ),
    char2: RoleplayCharacter(
      name: 'The Defiant Rebel',
      title: 'Brave & Passionate',
      genderHint: 'Player 2',
      avatar: '⚔️',
      description: 'Ek khoobsurat baaghi jo qaid me hai lekin jiske tevar jhukte nahi.',
      mindset: 'Fierce eyes, lip biting, secretly craving the monarch\'s touch.',
      dressTip: 'Tied hands (imaginary or scarf), fiery glare.',
    ),
    synopsis: 'Mahal ke aalishan royal bedroom me baaghi ko pesh kiya gaya hai. Shaasak use jhukane ki koshish karta hai, lekin nafrat kab shiddat bhari chahat me badal jaati hai kisi ko pata nahi chalta.',
    acts: <RoleplayAct>[
      RoleplayAct(
        actNumber: 1,
        title: 'Act 1: Kneel Before The Throne',
        atmosphere: 'Royal palace chamber with candle flames and velvet curtains.',
        char1Line: '"Tum hamare aage sar jhukane se inkaar karte ho? Jaante ho is gustakhi ki saza kya hai?"',
        char2Line: '"Aapki talwaar se darne waalo me se nahi hu main... Agar saza deni hai toh khud apne haatho se dijiye."',
        actionCommand: 'Monarch rebel ke chin ko apni ungli se uthaye aur rebel unki aankhon me bina dare dekhe.',
        durationSeconds: 90,
      ),
      RoleplayAct(
        actNumber: 2,
        title: 'Act 2: The Royal Interrogation',
        atmosphere: 'Monarch steps closer, whispers near the ear.',
        char1Line: '"Tumhari aankhein keh rahi hain ki tum hamare aage jhukna chahte ho... Lekin tumhara guroor rok raha hai."',
        char2Line: '"Toh tod dijiye na mera guroor... Kis cheez ka intezar kar rahe hain Aap?"',
        actionCommand: 'Monarch rebel ke dono haatho ko unke sir ke upar pin kare aur unke collarbone ko touch kare.',
        durationSeconds: 120,
      ),
      RoleplayAct(
        actNumber: 3,
        title: 'Act 3: Crown of Desire',
        atmosphere: 'Defiance melts into fiery lust.',
        char1Line: '"Hamara faisla ye hai ki tum ab hamare shahi bistar ke qaidi ho."',
        char2Line: '"Aisi qaid me rehna toh meri sabse badi khushkismati hogi."',
        actionCommand: 'Rebel monarch ko bed par push karke top par chadh jaye aur commanding passionate kiss exchange karein.',
        durationSeconds: 120,
      ),
      RoleplayAct(
        actNumber: 4,
        title: 'Act 4: The Royal Conquest',
        atmosphere: 'The kingdom outside sleeps as the room shakes with moans.',
        char1Line: '"Aaj raat tumne shaasak ko jeet liya hai."',
        char2Line: '"Aur maine aapki poori rooh ko apna bana liya hai."',
        actionCommand: 'Full erotic surrender! Complete intimate union under the SinPlay royal pact.',
        durationSeconds: 180,
      ),
    ],
  ),

  // Story 5: Private Luxury Spa
  const RoleplayStory(
    id: 'luxury_spa_session',
    title: 'The Private Luxury Spa',
    tagline: 'Sensual Masseuse & Stressed VIP',
    icon: Icons.spa_rounded,
    badge: 'Sensual Warmth',
    char1: RoleplayCharacter(
      name: 'The Elite Masseuse / Therapist',
      title: 'Healing & Seductive Touch',
      genderHint: 'Player 1',
      avatar: '🧴',
      description: 'Ek skilled therapist jo janta hai ki shareer ke har stress point ko aag me kaise badla jaye.',
      mindset: 'Calm, soft-spoken, warm hands, seductive whispers.',
      dressTip: 'Comfortable clothing, aromatic lotion ready.',
    ),
    char2: RoleplayCharacter(
      name: 'The Stressed VIP Client',
      title: 'Exhausted & Seeking Pleasure',
      genderHint: 'Player 2',
      avatar: '💆',
      description: 'Ek rich aur exhausted client jo har roop se aaraam aur deep pleasure chahta hai.',
      mindset: 'Relaxing, moaning softly with each touch, submitting to the hands.',
      dressTip: 'Towel or minimal wrap, lying down.',
    ),
    synopsis: 'Private candlelight spa suite me aromatics jal rahe hain. Client massage table par leta hai. Har ek stroke thakaan ko pighla kar shiddat bhare jazbaat me convert karta hai.',
    acts: <RoleplayAct>[
      RoleplayAct(
        actNumber: 1,
        title: 'Act 1: The First Stroke',
        atmosphere: 'Soft spa music, warm oil in hands, dim purple lighting.',
        char1Line: '"Aapki body me bohot stress aur tension hai... Bas aakhein band kijiye aur mere haatho par bharosa kijiye."',
        char2Line: '"Aapke haath bohot warm hain... Lagta hai main sahi jagah aaya/aayi hu."',
        actionCommand: 'Therapist client ke shoulders aur neck par warm hands se gentle circular massage kare.',
        durationSeconds: 90,
      ),
      RoleplayAct(
        actNumber: 2,
        title: 'Act 2: The Sensual Oil Glide',
        atmosphere: 'Oil glides smoothly over bare skin.',
        char1Line: '"Ab main lower back aur thighs par kaam karunga/karungi... Batana agar pressure zyada ho."',
        char2Line: '"Pressure bilkul perfect hai... Lekin aapka touch mujhe aur bechain kar raha hai."',
        actionCommand: 'Therapist client ki lower back aur thighs par slow sliding strokes kare aur softly blow kare.',
        durationSeconds: 120,
      ),
      RoleplayAct(
        actNumber: 3,
        title: 'Act 3: Happy Ending Protocol',
        atmosphere: 'Therapist whispers the VIP service options.',
        char1Line: '"Hamare spa ka ek special package hai... Jisme client ki har ichha poori ki jaati hai."',
        char2Line: '"Mujhe wahi package chahiye... Price ki chinta mat kijiye."',
        actionCommand: 'Client turn over kare (face up) aur therapist unke upar aakar passionate deep kiss kare.',
        durationSeconds: 120,
      ),
      RoleplayAct(
        actNumber: 4,
        title: 'Act 4: Total Rejuvenation',
        atmosphere: 'Complete blissful ecstasy.',
        char1Line: '"Ab aapka pura body aur mind mere control me hai."',
        char2Line: '"Mujhe wapas normal duniya me kabhi mat bhejna."',
        actionCommand: 'Dono partners deep passionate intimacy aur lovemaking me engage karein.',
        durationSeconds: 180,
      ),
    ],
  ),
];

