import 'exercise.dart';

/// Built-in exercise library, mostly bodyweight (own text, no external
/// assets). Equipment exercises draw their equipment in the figure.
class ExerciseLibrary {
  ExerciseLibrary._();

  static const List<Exercise> all = [
    Exercise(
      id: 'squat',
      section: ExerciseSection.squats,
      name: 'Sentadillas',
      description:
          'Pies al ancho de hombros, baja la cadera hacia atrás y abajo, '
          'espalda recta, y sube empujando con los talones.',
    ),
    Exercise(
      id: 'jumping_jacks',
      section: ExerciseSection.cardio,
      name: 'Saltos de tijera',
      description:
          'Salta abriendo piernas y brazos por encima de la cabeza y vuelve '
          'a la posición inicial.',
    ),
    Exercise(
      id: 'burpee',
      section: ExerciseSection.cardio,
      name: 'Burpees',
      description:
          'Baja a posición de flexión, vuelve a los pies de un salto y '
          'termina con un salto vertical.',
    ),
    Exercise(
      id: 'pushup',
      section: ExerciseSection.pushups,
      name: 'Flexiones',
      description:
          'Manos bajo los hombros, cuerpo en línea recta; baja el pecho y '
          'empuja hasta extender los brazos.',
    ),
    Exercise(
      id: 'plank',
      section: ExerciseSection.core,
      name: 'Plancha',
      description:
          'Apoya antebrazos y puntas de los pies, cuerpo recto y abdomen '
          'firme, sin hundir la cadera.',
    ),
    Exercise(
      id: 'mountain_climbers',
      section: ExerciseSection.cardio,
      name: 'Escaladores',
      description:
          'En posición de plancha alta, lleva las rodillas al pecho de forma '
          'alternada y rápida.',
    ),
    Exercise(
      id: 'lunges',
      section: ExerciseSection.legs,
      name: 'Zancadas',
      description:
          'Da un paso largo al frente y baja ambas rodillas a 90 grados; '
          'vuelve y alterna la pierna.',
    ),
    Exercise(
      id: 'high_knees',
      section: ExerciseSection.cardio,
      name: 'Rodillas altas',
      description:
          'Corre en el lugar elevando las rodillas hasta la altura de la '
          'cadera.',
    ),
    Exercise(
      id: 'glute_bridge',
      section: ExerciseSection.legs,
      name: 'Puente de glúteos',
      description:
          'Acostado boca arriba con rodillas flexionadas, eleva la cadera '
          'apretando los glúteos y baja con control.',
    ),
    Exercise(
      id: 'bicycle_crunch',
      section: ExerciseSection.core,
      name: 'Abdominales bicicleta',
      description:
          'Acostado, lleva el codo a la rodilla contraria mientras estiras la '
          'otra pierna, alternando.',
    ),
    Exercise(
      id: 'jump_squat',
      section: ExerciseSection.squats,
      name: 'Sentadillas con salto',
      description:
          'Realiza una sentadilla y salta con fuerza; aterriza suave y '
          'repite.',
    ),
    Exercise(
      id: 'tricep_dips',
      section: ExerciseSection.pushups,
      name: 'Fondos de tríceps',
      description:
          'Apoya las manos en una silla estable detrás de ti, baja el torso '
          'flexionando los codos y sube.',
    ),
    Exercise(
      id: 'superman',
      section: ExerciseSection.core,
      name: 'Superman',
      description:
          'Boca abajo, eleva brazos y piernas a la vez, mantén un instante '
          'y baja.',
    ),
    Exercise(
      id: 'side_plank',
      section: ExerciseSection.core,
      name: 'Plancha lateral',
      description:
          'Apoya un antebrazo y el borde del pie, eleva la cadera y mantén '
          'el cuerpo en línea recta.',
    ),
    Exercise(
      id: 'skater_hops',
      section: ExerciseSection.cardio,
      name: 'Saltos de patinador',
      description:
          'Salta lateralmente de una pierna a la otra, balanceando los '
          'brazos como un patinador.',
    ),
    Exercise(
      id: 'wall_sit',
      section: ExerciseSection.squats,
      name: 'Sentadilla en pared',
      description:
          'Apoya la espalda en la pared y mantén las rodillas a 90 grados '
          'sin moverte.',
    ),
    Exercise(
      id: 'crab_walk',
      section: ExerciseSection.crab,
      name: 'Caminata de cangrejo',
      description:
          'Siéntate con las manos detrás y los pies delante, eleva la cadera '
          'y camina hacia adelante y atrás con manos y pies.',
    ),
    Exercise(
      id: 'shoulder_taps',
      section: ExerciseSection.core,
      name: 'Plancha con toque de hombro',
      description:
          'En plancha alta con las manos bajo los hombros, toca el hombro '
          'contrario alternando las manos, sin girar la cadera.',
    ),
    Exercise(
      id: 'rope_waves',
      section: ExerciseSection.cardio,
      name: 'Ondas alternas con cuerda',
      description:
          'Semisentadilla con una punta de la cuerda en cada mano; sube y '
          'baja los brazos alternándolos rápido para formar ondas.',
    ),
    Exercise(
      id: 'step_jumps',
      section: ExerciseSection.cardio,
      name: 'Saltos al step',
      description:
          'Frente al step, flexiona las rodillas y salta con los dos pies '
          'arriba; aterriza suave y baja con control.',
    ),
    Exercise(
      id: 'sumo_squat',
      section: ExerciseSection.squats,
      name: 'Sentadilla sumo',
      description:
          'Pies bien abiertos con las puntas hacia afuera; baja la cadera '
          'recta, con las rodillas siguiendo los pies.',
    ),
    Exercise(
      id: 'pulse_squat',
      section: ExerciseSection.squats,
      name: 'Sentadilla con pulsos',
      description:
          'Quédate abajo y haz rebotes cortos y controlados sin volver a '
          'estirar las piernas.',
    ),
    Exercise(
      id: 'bulgarian_squat',
      section: ExerciseSection.squats,
      name: 'Sentadilla búlgara',
      description:
          'Apoya el empeine de atrás en un banco y baja con la pierna de '
          'adelante; cambia de lado.',
    ),
    Exercise(
      id: 'pistol_squat',
      section: ExerciseSection.squats,
      name: 'Sentadilla pistol',
      description:
          'A una pierna, con la otra estirada al frente; baja con control y '
          'sube. Cambia de lado.',
    ),
    Exercise(
      id: 'goblet_squat',
      section: ExerciseSection.squats,
      name: 'Sentadilla goblet',
      description:
          'Sostén una pesa contra el pecho, baja con la espalda recta y sube '
          'empujando con los talones.',
    ),
    Exercise(
      id: 'lateral_squat',
      section: ExerciseSection.squats,
      name: 'Sentadilla lateral',
      description:
          'Con las piernas abiertas, lleva la cadera hacia un lado estirando '
          'la otra pierna y alterna.',
    ),
    Exercise(
      id: 'knee_pushup',
      section: ExerciseSection.pushups,
      name: 'Flexiones con rodillas',
      description:
          'Con las rodillas apoyadas y el tronco recto, baja el pecho y '
          'empuja.',
    ),
    Exercise(
      id: 'wide_pushup',
      section: ExerciseSection.pushups,
      name: 'Flexiones abiertas',
      description:
          'Manos más abiertas que los hombros; baja el pecho entre las manos '
          'y sube.',
    ),
    Exercise(
      id: 'diamond_pushup',
      section: ExerciseSection.pushups,
      name: 'Flexiones diamante',
      description:
          'Junta índices y pulgares bajo el pecho y baja con los codos cerca '
          'del cuerpo.',
    ),
    Exercise(
      id: 'incline_pushup',
      section: ExerciseSection.pushups,
      name: 'Flexiones inclinadas',
      description:
          'Manos sobre un banco estable y pies en el piso; baja el pecho '
          'hacia el borde.',
    ),
    Exercise(
      id: 'decline_pushup',
      section: ExerciseSection.pushups,
      name: 'Flexiones declinadas',
      description:
          'Pies sobre un banco y manos en el piso; baja con el cuerpo recto.',
    ),
    Exercise(
      id: 'pike_pushup',
      section: ExerciseSection.pushups,
      name: 'Flexiones pica',
      description:
          'Cadera arriba formando una V invertida; baja la cabeza hacia las '
          'manos y empuja.',
    ),
    Exercise(
      id: 'clap_pushup',
      section: ExerciseSection.pushups,
      name: 'Flexiones con aplauso',
      description:
          'Empuja con fuerza para despegar las manos, aplaude y amortigua la '
          'caída.',
    ),
    Exercise(
      id: 'spiderman_pushup',
      section: ExerciseSection.pushups,
      name: 'Flexiones spiderman',
      description:
          'Al bajar, lleva una rodilla hacia el codo del mismo lado; '
          'alterna.',
    ),
    Exercise(
      id: 'crab_toe_touch',
      section: ExerciseSection.crab,
      name: 'Cangrejo con toque de pie',
      description:
          'En posición de cangrejo, eleva una pierna y tócala con la mano '
          'contraria; alterna.',
    ),
    Exercise(
      id: 'crab_kick',
      section: ExerciseSection.crab,
      name: 'Cangrejo con patada',
      description:
          'Con la cadera arriba, lanza una pierna al frente y alterna sin '
          'apoyar la cadera.',
    ),
    Exercise(
      id: 'crab_bridge',
      section: ExerciseSection.crab,
      name: 'Puente cangrejo',
      description:
          'Sube la cadera hasta alinear rodillas y hombros, aprieta los '
          'glúteos y baja.',
    ),
    Exercise(
      id: 'crab_lateral',
      section: ExerciseSection.crab,
      name: 'Cangrejo lateral',
      description:
          'Con la cadera elevada, camina hacia un costado y vuelve.',
    ),
    Exercise(
      id: 'crab_dips',
      section: ExerciseSection.crab,
      name: 'Fondos en cangrejo',
      description:
          'En posición de cangrejo, flexiona y estira los codos.',
    ),
    Exercise(
      id: 'palof_press',
      section: ExerciseSection.palof,
      name: 'Press Palof',
      description:
          'Banda al costado, manos al pecho; estira los brazos al frente sin '
          'dejar que el tronco gire.',
    ),
    Exercise(
      id: 'palof_hold',
      section: ExerciseSection.palof,
      name: 'Palof isométrico',
      description:
          'Mantén los brazos estirados al frente resistiendo la tracción de '
          'la banda.',
    ),
    Exercise(
      id: 'palof_overhead',
      section: ExerciseSection.palof,
      name: 'Palof sobre la cabeza',
      description:
          'Desde el pecho, sube las manos sobre la cabeza sin girar ni '
          'arquear la espalda.',
    ),
    Exercise(
      id: 'palof_half_kneeling',
      section: ExerciseSection.palof,
      name: 'Palof a media rodilla',
      description:
          'Con una rodilla en el piso, haz el press manteniendo la cadera '
          'firme.',
    ),
    Exercise(
      id: 'palof_tall_kneeling',
      section: ExerciseSection.palof,
      name: 'Palof de rodillas',
      description:
          'Con las dos rodillas apoyadas y los glúteos activos, estira y '
          'recoge los brazos.',
    ),
    Exercise(
      id: 'palof_split_stance',
      section: ExerciseSection.palof,
      name: 'Palof en zancada',
      description:
          'Con un pie adelante y otro atrás, haz el press sin perder el '
          'equilibrio.',
    ),
    Exercise(
      id: 'palof_squat',
      section: ExerciseSection.palof,
      name: 'Palof en sentadilla',
      description:
          'Sostén la sentadilla mientras estiras y recoges los brazos.',
    ),
    Exercise(
      id: 'palof_march',
      section: ExerciseSection.palof,
      name: 'Palof con marcha',
      description:
          'Brazos estirados al frente, eleva una rodilla y alterna sin girar '
          'el tronco.',
    ),
  ];

  /// Exercises of [section], in library order.
  static List<Exercise> inSection(ExerciseSection section) =>
      all.where((e) => e.section == section).toList();

  /// Returns the exercise with [id], or null when it is unknown.
  static Exercise? byId(String id) {
    for (final exercise in all) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }
}
