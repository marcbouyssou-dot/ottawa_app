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

const hasAnkleGuide =
    'https://www.has-sante.fr/upload/docs/application/pdf/2025-05/_reco475_entorse_cheville_boiteaoutils.pdf#page=2';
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

extension AnswerLabel on Answer {
  String get label => switch (this) {
    Answer.oui => 'Oui',
    Answer.non => 'Non',
    Answer.nonEvalue => 'Non évalué',
  };
}

const compactLabels = <Zone, List<String>>{
  Zone.cheville: [
    'Douleur en zone malléolaire',
    'Malléole latérale',
    'Malléole médiale',
    'Quatre pas impossibles aux deux moments',
  ],
  Zone.pied: [
    'Douleur au médio-pied',
    'Base du 5ᵉ métatarsien',
    'Naviculaire',
    'Quatre pas impossibles aux deux moments',
  ],
  Zone.genou: [
    'Âge ≥ 55 ans',
    'Douleur isolée de la patella',
    'Douleur de la tête fibulaire',
    'Flexion à 90° impossible',
    'Quatre pas impossibles aux deux moments',
  ],
};

const kneeOriginal = 'https://pubmed.ncbi.nlm.nih.gov/8594242/';
const hasKneeGuide =
    'https://www.has-sante.fr/upload/docs/application/pdf/2022-06/app_445_fiche_imagerie_gonalgie_post_trauma_mel.pdf#page=5';
const ankleScopeReference =
    'https://recursos.opas.org.br/en/tools/ottawa-ankle-rules';

String scopeSummary(Zone zone) => zone == Zone.genou
    ? 'Adulte, traumatisme aigu du genou depuis 7 jours ou moins.'
    : 'Adulte, traumatisme aigu de la région depuis 10 jours ou moins.';

String scopeDetails(Zone zone) {
  const common =
      'Grossesse, lésion cutanée isolée, réévaluation de la même '
      'blessure, radiographies préalables, examen non fiable ou traumatismes multiples.';
  return zone == Zone.genou
      ? 'Périmètre adulte HAS. Exclusions : $common Troubles de conscience, '
            'paraplégie ou fractures multiples.'
      : 'Périmètre adulte de la validation historique. Exclusions : $common '
            'Vérifier notamment la coopération, la vigilance et la sensibilité du membre. '
            'Un œdème empêchant de palper les repères rend l’examen non fiable.';
}

String alertDetails(Zone zone) => zone == Zone.genou
    ? 'Une suspicion de luxation, un déficit neurovasculaire, une plaie profonde '
          'ou un autre point douloureux osseux nécessitent une appréciation indépendante de la règle.'
    : 'Une déformation, une plaie évocatrice de fracture ouverte, un déficit '
          'neurovasculaire ou une suspicion de lésion hors des zones Ottawa '
          'nécessitent une appréciation indépendante. Évaluer séparément '
          'les zones malléolaire et médio-pied si elles sont toutes deux douloureuses.';

/// Une capacité documentée à l’un des deux moments écarte ce critère.
Answer? walkingCriterion(Answer? immediately, Answer? consultation) {
  if (immediately == Answer.non || consultation == Answer.non) {
    return Answer.non;
  }
  if (immediately == Answer.oui && consultation == Answer.oui) {
    return Answer.oui;
  }
  if (immediately == Answer.nonEvalue || consultation == Answer.nonEvalue) {
    return Answer.nonEvalue;
  }
  return null;
}

Outcome evaluate(
  Zone zone,
  Answer? scope,
  Answer? alert,
  List<Answer?> answers,
) {
  if (alert == Answer.oui) return Outcome.avisPrioritaire;
  if (alert != Answer.non) return Outcome.examenIncomplet;
  if (scope == Answer.non) return Outcome.horsCadre;
  if (scope != Answer.oui || answers.length != items[zone]!.length) {
    return Outcome.examenIncomplet;
  }
  if (zone != Zone.genou) {
    if (answers.first == Answer.non) return Outcome.negatif;
    if (answers.first != Answer.oui) return Outcome.examenIncomplet;
  }
  final criteria = criteriaOnly(zone, answers);
  if (criteria.contains(Answer.oui)) return Outcome.positif;
  if (criteria.every((answer) => answer == Answer.non)) return Outcome.negatif;
  return Outcome.examenIncomplet;
}

extension OutcomeLabel on Outcome {
  String get label => switch (this) {
    Outcome.horsCadre => 'Règle non applicable',
    Outcome.examenIncomplet => 'Évaluation incomplète',
    Outcome.avisPrioritaire => 'Avis clinique prioritaire',
    Outcome.positif => 'Ottawa positif',
    Outcome.negatif => 'Ottawa négatif',
  };
  String get detail => switch (this) {
    Outcome.horsCadre =>
      'L’indication d’imagerie relève de l’évaluation clinique.',
    Outcome.examenIncomplet =>
      'Aucune conclusion sur la radiographie à partir de cette saisie.',
    Outcome.avisPrioritaire =>
      'Suivre la filière adaptée à la situation clinique.',
    Outcome.positif =>
      'La règle oriente vers une radiographie. Tenir compte du contexte et du parcours de soins.',
    Outcome.negatif =>
      'Aucune indication selon Ottawa pour ce territoire. Tenir compte des signes hors règle et de l’évolution clinique.',
  };
}

const appuiRepere =
    'Distinguer les deux moments : juste après le choc et à cet examen. '
    'Quatre pas = deux mises en charge par côté, même en boitant. '
    'Ne pas faire marcher si l’essai paraît dangereux : noter « Non évalué » si le critère ne peut pas être établi.';

const examiner = <Zone, List<String>>{
  Zone.cheville: [
    'Faire montrer la zone douloureuse autour des malléoles. Cette localisation conditionne la règle pour la cheville.',
    'Repère externe : palper la pointe de la malléole puis remonter sur les 6 cm distaux du bord osseux postérieur.',
    'Repère interne : palper la pointe de la malléole puis les 6 cm distaux de son bord osseux postérieur.',
  ],
  Zone.pied: [
    'Faire localiser la douleur entre l’arrière-pied et l’avant-pied.',
    'Palper la saillie osseuse à la base du 5e métatarsien, sur le bord externe du médio-pied.',
    'Sur le bord interne du médio-pied, rechercher une douleur osseuse focale au niveau du naviculaire.',
  ],
  Zone.genou: [
    'Vérifier l’âge du patient. À 55 ans exactement, répondre « Oui ».',
    'Palper la patella et vérifier que cette douleur osseuse est isolée : pas d’autre point osseux douloureux du genou.',
    'Palper la tête de la fibula, sur le versant externe, juste sous le genou.',
    'Vérifier si la flexion atteint l’angle droit, sans forcer. Sélectionner « Non évalué » si le test est impossible.',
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

String? clinicalFollowUp(Zone zone, Outcome outcome) =>
    zone == Zone.cheville && outcome == Outcome.positif
    ? 'Après torsion de cheville, la HAS prévoit les critères Bernois et le diapason à 128 Hz pour affiner l’indication. Ces tests sont distincts d’Ottawa.'
    : null;
