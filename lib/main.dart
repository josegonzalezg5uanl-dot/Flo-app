import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'providers/productivity_provider.dart';
import 'providers/pomodoro_provider.dart';
import 'providers/task_provider.dart';
import 'providers/block_config_provider.dart';
import 'services/productivity_service.dart';
import 'services/pomodoro_service.dart';
import 'services/task_service.dart';
import 'services/block_config_service.dart';
import 'screens/dashboard_screen.dart';
import 'screens/add_block_screen.dart';
import 'screens/add_task_screen.dart';
import 'screens/history_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/pomodoro_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/mindfulness_screen.dart';
import 'widgets/swipe_indicator.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar localización en español
  await initializeDateFormatting('es_ES', null);
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => BlockConfigProvider(BlockConfigService())..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductivityProvider(ProductivityService())..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => PomodoroProvider(PomodoroService())..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => TaskProvider(TaskService())..init(),
        ),
      ],
      child: MaterialApp(
        title: 'Productivity Pulse',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late PageController _pageController;
  bool _showSpeedDial = false;

  final List<Widget> _screens = const [
    DashboardScreen(),
    TasksScreen(),
    PomodoroScreen(),
    ProgressScreen(),
    MindfulnessScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
      _showSpeedDial = false;
    });
  }

  void _onNavBarTapped(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Indicador de deslizamiento
            SwipeIndicator(
              currentPage: _currentIndex,
              totalPages: _screens.length,
            ),
            
            // Contenido principal
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                physics: const BouncingScrollPhysics(),
                children: _screens,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildFloatingActionButton() {
    // Speed Dial expandible
    if (_showSpeedDial) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Backdrop para cerrar
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _showSpeedDial = false;
                });
              },
              child: Container(
                color: Colors.black.withValues(alpha: 0.5),
              ),
            ),
          ),
          
          // Opciones del Speed Dial
          _buildSpeedDialOption(
            icon: Icons.history,
            label: 'Historial',
            color: Colors.purple,
            onTap: () {
              setState(() {
                _showSpeedDial = false;
              });
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
          
          const SizedBox(height: 12),
          
          _buildSpeedDialOption(
            icon: Icons.insights,
            label: 'Insights',
            color: Colors.orange,
            onTap: () {
              setState(() {
                _showSpeedDial = false;
              });
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const InsightsScreen()),
              );
            },
          ),
          
          const SizedBox(height: 12),
          
          _buildSpeedDialOption(
            icon: Icons.check_circle,
            label: 'Nueva Tarea',
            color: const Color(0xFF00D9A3),
            onTap: () {
              setState(() {
                _showSpeedDial = false;
              });
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddTaskScreen()),
              );
            },
          ),
          
          const SizedBox(height: 12),
          
          _buildSpeedDialOption(
            icon: Icons.grid_on,
            label: 'Nuevo Bloque',
            color: AppTheme.primaryBlue,
            onTap: () {
              setState(() {
                _showSpeedDial = false;
              });
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddBlockScreen()),
              );
            },
          ),
          
          const SizedBox(height: 16),
          
          // FAB principal
          FloatingActionButton(
            onPressed: () {
              setState(() {
                _showSpeedDial = false;
              });
            },
            backgroundColor: Colors.red,
            child: const Icon(Icons.close, size: 28),
          ),
        ],
      );
    }

    // FAB contextual según la pantalla
    return _buildContextualFAB();
  }

  Widget _buildSpeedDialOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        FloatingActionButton(
          heroTag: label,
          onPressed: onTap,
          backgroundColor: color,
          child: Icon(icon, size: 24),
        ),
      ],
    );
  }

  Widget _buildContextualFAB() {
    switch (_currentIndex) {
      case 0: // Dashboard
        return FloatingActionButton.extended(
          heroTag: 'dashboard_fab',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddBlockScreen()),
            );
          },
          backgroundColor: AppTheme.primaryBlue,
          icon: const Icon(Icons.add, size: 24),
          label: const Text(
            'Bloque',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        );

      case 1: // Tareas
        return FloatingActionButton.extended(
          heroTag: 'tasks_fab',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddTaskScreen()),
            );
          },
          backgroundColor: const Color(0xFF00D9A3),
          icon: const Icon(Icons.add, size: 24),
          label: const Text(
            'Tarea',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        );

      case 3: // Avances
        return FloatingActionButton(
          heroTag: 'progress_fab',
          onPressed: () {
            setState(() {
              _showSpeedDial = true;
            });
          },
          backgroundColor: AppTheme.primaryBlue,
          child: const Icon(Icons.apps, size: 28),
        );

      default:
        // Otras pantallas: botón de acceso rápido
        return FloatingActionButton(
          heroTag: 'quick_fab',
          onPressed: () {
            setState(() {
              _showSpeedDial = true;
            });
          },
          backgroundColor: AppTheme.primaryBlue,
          child: const Icon(Icons.add, size: 28),
        );
    }
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onNavBarTapped,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined, size: 24),
            activeIcon: Icon(Icons.dashboard, size: 28),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task_alt_outlined, size: 24),
            activeIcon: Icon(Icons.task_alt, size: 28),
            label: 'Tareas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.timer_outlined, size: 24),
            activeIcon: Icon(Icons.timer, size: 28),
            label: 'Pomodoro',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up_outlined, size: 24),
            activeIcon: Icon(Icons.trending_up, size: 28),
            label: 'Avances',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.self_improvement_outlined, size: 24),
            activeIcon: Icon(Icons.self_improvement, size: 28),
            label: 'Mind',
          ),
        ],
      ),
    );
  }
}
