import 'exercise.dart';

/// Built-in exercise library, mostly bodyweight (own text, no external
/// assets). Equipment exercises draw their equipment in the figure.
class ExerciseLibrary {
  ExerciseLibrary._();

  static const List<Exercise> all = [
    Exercise(
      id: 'squat',
      name: 'Sentadillas',
      description:
          'Pies al ancho de hombros, baja la cadera hacia atrás y abajo, '
          'espalda recta, y sube empujando con los talones.',
    ),
    Exercise(
      id: 'jumping_jacks',
      name: 'Saltos de tijera',
      description:
          'Salta abriendo piernas y brazos por encima de la cabeza y vuelve '
          'a la posición inicial.',
    ),
    Exercise(
      id: 'burpee',
      name: 'Burpees',
      description:
          'Baja a posición de flexión, vuelve a los pies de un salto y '
          'termina con un salto vertical.',
    ),
    Exercise(
      id: 'pushup',
      name: 'Flexiones',
      description:
          'Manos bajo los hombros, cuerpo en línea recta; baja el pecho y '
          'empuja hasta extender los brazos.',
    ),
    Exercise(
      id: 'plank',
      name: 'Plancha',
      description:
          'Apoya antebrazos y puntas de los pies, cuerpo recto y abdomen '
          'firme, sin hundir la cadera.',
    ),
    Exercise(
      id: 'mountain_climbers',
      name: 'Escaladores',
      description:
          'En posición de plancha alta, lleva las rodillas al pecho de forma '
          'alternada y rápida.',
    ),
    Exercise(
      id: 'lunges',
      name: 'Zancadas',
      description:
          'Da un paso largo al frente y baja ambas rodillas a 90 grados; '
          'vuelve y alterna la pierna.',
    ),
    Exercise(
      id: 'high_knees',
      name: 'Rodillas altas',
      description:
          'Corre en el lugar elevando las rodillas hasta la altura de la '
          'cadera.',
    ),
    Exercise(
      id: 'glute_bridge',
      name: 'Puente de glúteos',
      description:
          'Acostado boca arriba con rodillas flexionadas, eleva la cadera '
          'apretando los glúteos y baja con control.',
    ),
    Exercise(
      id: 'bicycle_crunch',
      name: 'Abdominales bicicleta',
      description:
          'Acostado, lleva el codo a la rodilla contraria mientras estiras la '
          'otra pierna, alternando.',
    ),
    Exercise(
      id: 'jump_squat',
      name: 'Sentadillas con salto',
      description:
          'Realiza una sentadilla y salta con fuerza; aterriza suave y '
          'repite.',
    ),
    Exercise(
      id: 'tricep_dips',
      name: 'Fondos de tríceps',
      description:
          'Apoya las manos en una silla estable detrás de ti, baja el torso '
          'flexionando los codos y sube.',
    ),
    Exercise(
      id: 'superman',
      name: 'Superman',
      description:
          'Boca abajo, eleva brazos y piernas a la vez, mantén un instante '
          'y baja.',
    ),
    Exercise(
      id: 'side_plank',
      name: 'Plancha lateral',
      description:
          'Apoya un antebrazo y el borde del pie, eleva la cadera y mantén '
          'el cuerpo en línea recta.',
    ),
    Exercise(
      id: 'skater_hops',
      name: 'Saltos de patinador',
      description:
          'Salta lateralmente de una pierna a la otra, balanceando los '
          'brazos como un patinador.',
    ),
    Exercise(
      id: 'wall_sit',
      name: 'Sentadilla en pared',
      description:
          'Apoya la espalda en la pared y mantén las rodillas a 90 grados '
          'sin moverte.',
    ),
    Exercise(
      id: 'crab_walk',
      name: 'Caminata de cangrejo',
      description:
          'Siéntate con las manos detrás y los pies delante, eleva la cadera '
          'y camina hacia adelante y atrás con manos y pies.',
    ),
    Exercise(
      id: 'shoulder_taps',
      name: 'Plancha con toque de hombro',
      description:
          'En plancha alta con las manos bajo los hombros, toca el hombro '
          'contrario alternando las manos, sin girar la cadera.',
    ),
    Exercise(
      id: 'rope_waves',
      name: 'Ondas alternas con cuerda',
      description:
          'Semisentadilla con una punta de la cuerda en cada mano; sube y '
          'baja los brazos alternándolos rápido para formar ondas.',
    ),
    Exercise(
      id: 'step_jumps',
      name: 'Saltos al step',
      description:
          'Frente al step, flexiona las rodillas y salta con los dos pies '
          'arriba; aterriza suave y baja con control.',
    ),
  ];

  /// Returns the exercise with [id], or null when it is unknown.
  static Exercise? byId(String id) {
    for (final exercise in all) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }
}
