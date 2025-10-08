import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final StorageService _storage = StorageService();

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: '¿Qué es... Time Blocking?',
      description: 'El trabajo dividido en bloques de tiempo es una efectiva estrategia para utilizar tu tiempo sabiamente y lograr mejores resultados. Te ayuda a dar mejor estructura a tu flujo de trabajo, te permite concentrarte en una labor a la vez, y limita el distraerse y recaer en procrastinación. El método Pomodoro es utilizado por desarrolladores, diseñadores, escritores y estudiantes a lo largo del mundo.',
      icon: Icons.apple,
      color: Colors.red,
    ),
    OnboardingPage(
      title: '¿Cómo funciona?',
      description: 'Primero, elegí la tarea que necesitás completar.\n\nEliminá toda distracción y ajustá el temporizador a 25 minutos.\n\nDisponete a trabajar hasta que se acabe y suene.',
      icon: Icons.lightbulb_outline,
      color: Colors.orange,
    ),
    OnboardingPage(
      title: 'Luego, ¡tomáte un receso!',
      description: 'Tomate un receso corto, de cinco minutos. Podrías hacer lagartijas, o tomar algo de aire fresco. Este receso está diseñado para dejarte recuperar energías.',
      icon: Icons.coffee,
      color: Colors.blue,
    ),
    OnboardingPage(
      title: 'Repetí este ciclo',
      description: 'Repetí este ciclo cuatro veces, y luego tomate un descanso. Entre más hagás esto, te vas a tornar más productivo, porque tu cuerpo se acostumbrará a este método y ritmo.',
      icon: Icons.repeat,
      color: Get.theme.colorScheme.primary,
    ),
    OnboardingPage(
      title: '¿Cuáles son los beneficios?',
      description: 'La utilización recurrente y prolongada de esta técnica, te va a permitir lograr grandiosos resultados. Estos ciclos, al tornarse naturales para vos, te van a ayudar a mantenerte despejado y alerta. Tu habilidad para concentrarte y trabajar van a mejorar.',
      icon: Icons.trending_up,
      color: Colors.purple,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Contenido de las páginas
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _buildPage(_pages[index]);
                },
              ),
            ),
            
            // Indicadores de página
            _buildPageIndicators(),
            
            // Botón de navegación
            _buildNavigationButton(),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingPage page) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icono
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
                color: page.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(60),
            ),
            child: Icon(
              page.icon,
              size: 60,
              color: page.color,
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Título
          Text(
            page.title,
            style: Get.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Get.theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 24),
          
          // Descripción
          Text(
            page.description,
            style: Get.textTheme.bodyLarge?.copyWith(
              color: Get.theme.colorScheme.onSurface.withValues(alpha: 0.8),
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _pages.length,
        (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: _currentPage == index ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: _currentPage == index 
                ? Get.theme.colorScheme.primary 
                : Get.theme.colorScheme.primary.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationButton() {
    final isLastPage = _currentPage == _pages.length - 1;
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Botón anterior
          if (_currentPage > 0)
            TextButton(
              onPressed: () {
                _pageController.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              child: const Text('Anterior'),
            )
          else
            const SizedBox(width: 80),
          
          // Botón siguiente/completar
          ElevatedButton(
            onPressed: () {
              if (isLastPage) {
                _completeOnboarding();
              } else {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Get.theme.colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: Text(
              isLastPage ? 'Comenzar' : 'Siguiente',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _completeOnboarding() {
    _storage.isFirstLaunch = false;
    Get.offAll(() => const MainNavigationScreen());
  }
}

class OnboardingPage {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  OnboardingPage({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}

// Importar la pantalla principal
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    // Importar las pantallas aquí
  ];

  final List<NavigationDestination> _destinations = [
    const NavigationDestination(
      icon: Icon(Icons.timer_outlined),
      selectedIcon: Icon(Icons.timer),
      label: 'Pomodoro',
    ),
    const NavigationDestination(
      icon: Icon(Icons.settings_outlined),
      selectedIcon: Icon(Icons.settings),
      label: 'Configuración',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: _destinations,
      ),
    );
  }
}
