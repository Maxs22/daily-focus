import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../controllers/pomodoro_controller.dart';
import '../../models/pomodoro_timer.dart';

class TimerCircleWidget extends StatefulWidget {
  final PomodoroTimer timer;
  final PomodoroController controller;

  const TimerCircleWidget({
    super.key,
    required this.timer,
    required this.controller,
  });

  @override
  State<TimerCircleWidget> createState() => _TimerCircleWidgetState();
}

class _TimerCircleWidgetState extends State<TimerCircleWidget> 
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    if (widget.timer.isRunning) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(TimerCircleWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.timer.isRunning && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.timer.isRunning && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Shrinks on short screens so the controls stay visible under the banner.
    final size =
        (MediaQuery.sizeOf(context).height * .28).clamp(200.0, 280.0).toDouble();
    final strokeWidth = 12.0;
    
    // Obtener colores del tema actual del context
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return GestureDetector(
      onTap: () => _handleTimerTap(),
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          final gradientColors = _getGradientColors(colorScheme);
          
          return Transform.scale(
            scale: widget.timer.isRunning ? _pulseAnimation.value : 1.0,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  // Sombra exterior suave
                  BoxShadow(
                    color: colorScheme.primary.withOpacity(
                      widget.timer.isRunning ? 0.3 : 0.1
                    ),
                    blurRadius: widget.timer.isRunning ? 30 : 15,
                    spreadRadius: widget.timer.isRunning ? 5 : 0,
                  ),
                  // Sombra de profundidad
                  BoxShadow(
                    color: theme.brightness == Brightness.dark
                        ? Colors.black.withOpacity(0.3)
                        : Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Círculo de fondo con gradiente
                  Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          colorScheme.surface,
                          colorScheme.surfaceContainerHighest.withOpacity(0.5),
                        ],
                      ),
                    ),
                  ),
                  
                  // Borde de fondo (track)
                  SizedBox(
                    width: size,
                    height: size,
                    child: CustomPaint(
                      painter: _CircleTrackPainter(
                        trackColor: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                        strokeWidth: strokeWidth,
                      ),
                    ),
                  ),
                  
                  // Progreso con gradiente
                  SizedBox(
                    width: size,
                    height: size,
                    child: CustomPaint(
                      painter: _GradientCircleProgressPainter(
                        progress: widget.timer.progress,
                        gradientColors: gradientColors,
                        strokeWidth: strokeWidth,
                        isRunning: widget.timer.isRunning,
                      ),
                    ),
                  ),
                  
                  // Círculo interior decorativo
                  Container(
                    width: size - 40,
                    height: size - 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          colorScheme.surface.withOpacity(0.8),
                          colorScheme.surface.withOpacity(0.4),
                        ],
                      ),
                    ),
                  ),
                  
                  // Contenido central
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Tiempo restante con sombra de texto
                      ShaderMask(
                        shaderCallback: (bounds) {
                          return LinearGradient(
                            colors: [
                              colorScheme.primary,
                              colorScheme.primary.withOpacity(0.8),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ).createShader(bounds);
                        },
                        child: Text(
                          widget.timer.formattedTime,
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontWeight: FontWeight.w300,
                            fontSize: 64,
                            color: colorScheme.onSurface,
                            shadows: [
                              Shadow(
                                color: colorScheme.primary.withOpacity(0.3),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // Instrucciones
                      _buildInstructions(context),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Color> _getGradientColors(ColorScheme colorScheme) {
    final primaryColor = colorScheme.primary;
    final secondaryColor = colorScheme.secondary;
    
    if (widget.timer.type.toString().contains('Break')) {
      return [
        secondaryColor,
        secondaryColor.withOpacity(0.7),
      ];
    }
    
    return [
      primaryColor,
      primaryColor.withOpacity(0.6),
    ];
  }

  Widget _buildInstructions(BuildContext context) {
    final theme = Theme.of(context);
    String instruction;
    
    if (widget.timer.isRunning) {
      instruction = 'Toca para pausar';
    } else if (widget.timer.isPaused) {
      instruction = 'Toca para continuar';
    } else {
      instruction = 'Toca para iniciar';
    }
    
    return Text(
      instruction,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontStyle: FontStyle.italic,
      ),
    );
  }

  void _handleTimerTap() {
    if (widget.timer.isRunning) {
      widget.controller.pauseTimer();
    } else if (widget.timer.canStart) {
      widget.controller.startTimer();
    }
  }
}

// Custom Painter para el track circular
class _CircleTrackPainter extends CustomPainter {
  final Color trackColor;
  final double strokeWidth;

  _CircleTrackPainter({
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final paint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_CircleTrackPainter oldDelegate) {
    return trackColor != oldDelegate.trackColor ||
           strokeWidth != oldDelegate.strokeWidth;
  }
}

// Custom Painter para el progreso con gradiente
class _GradientCircleProgressPainter extends CustomPainter {
  final double progress;
  final List<Color> gradientColors;
  final double strokeWidth;
  final bool isRunning;

  _GradientCircleProgressPainter({
    required this.progress,
    required this.gradientColors,
    required this.strokeWidth,
    required this.isRunning,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    
    // Crear gradiente
    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = SweepGradient(
      colors: [
        gradientColors[0],
        gradientColors[1],
        gradientColors[0],
      ],
      stops: const [0.0, 0.5, 1.0],
      transform: const GradientRotation(-math.pi / 2),
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Dibujar arco de progreso
    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );

    // Agregar brillo al final si está corriendo
    if (isRunning && progress > 0.01) {
      final glowPaint = Paint()
        ..color = gradientColors[0].withOpacity(0.6)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

      final endAngle = startAngle + sweepAngle;
      final endPoint = Offset(
        center.dx + radius * math.cos(endAngle),
        center.dy + radius * math.sin(endAngle),
      );

      canvas.drawCircle(endPoint, strokeWidth / 2, glowPaint);
    }
  }

  @override
  bool shouldRepaint(_GradientCircleProgressPainter oldDelegate) {
    return progress != oldDelegate.progress ||
           gradientColors != oldDelegate.gradientColors ||
           strokeWidth != oldDelegate.strokeWidth ||
           isRunning != oldDelegate.isRunning;
  }
}
