import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

// ─────────────────────────────────────────────────────────
// NIVEL 1 - Tema visual cambiado: teal / gradient moderno
// ─────────────────────────────────────────────────────────
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Adivina el Número',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF00BFA5),
        brightness: Brightness.light,
        fontFamily: 'Poppins',
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF00BFA5),
        brightness: Brightness.dark,
        fontFamily: 'Poppins',
        useMaterial3: true,
      ),
      themeMode: ThemeMode.light,
      home: const MyHomePage(),
    );
  }
}

// ─────────────────────────────────────────────────────────
// NIVEL 3: Enum para modo de dificultad
// ─────────────────────────────────────────────────────────
enum Dificultad { facil, dificil }

// ─────────────────────────────────────────────────────────
// NIVEL 2: Modelo para historial de intentos
// ─────────────────────────────────────────────────────────
class IntentoRegistro {
  final int numero;
  final String resultado; // 'alto', 'bajo', 'correcto'

  IntentoRegistro({required this.numero, required this.resultado});
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with TickerProviderStateMixin {
  // ── Variables del juego ──
  late int _numeroSecreto;
  int _intentos = 0;
  int _intentosRestantes = 7;
  String _mensaje = '';
  final TextEditingController _controller = TextEditingController();
  bool _juegoTerminado = false;
  bool _juegoPerdido = false;

  // ── NIVEL 2: Historial de intentos ──
  final List<IntentoRegistro> _historial = [];

  // ── NIVEL 2: Pista par/impar ──
  bool _pistaUsada = false;
  String _pistaTexto = '';

  // ── NIVEL 3: Dificultad ──
  Dificultad _dificultad = Dificultad.facil;
  int get _rangoMax => _dificultad == Dificultad.facil ? 50 : 200;
  int get _intentosIniciales => _dificultad == Dificultad.facil ? 7 : 4;

  // ── NIVEL 3: Puntuación / Récord ──
  int _mejorPuntuacion = 0; // 0 = sin récord

  // ── Animaciones ──
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // ── NIVEL 3: Animación de rebote al acertar ──
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  // ── NIVEL 3: AnimatedContainer tamaño del mensaje ──
  double _mensajeFontSize = 20.0;
  double _mensajePadding = 20.0;

  // ── Mensajes iniciales personalizados (Nivel 1) ──
  List<String> get _mensajesIniciales => [
    '🧠 ¡Demuestra tu ingenio! Adivina entre 1 y $_rangoMax',
    '🔥 ¿Tienes lo que se necesita? $_intentosIniciales intentos...',
    '🎲 El número se esconde... ¿Podrás encontrarlo?',
    '💡 Usa tu intuición. ¡Solo $_intentosIniciales oportunidades!',
    '🚀 ¡Prepárate para el reto! Número entre 1 y $_rangoMax',
  ];

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    // Bounce animation para el ícono al ganar
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _bounceAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 1),
          TweenSequenceItem(tween: Tween(begin: 1.4, end: 0.9), weight: 1),
          TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.2), weight: 1),
          TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 1),
        ]).animate(
          CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
        );

    _cargarRecord();
    _iniciarJuego();
  }

  // ── NIVEL 3: Cargar/guardar récord con SharedPreferences ──
  Future<void> _cargarRecord() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _mejorPuntuacion =
          prefs.getInt('mejor_puntuacion_${_dificultad.name}') ?? 0;
    });
  }

  Future<void> _guardarRecord(int intentos) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'mejor_puntuacion_${_dificultad.name}';
    final actual = prefs.getInt(key) ?? 0;
    if (actual == 0 || intentos < actual) {
      await prefs.setInt(key, intentos);
      setState(() {
        _mejorPuntuacion = intentos;
      });
    }
  }

  void _iniciarJuego() {
    setState(() {
      _numeroSecreto = Random().nextInt(_rangoMax) + 1;
      _intentos = 0;
      _intentosRestantes = _intentosIniciales;
      _mensaje =
          _mensajesIniciales[Random().nextInt(_mensajesIniciales.length)];
      _juegoTerminado = false;
      _juegoPerdido = false;
      _historial.clear();
      _pistaUsada = false;
      _pistaTexto = '';
      _mensajeFontSize = 20.0;
      _mensajePadding = 20.0;
      _controller.clear();
    });
    _bounceController.reset();
    _animationController.reset();
    _animationController.forward();
  }

  void _verificarAdivinanza() {
    if (_juegoTerminado || _juegoPerdido) return;

    final String texto = _controller.text.trim();
    if (texto.isEmpty) {
      _mostrarMensajeTemporal(
        '📝 ¡Escribe un número primero!',
        const Color(0xFFFF9800),
      );
      return;
    }

    final int? adivinanza = int.tryParse(texto);
    if (adivinanza == null || adivinanza < 1 || adivinanza > _rangoMax) {
      _mostrarMensajeTemporal(
        '⚠️ Solo números entre 1 y $_rangoMax',
        const Color(0xFFFF9800),
      );
      return;
    }

    setState(() {
      _intentos++;
      _intentosRestantes--;
      _controller.clear();

      if (adivinanza == _numeroSecreto) {
        _mensaje =
            '🏆 ¡INCREÍBLE! 🏆\n¡Lo descubriste en $_intentos ${_intentos == 1 ? 'intento' : 'intentos'}!';
        _juegoTerminado = true;
        _mensajeFontSize = 26.0;
        _mensajePadding = 28.0;
        _historial.add(
          IntentoRegistro(numero: adivinanza, resultado: 'correcto'),
        );
        _guardarRecord(_intentos);
        _bounceController.reset();
        _bounceController.repeat(reverse: true);
      } else if (_intentosRestantes == 0) {
        _mensaje =
            '💀 ¡SE ACABÓ! 💀\nEl número secreto era $_numeroSecreto\n¡Inténtalo de nuevo!';
        _juegoPerdido = true;
        _mensajeFontSize = 22.0;
        _mensajePadding = 24.0;
        _historial.add(
          IntentoRegistro(
            numero: adivinanza,
            resultado: adivinanza < _numeroSecreto ? 'bajo' : 'alto',
          ),
        );
      } else if (adivinanza < _numeroSecreto) {
        _mensaje =
            '📈 ¡Más ALTO! El número es mayor\n($_intentosRestantes intentos restantes)';
        _mensajeFontSize = 20.0;
        _mensajePadding = 20.0;
        _historial.add(IntentoRegistro(numero: adivinanza, resultado: 'bajo'));
      } else {
        _mensaje =
            '📉 ¡Más BAJO! El número es menor\n($_intentosRestantes intentos restantes)';
        _mensajeFontSize = 20.0;
        _mensajePadding = 20.0;
        _historial.add(IntentoRegistro(numero: adivinanza, resultado: 'alto'));
      }
    });

    _animationController.reset();
    _animationController.forward();
  }

  // ── NIVEL 2: Botón de Pista (par/impar) ──
  void _usarPista() {
    if (_pistaUsada || _juegoTerminado || _juegoPerdido) return;

    setState(() {
      _pistaUsada = true;
      final esPar = _numeroSecreto % 2 == 0;
      _pistaTexto = esPar
          ? '💡 Pista: El número es PAR'
          : '💡 Pista: El número es IMPAR';
      // Usar pista cuesta 1 intento extra
      if (_intentosRestantes > 1) {
        _intentosRestantes--;
      }
    });

    _mostrarMensajeTemporal(
      '🔍 Pista revelada — perdiste 1 intento',
      const Color(0xFF7C4DFF),
    );
  }

  void _mostrarMensajeTemporal(String mensaje, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(mensaje, style: const TextStyle(fontSize: 15)),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ── Colores dinámicos según estado ──
  Color get _accentColor {
    if (_juegoTerminado) return const Color(0xFF00C853);
    if (_juegoPerdido) return const Color(0xFFFF1744);
    return const Color(0xFF00BFA5); // Teal accent
  }

  Color get _mensajeColor {
    if (_juegoTerminado) return const Color(0xFF00C853);
    if (_juegoPerdido) return const Color(0xFFFF1744);
    if (_mensaje.contains('ALTO')) return const Color(0xFF2979FF);
    if (_mensaje.contains('BAJO')) return const Color(0xFFFF6D00);
    return const Color(0xFF00897B);
  }

  // ── NIVEL 2: Color del progress bar según intentos ──
  Color get _progressColor {
    final ratio = _intentosRestantes / _intentosIniciales;
    if (ratio > 0.6) return const Color(0xFF00C853);
    if (ratio > 0.3) return const Color(0xFFFFD600);
    return const Color(0xFFFF1744);
  }

  // ── NIVEL 3: Cambiar dificultad ──
  void _cambiarDificultad(Dificultad nueva) {
    if (nueva == _dificultad) return;
    setState(() {
      _dificultad = nueva;
    });
    _cargarRecord();
    _iniciarJuego();
  }

  @override
  void dispose() {
    _controller.dispose();
    _animationController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  // ═══════════════════════════════════════════════════════
  //                       BUILD
  // ═══════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ── AppBar personalizado ──
      appBar: AppBar(
        title: const Text(
          '🎯 Adivina el Número',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00897B), Color(0xFF00BFA5)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Récord badge
          if (_mejorPuntuacion > 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Chip(
                avatar: const Icon(
                  Icons.emoji_events,
                  color: Color(0xFFFFD600),
                  size: 18,
                ),
                label: Text(
                  'Récord: $_mejorPuntuacion',
                  style: const TextStyle(
                    color: Color(0xFF004D40),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                backgroundColor: const Color(0xFFE0F2F1),
                side: BorderSide.none,
              ),
            ),
        ],
      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF00BFA5).withValues(alpha: 0.08),
              Colors.white,
              const Color(0xFF00897B).withValues(alpha: 0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // ─── NIVEL 3: Selector de dificultad ───
                      _buildDificultadSelector(),

                      const SizedBox(height: 16),

                      // ─── Icono principal con animación bounce ───
                      _buildIconoPrincipal(),

                      const SizedBox(height: 20),

                      // ─── NIVEL 3: AnimatedContainer para el mensaje ───
                      _buildMensajePrincipal(),

                      const SizedBox(height: 16),

                      // ─── Pista (si fue usada) ───
                      if (_pistaTexto.isNotEmpty) _buildPistaCard(),

                      if (_pistaTexto.isNotEmpty) const SizedBox(height: 12),

                      // ─── NIVEL 2: Barra de progreso de intentos ───
                      _buildProgressBar(),

                      const SizedBox(height: 8),

                      // ─── Contador de intentos ───
                      _buildContadorIntentos(),

                      const SizedBox(height: 20),

                      // ─── Campo de texto ───
                      _buildCampoTexto(),

                      const SizedBox(height: 16),

                      // ─── Botones de acción ───
                      _buildBotonesAccion(),

                      const SizedBox(height: 16),

                      // ─── NIVEL 2: Historial de intentos ───
                      if (_historial.isNotEmpty) _buildHistorial(),

                      // ─── Botón reinicio ───
                      if (_juegoTerminado || _juegoPerdido) ...[
                        const SizedBox(height: 16),
                        _buildBotonReinicio(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  //               WIDGETS SEPARADOS
  // ═══════════════════════════════════════════════════════

  // ── NIVEL 3: Selector de dificultad ──
  Widget _buildDificultadSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _accentColor.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(Icons.speed, color: _accentColor, size: 22),
          const SizedBox(width: 8),
          const Text(
            'Dificultad:',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const Spacer(),
          SegmentedButton<Dificultad>(
            segments: const [
              ButtonSegment(
                value: Dificultad.facil,
                label: Text('Fácil'),
                icon: Icon(Icons.sentiment_satisfied_alt, size: 18),
              ),
              ButtonSegment(
                value: Dificultad.dificil,
                label: Text('Difícil'),
                icon: Icon(Icons.local_fire_department, size: 18),
              ),
            ],
            selected: {_dificultad},
            onSelectionChanged: (Set<Dificultad> sel) {
              _cambiarDificultad(sel.first);
            },
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return _accentColor;
                }
                return Colors.transparent;
              }),
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Colors.white;
                }
                return Colors.grey.shade700;
              }),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  // ── Ícono principal con rebote al ganar ──
  Widget _buildIconoPrincipal() {
    return ScaleTransition(
      scale: _juegoTerminado
          ? _bounceAnimation
          : const AlwaysStoppedAnimation(1.0),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: _accentColor.withValues(alpha: 0.25),
              blurRadius: 24,
              spreadRadius: 4,
            ),
          ],
          border: Border.all(
            color: _accentColor.withValues(alpha: 0.3),
            width: 3,
          ),
        ),
        child: TweenAnimationBuilder(
          duration: const Duration(seconds: 2),
          tween: Tween<double>(begin: 0, end: 2 * pi),
          builder: (context, double value, child) {
            return Transform.rotate(
              angle: _juegoTerminado ? 0 : value,
              child: child,
            );
          },
          child: Icon(
            _juegoTerminado
                ? Icons.emoji_events
                : (_juegoPerdido
                      ? Icons.sentiment_very_dissatisfied
                      : Icons.psychology_alt),
            size: 56,
            color: _accentColor,
          ),
        ),
      ),
    );
  }

  // ── NIVEL 3: AnimatedContainer para mensaje ──
  Widget _buildMensajePrincipal() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      padding: EdgeInsets.all(_mensajePadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _mensajeColor.withValues(alpha: 0.2),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: _mensajeColor.withValues(alpha: 0.15),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 400),
        style: TextStyle(
          fontSize: _mensajeFontSize,
          fontWeight: FontWeight.w700,
          color: _mensajeColor,
          height: 1.5,
        ),
        textAlign: TextAlign.center,
        child: Text(_mensaje, textAlign: TextAlign.center),
      ),
    );
  }

  // ── Pista card ──
  Widget _buildPistaCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEDE7F6), Color(0xFFE8EAF6)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF7C4DFF).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lightbulb, color: Color(0xFF7C4DFF), size: 22),
          const SizedBox(width: 10),
          Text(
            _pistaTexto,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF5E35B1),
            ),
          ),
        ],
      ),
    );
  }

  // ── NIVEL 2: LinearProgressIndicator ──
  Widget _buildProgressBar() {
    final progreso = _intentosRestantes / _intentosIniciales;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progreso,
            minHeight: 10,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(_progressColor),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Rango: 1 — $_rangoMax',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            Text(
              '${(_intentosRestantes / _intentosIniciales * 100).toInt()}% restante',
              style: TextStyle(
                fontSize: 12,
                color: _progressColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Contador de intentos ──
  Widget _buildContadorIntentos() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: _intentosRestantes <= 2
            ? const Color(0xFFFFEBEE)
            : _accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: _intentosRestantes <= 2
              ? const Color(0xFFFF1744).withValues(alpha: 0.4)
              : _accentColor.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _intentosRestantes <= 2
                ? Icons.warning_amber_rounded
                : Icons.hourglass_bottom,
            color: _intentosRestantes <= 2
                ? const Color(0xFFFF1744)
                : _accentColor,
            size: 22,
          ),
          const SizedBox(width: 8),
          Text(
            'Intentos restantes: $_intentosRestantes',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _intentosRestantes <= 2
                  ? const Color(0xFFFF1744)
                  : _accentColor,
            ),
          ),
        ],
      ),
    );
  }

  // ── Campo de texto ──
  Widget _buildCampoTexto() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _accentColor.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        enabled: !_juegoTerminado && !_juegoPerdido,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: 'Escribe un número (1-$_rangoMax)',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          prefixIcon: Icon(Icons.casino, color: _accentColor),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    setState(() => _controller.clear());
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 20,
          ),
        ),
        onSubmitted: (_) => _verificarAdivinanza(),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  // ── Botones de acción: Adivinar + Pista ──
  Widget _buildBotonesAccion() {
    return Row(
      children: [
        // Botón Adivinar
        Expanded(
          flex: 3,
          child: SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: (_juegoTerminado || _juegoPerdido)
                  ? null
                  : _verificarAdivinanza,
              style: ElevatedButton.styleFrom(
                backgroundColor: _juegoTerminado
                    ? const Color(0xFF00C853)
                    : (_juegoPerdido ? const Color(0xFFFF1744) : _accentColor),
                foregroundColor: Colors.white,
                disabledBackgroundColor: _juegoTerminado
                    ? const Color(0xFF00C853).withValues(alpha: 0.4)
                    : (_juegoPerdido
                          ? const Color(0xFFFF1744).withValues(alpha: 0.4)
                          : _accentColor.withValues(alpha: 0.4)),
                disabledForegroundColor: Colors.white70,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _juegoTerminado
                        ? Icons.emoji_events
                        : (_juegoPerdido
                              ? Icons.sentiment_very_dissatisfied
                              : Icons.check_circle_outline),
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _juegoTerminado
                        ? '¡Ganaste!'
                        : (_juegoPerdido ? 'Perdiste' : '¡Adivinar!'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(width: 10),

        // ── NIVEL 2: Botón de Pista ──
        Expanded(
          flex: 2,
          child: SizedBox(
            height: 56,
            child: OutlinedButton.icon(
              onPressed: (_pistaUsada || _juegoTerminado || _juegoPerdido)
                  ? null
                  : _usarPista,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF7C4DFF),
                side: BorderSide(
                  color: _pistaUsada
                      ? Colors.grey.shade300
                      : const Color(0xFF7C4DFF),
                  width: 2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                disabledForegroundColor: Colors.grey.shade400,
              ),
              icon: Icon(
                _pistaUsada ? Icons.lightbulb : Icons.lightbulb_outline,
                size: 22,
              ),
              label: Text(
                _pistaUsada ? 'Usada' : 'Pista',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── NIVEL 2: Historial de intentos con colores ──
  Widget _buildHistorial() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 180),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Icon(Icons.history, size: 20, color: _accentColor),
                const SizedBox(width: 8),
                Text(
                  'Historial de intentos (${_historial.length})',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _accentColor,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              itemCount: _historial.length,
              reverse: true,
              itemBuilder: (context, index) {
                final item = _historial[_historial.length - 1 - index];
                Color bgColor;
                Color textColor;
                IconData icono;
                String etiqueta;

                switch (item.resultado) {
                  case 'alto':
                    bgColor = const Color(0xFFFFEBEE);
                    textColor = const Color(0xFFFF1744);
                    icono = Icons.arrow_downward;
                    etiqueta = 'Muy alto';
                    break;
                  case 'bajo':
                    bgColor = const Color(0xFFE3F2FD);
                    textColor = const Color(0xFF2979FF);
                    icono = Icons.arrow_upward;
                    etiqueta = 'Muy bajo';
                    break;
                  case 'correcto':
                    bgColor = const Color(0xFFE8F5E9);
                    textColor = const Color(0xFF00C853);
                    icono = Icons.check_circle;
                    etiqueta = '¡Correcto!';
                    break;
                  default:
                    bgColor = Colors.grey.shade100;
                    textColor = Colors.grey;
                    icono = Icons.circle;
                    etiqueta = '';
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: textColor.withValues(alpha: 0.15),
                          child: Text(
                            '${_historial.length - index}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${item.numero}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const Spacer(),
                        Icon(icono, color: textColor, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          etiqueta,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── Botón reinicio animado ──
  Widget _buildBotonReinicio() {
    return TweenAnimationBuilder(
      duration: const Duration(milliseconds: 600),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, double value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: OutlinedButton.icon(
          onPressed: _iniciarJuego,
          style: OutlinedButton.styleFrom(
            foregroundColor: _accentColor,
            side: BorderSide(color: _accentColor, width: 2.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          icon: const Icon(Icons.replay_rounded, size: 24),
          label: const Text(
            '🔄 Jugar de nuevo',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
