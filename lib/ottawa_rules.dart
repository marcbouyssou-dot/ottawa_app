enum Zone { cheville, pied, genou }

enum Answer { oui, non, nonEvalue }

enum Outcome { horsCadre, examenIncomplet, avisPrioritaire, positif, negatif }

extension ZoneLabel on Zone {
  String get label => switch (this) {
    Zone.cheville => 'Cheville',
    Zone.pied => 'Pied',
    Zone.genou => 'Genou',
  };
}

const hasAnkle = 'https://www.has-sante.fr/jcms/p_3460983/';
const hasAnkleGuide =
    'https://www.has-sante.fr/upload/docs/application/pdf/2025-05/_reco475_entorse_cheville_boiteaoutils.pdf#page=2';
const hasKnee =
    'https://www.has-sante.fr/jcms/p_3278662/fr/pertinence-de-l-imagerie-en-cas-de-gonalgie-chez-l-adulte';
const ankleOriginal = 'https://pubmed.ncbi.nlm.nih.gov/8433468/';

const bearing =
    'Impossible de faire quatre pas en charge, à la fois juste après le traumatisme et lors de l’examen';
const items = <Zone, List<String>>{
  Zone.cheville: [
    'Douleur dans la zone malléolaire',
    'Douleur osseuse à la pointe ou au bord postérieur des 6 cm distaux de la malléole latérale',
    'Douleur osseuse à la pointe ou au bord postérieur des 6 cm distaux de la malléole médiale',
    bearing,
  ],
  Zone.pied: [
    'Douleur dans la zone du médio-pied',
    'Douleur osseuse à la base du 5e métatarsien',
    'Douleur osseuse sur le naviculaire',
    bearing,
  ],
  Zone.genou: [
    'Âge de 55 ans ou plus',
    'Douleur osseuse isolée de la patella',
    'Douleur de la tête de la fibula',
    'Impossible de fléchir le genou à 90°',
    bearing,
  ],
};

/// Le critère est positif uniquement si l'incapacité est documentée aux deux moments.
/// Pour un bilan négatif cette version exige que les deux moments soient renseignés.
Answer? walkingCriterion(Answer? immediately, Answer? consultation) {
  if (immediately == null || consultation == null) return null;
  if (immediately == Answer.nonEvalue || consultation == Answer.nonEvalue) {
    return Answer.nonEvalue;
  }
  return immediately == Answer.oui && consultation == Answer.oui
      ? Answer.oui
      : Answer.non;
}

const bedsideGuides = <Zone, List<String>>{
  Zone.cheville: [
    'Faire montrer la zone douloureuse autour des malléoles.',
    'Palper la pointe externe et remonter sur le bord osseux arrière sur 6 cm.',
    'Palper la pointe interne et remonter sur le bord osseux arrière sur 6 cm.',
  ],
  Zone.pied: [
    'Faire montrer la douleur entre l’arrière-pied et l’avant-pied.',
    'Palper la saillie à la base du 5e métatarsien, sur le bord externe.',
    'Palper le naviculaire sur le bord interne du médio-pied.',
  ],
  Zone.genou: [
    'Vérifier l’âge : 55 ans révolus comptent.',
    'Palper la patella et vérifier l’absence de tout autre point osseux douloureux.',
    'Palper la tête de la fibula, à l’extérieur, juste sous le genou.',
    'Vérifier que la flexion atteint l’angle droit, sans forcer.',
  ],
};

// On ne présente jamais une conclusion négative avec un examen incomplet.
Outcome evaluate(
  Zone zone,
  Answer? scope,
  Answer? alert,
  List<Answer?> answers,
) {
  if (alert == Answer.oui) return Outcome.avisPrioritaire;
  if (scope == Answer.non) return Outcome.horsCadre;
  if (scope != Answer.oui ||
      alert != Answer.non ||
      answers.length != items[zone]!.length ||
      answers.any((a) => a == null || a == Answer.nonEvalue)) {
    return Outcome.examenIncomplet;
  }
  final positive = zone == Zone.genou
      ? answers.contains(Answer.oui)
      : answers.first == Answer.oui && answers.skip(1).contains(Answer.oui);
  return positive ? Outcome.positif : Outcome.negatif;
}

extension OutcomeLabel on Outcome {
  String get label => switch (this) {
    Outcome.horsCadre => 'Règle non applicable',
    Outcome.examenIncomplet => 'Évaluation incomplète',
    Outcome.avisPrioritaire => 'Avis clinique prioritaire',
    Outcome.positif => 'Règle d’Ottawa positive',
    Outcome.negatif => 'Règle d’Ottawa négative',
  };
  String get detail => switch (this) {
    Outcome.horsCadre =>
      'Ne pas utiliser la règle pour conclure sur l’imagerie.',
    Outcome.examenIncomplet =>
      'Aucune conclusion sur la radiographie à partir de cette saisie.',
    Outcome.avisPrioritaire =>
      'Ne pas utiliser Ottawa pour écarter une lésion. Suivre la filière adaptée à la situation.',
    Outcome.positif =>
      'La règle oriente vers une radiographie. Tenir compte du contexte et du parcours de soins.',
    Outcome.negatif =>
      'La règle seule ne retient pas d’indication. Elle ne pose pas de diagnostic et ne prime pas sur le jugement clinique.',
  };
}

const appuiRepere =
    'Distinguer les deux moments : juste après le choc et à cet examen. '
    'Quatre pas = deux mises en charge par côté, même en boitant. '
    'Ne pas faire marcher si l’essai paraît dangereux : noter « Non évalué » si le critère ne peut pas être établi.';

const examiner = <Zone, List<String>>{
  Zone.cheville: [
    'Faire montrer la zone douloureuse autour des malléoles. Cette localisation est une condition d’entrée, pas un point.',
    'Repère externe : palper la pointe de la malléole puis remonter sur le bord osseux postérieur jusqu’à 6 cm. Ne pas compter une douleur isolée des ligaments en avant.',
    'Repère interne : palper la pointe de la malléole puis les 6 cm distaux de son bord osseux postérieur.',
    appuiRepere,
  ],
  Zone.pied: [
    'Faire montrer la région douloureuse entre l’arrière-pied et les avant-pieds. La douleur doit concerner le médio-pied.',
    'Palper la saillie osseuse à la base du 5e métatarsien, sur le bord externe du pied, pas sa tête près du petit orteil.',
    'Sur le bord interne du médio-pied, rechercher une douleur osseuse focale au niveau du naviculaire.',
    appuiRepere,
  ],
  Zone.genou: [
    'Vérifier l’âge du patient. À 55 ans exactement, répondre « Oui ».',
    'Palper la patella et vérifier que cette douleur osseuse est isolée : pas d’autre point osseux douloureux du genou.',
    'Palper la tête de la fibula, sur le versant externe, juste sous le genou.',
    'Vérifier si la flexion atteint l’angle droit, sans forcer. Si l’évaluation est impossible, ne pas la noter négative.',
    appuiRepere,
  ],
};

Iterable<Answer?> criteriaOnly(Zone zone, List<Answer?> values) =>
    zone == Zone.genou ? values : values.skip(1);

String recommendation(Zone zone, Outcome outcome) => switch (outcome) {
  Outcome.positif =>
    'Radiographie ${switch (zone) {
      Zone.cheville => 'de la cheville',
      Zone.pied => 'du pied',
      Zone.genou => 'du genou',
    }} à envisager selon Ottawa',
  Outcome.negatif => 'Pas d’indication de radiographie selon Ottawa seul',
  Outcome.examenIncomplet => 'Pas de préconisation : examen incomplet',
  Outcome.avisPrioritaire =>
    'Orientation clinique prioritaire, indépendamment d’Ottawa',
  Outcome.horsCadre =>
    'Hors du cadre Ottawa : pas de préconisation automatique',
};
