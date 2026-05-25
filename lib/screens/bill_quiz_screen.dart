// lib/screens/bill_quiz_screen.dart
//
// Juego de preguntas sobre historia de billetes en Ecuador
// y consejos para detectar billetes falsos.

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';

// ══════════════════════════════════════════════════════════════════
//  MODELO DE PREGUNTA
// ══════════════════════════════════════════════════════════════════

enum QuizCategory { historia, consejos }

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final QuizCategory category;
  final String icon; // emoji representativo

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.category,
    required this.icon,
  });
}

// ══════════════════════════════════════════════════════════════════
//  BANCO DE PREGUNTAS
// ══════════════════════════════════════════════════════════════════

const List<QuizQuestion> _allQuestions = [

  // ── HISTORIA ──────────────────────────────────────────────────

  QuizQuestion(
    category: QuizCategory.historia,
    icon: '🏛️',
    question: '¿Cuál fue la moneda oficial de Ecuador antes de adoptar el dólar?',
    options: ['Sol peruano', 'Sucre', 'Peso ecuatoriano', 'Bolívar'],
    correctIndex: 1,
    explanation:
    'El Sucre fue la moneda oficial de Ecuador desde 1884 hasta el año 2000. '
        'Su nombre rindió homenaje al mariscal Antonio José de Sucre.',
  ),

  QuizQuestion(
    category: QuizCategory.historia,
    icon: '📅',
    question: '¿En qué año Ecuador adoptó el dólar estadounidense como moneda oficial?',
    options: ['1995', '1998', '2000', '2002'],
    correctIndex: 2,
    explanation:
    'Ecuador adoptó el dólar el 13 de marzo del 2000, durante el gobierno '
        'de Jamil Mahuad, como medida para estabilizar la economía tras la grave '
        'crisis financiera de finales de los 90.',
  ),

  QuizQuestion(
    category: QuizCategory.historia,
    icon: '💵',
    question: '¿A cuántos sucres equivalía 1 dólar al momento de la dolarización?',
    options: ['10.000', '15.000', '25.000', '50.000'],
    correctIndex: 2,
    explanation:
    'Al momento de la dolarización, el tipo de cambio fijo fue de '
        '25.000 sucres por cada dólar estadounidense.',
  ),

  QuizQuestion(
    category: QuizCategory.historia,
    icon: '👤',
    question: '¿Quién aparece en el billete de 1 dólar estadounidense?',
    options: ['Abraham Lincoln', 'George Washington', 'Thomas Jefferson', 'Alexander Hamilton'],
    correctIndex: 1,
    explanation:
    'El billete de 1 dólar muestra el retrato de George Washington, '
        'primer presidente de los Estados Unidos, en el anverso.',
  ),

  QuizQuestion(
    category: QuizCategory.historia,
    icon: '🏦',
    question: '¿Qué institución emite los billetes de dólar en circulación?',
    options: [
      'Banco Central del Ecuador',
      'Banco Mundial',
      'Reserva Federal de EE.UU. (Fed)',
      'Fondo Monetario Internacional'
    ],
    correctIndex: 2,
    explanation:
    'La Reserva Federal de los Estados Unidos (Fed) es el banco central '
        'encargado de emitir y controlar los billetes de dólar. '
        'Ecuador los usa pero no los emite.',
  ),

  QuizQuestion(
    category: QuizCategory.historia,
    icon: '🌎',
    question: '¿Cuántos países de América Latina usan el dólar como moneda oficial?',
    options: ['1', '2', '3', '4'],
    correctIndex: 2,
    explanation:
    'Tres países latinoamericanos usan el dólar: Ecuador, El Salvador y Panamá. '
        'Panamá lo usa desde 1904, siendo el primero en adoptarlo.',
  ),

  QuizQuestion(
    category: QuizCategory.historia,
    icon: '🎨',
    question: '¿Qué edificio aparece en el reverso del billete de 100 dólares?',
    options: ['Casa Blanca', 'Capitolio de EE.UU.', 'Independence Hall', 'Lincoln Memorial'],
    correctIndex: 2,
    explanation:
    'El reverso del billete de 100 dólares muestra el Independence Hall '
        '(Salón de la Independencia) en Filadelfia, donde se firmó la Declaración '
        'de Independencia de EE.UU.',
  ),

  QuizQuestion(
    category: QuizCategory.historia,
    icon: '🔢',
    question: '¿Cuántas denominaciones de billetes en dólares circulan en Ecuador?',
    options: ['4', '6', '7', '9'],
    correctIndex: 2,
    explanation:
    'Circulan 7 denominaciones: \$1, \$2, \$5, \$10, \$20, \$50 y \$100. '
        'El billete de \$2 es el más raro en circulación pero sigue siendo válido.',
  ),

  QuizQuestion(
    category: QuizCategory.historia,
    icon: '📜',
    question: '¿En qué año se imprimió por primera vez un billete de 100 dólares con el diseño moderno?',
    options: ['1990', '1996', '2013', '2017'],
    correctIndex: 2,
    explanation:
    'El billete de 100 dólares rediseñado con características de seguridad avanzadas '
        '(tinta que cambia de color, pluma y campana holográfica) fue lanzado en octubre de 2013.',
  ),

  QuizQuestion(
    category: QuizCategory.historia,
    icon: '🇪🇨',
    question: '¿Qué crisis motivó principalmente la dolarización en Ecuador?',
    options: [
      'Terremoto de 1999',
      'Guerra del Cenepa',
      'Crisis bancaria y devaluación del sucre',
      'Caída del precio del petróleo'
    ],
    correctIndex: 2,
    explanation:
    'La profunda crisis bancaria de 1999 provocó el congelamiento de cuentas '
        '(feriado bancario), hiperinflación y una devaluación masiva del sucre, '
        'lo que llevó al gobierno a adoptar el dólar en el año 2000.',
  ),

  // ── CONSEJOS PARA DETECTAR BILLETES FALSOS ────────────────────

  QuizQuestion(
    category: QuizCategory.consejos,
    icon: '💡',
    question: '¿Cuál es la primera prueba táctil que debes hacer a un billete?',
    options: [
      'Doblarlo para ver si se rompe',
      'Sentir el relieve de la tinta en el retrato',
      'Mojarlo para ver si el color se corre',
      'Olerlo para detectar tinta especial'
    ],
    correctIndex: 1,
    explanation:
    'La tinta del retrato en los billetes auténticos tiene relieve táctil '
        'perceptible con los dedos. Esto se debe al proceso de impresión calcográfica '
        'que no puede reproducirse fácilmente con impresoras comunes.',
  ),

  QuizQuestion(
    category: QuizCategory.consejos,
    icon: '🔆',
    question: '¿Qué verás al sostener un billete de \$20 o más frente a la luz?',
    options: [
      'El número de serie dorado',
      'La marca de agua con el retrato del personaje',
      'Un código QR oculto',
      'Las siglas "FED" en letras microscópicas'
    ],
    correctIndex: 1,
    explanation:
    'Al trasluz, los billetes de \$5 o más muestran una marca de agua '
        'con el retrato del mismo personaje que aparece en el anverso. '
        'Esta marca es parte del papel y no puede ser fotocopiada.',
  ),

  QuizQuestion(
    category: QuizCategory.consejos,
    icon: '🧵',
    question: '¿Qué es el hilo de seguridad en un billete?',
    options: [
      'Una franja metálica impresa en la superficie',
      'Una tira plástica embebida en el papel con texto microimpreso',
      'Un hilo de seda cosido en el borde',
      'Un código de barras invisible'
    ],
    correctIndex: 1,
    explanation:
    'El hilo de seguridad es una tira plástica embebida dentro del papel '
        'del billete. En luz UV brilla con un color específico según la denominación '
        'y tiene microimpresión con el valor del billete.',
  ),

  QuizQuestion(
    category: QuizCategory.consejos,
    icon: '🎨',
    question: '¿Qué característica tiene el número "100" en la esquina inferior derecha del billete de \$100?',
    options: [
      'Cambia de color dorado a verde al inclinar el billete',
      'Desaparece con luz UV',
      'Cambia de tamaño según el ángulo',
      'Solo es visible con lupa'
    ],
    correctIndex: 0,
    explanation:
    'El número "100" en la esquina inferior derecha usa tinta que cambia de color '
        '(color-shifting ink): al inclinar el billete cambia de color cobre/dorado '
        'a verde. Esta tinta es muy difícil de falsificar.',
  ),

  QuizQuestion(
    category: QuizCategory.consejos,
    icon: '🔍',
    question: '¿Qué es la microimpresión en un billete?',
    options: [
      'El número de serie pequeño',
      'Texto muy pequeño que solo se ve con lupa, integrado en el diseño',
      'Las marcas del banco central',
      'El código postal de la reserva federal'
    ],
    correctIndex: 1,
    explanation:
    'La microimpresión son palabras muy pequeñas integradas en zonas del billete '
        '(como el cuello del retrato o los bordes). En billetes falsos suelen aparecer '
        'borrosas o como una línea sin texto legible.',
  ),

  QuizQuestion(
    category: QuizCategory.consejos,
    icon: '📱',
    question: '¿Qué debes hacer si recibes un billete que sospechas es falso?',
    options: [
      'Devolverlo inmediatamente a quien te lo dio',
      'Destruirlo para evitar que circule',
      'Guardarlo y reportarlo a las autoridades o al banco',
      'Pasárselo a otra persona para no perder el dinero'
    ],
    correctIndex: 2,
    explanation:
    'Debes conservar el billete sin alterarlo y reportarlo a las autoridades '
        'o entregarlo en un banco. No debes devolverlo ni pasarlo a otros, '
        'ya que circular billetes falsos es un delito aunque no los hayas producido.',
  ),

  QuizQuestion(
    category: QuizCategory.consejos,
    icon: '🌟',
    question: '¿Qué elemento de seguridad tienen los billetes de \$100 lanzados desde 2013?',
    options: [
      'Chip RFID integrado',
      'Pluma y campana de la Libertad con efecto holográfico',
      'Tinta fluorescente en todo el billete',
      'Papel con fibras de oro'
    ],
    correctIndex: 1,
    explanation:
    'Los billetes de \$100 emitidos desde 2013 tienen una pluma y una campana '
        'de la Libertad en una banda holográfica azul. Al inclinar el billete, '
        'las imágenes se mueven de arriba a abajo y las campanas "aparecen".',
  ),

  QuizQuestion(
    category: QuizCategory.consejos,
    icon: '📄',
    question: '¿De qué material está hecho el papel de los billetes de dólar?',
    options: [
      '100% algodón',
      '75% algodón y 25% lino',
      '100% papel reciclado especial',
      'Polímero plástico'
    ],
    correctIndex: 1,
    explanation:
    'El papel de los billetes de dólar está compuesto por 75% algodón y 25% lino, '
        'lo que le da una textura y resistencia característica. '
        'Este papel no está a la venta para el público general.',
  ),

  QuizQuestion(
    category: QuizCategory.consejos,
    icon: '🖊️',
    question: '¿Qué detecta el bolígrafo marcador de billetes falsos?',
    options: [
      'La tinta magnética del billete',
      'El almidón en papel de celulosa (falsificaciones)',
      'La temperatura de la tinta',
      'El grosor del papel'
    ],
    correctIndex: 1,
    explanation:
    'El bolígrafo marcador reacciona con el almidón presente en el papel '
        'de celulosa común. En papel auténtico (algodón/lino) la marca es '
        'amarillo claro; en papel falso se vuelve oscura o negra.',
  ),

  QuizQuestion(
    category: QuizCategory.consejos,
    icon: '⚠️',
    question: '¿Cuál es una señal de alerta de que un billete podría ser falso?',
    options: [
      'Tener el número de serie con letras y números',
      'Bordes perfectamente rectos',
      'Colores planos sin variaciones, como impresión de tóner',
      'El papel se siente un poco rugoso'
    ],
    correctIndex: 2,
    explanation:
    'Los billetes falsificados con impresoras de tóner o láser tienen colores '
        'planos y uniformes, sin la variación de profundidad de la impresión '
        'calcográfica auténtica. El relieve táctil está ausente o es muy débil.',
  ),
];

// ══════════════════════════════════════════════════════════════════
//  PANTALLA DE SELECCIÓN DE MODO
// ══════════════════════════════════════════════════════════════════

class BillQuizScreen extends StatelessWidget {
  const BillQuizScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ────────────────────────────────────────
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.white, size: 20),
                  ),
                  const Expanded(
                    child: Text(
                      'Trivia de Billetes',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),

              const SizedBox(height: 24),

              // ── Banner ────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A1A3E), Color(0xFF2D1B69)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: Colors.amber.withOpacity(0.4), width: 1.5),
                ),
                child: Column(
                  children: [
                    const Text('🏦', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    const Text(
                      '¿Cuánto sabes sobre\nlos billetes?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_allQuestions.length} preguntas · Aprende jugando',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Elige una categoría',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // ── Modos ─────────────────────────────────────────
              _ModeCard(
                icon: '🏛️',
                title: 'Historia del billete',
                subtitle:
                'Aprende sobre la dolarización, el Sucre y curiosidades '
                    'de los billetes en Ecuador.',
                questionCount: _allQuestions
                    .where((q) => q.category == QuizCategory.historia)
                    .length,
                color: const Color(0xFF1E3A5F),
                accentColor: Colors.blue,
                onTap: () => _startQuiz(context, QuizCategory.historia),
              ),

              const SizedBox(height: 14),

              _ModeCard(
                icon: '🔍',
                title: 'Detectar billetes falsos',
                subtitle:
                'Aprende los consejos clave para verificar la autenticidad '
                    'de un billete con tus propios sentidos.',
                questionCount: _allQuestions
                    .where((q) => q.category == QuizCategory.consejos)
                    .length,
                color: const Color(0xFF1E3D1E),
                accentColor: Colors.greenAccent,
                onTap: () => _startQuiz(context, QuizCategory.consejos),
              ),

              const SizedBox(height: 14),

              _ModeCard(
                icon: '🎯',
                title: 'Modo completo',
                subtitle:
                'Mezcla de todas las preguntas. Pon a prueba todo '
                    'tu conocimiento sobre billetes.',
                questionCount: _allQuestions.length,
                color: const Color(0xFF3D1E1E),
                accentColor: Colors.amber,
                onTap: () => _startQuiz(context, null),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  void _startQuiz(BuildContext context, QuizCategory? category) {
    final List<QuizQuestion> questions;
    if (category == null) {
      questions = List<QuizQuestion>.from(_allQuestions)..shuffle(Random());
    } else {
      questions = _allQuestions
          .where((q) => q.category == category)
          .toList()
        ..shuffle(Random());
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _QuizGameScreen(questions: questions),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  PANTALLA DE JUEGO
// ══════════════════════════════════════════════════════════════════

class _QuizGameScreen extends StatefulWidget {
  final List<QuizQuestion> questions;
  const _QuizGameScreen({required this.questions});

  @override
  State<_QuizGameScreen> createState() => _QuizGameScreenState();
}

class _QuizGameScreenState extends State<_QuizGameScreen>
    with TickerProviderStateMixin {

  final TTSService _tts = TTSService();

  int    _currentIndex = 0;
  int    _score        = 0;
  int?   _selectedOption;
  bool   _answered     = false;
  int    _timeLeft     = 20;
  Timer? _timer;
  bool   _finished     = false;

  late AnimationController _bounceCtrl;
  late AnimationController _fadeCtrl;
  late Animation<double>   _bounceAnim;
  late Animation<double>   _fadeAnim;

  QuizQuestion get _current => widget.questions[_currentIndex];

  @override
  void initState() {
    super.initState();

    _bounceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _bounceAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
        CurvedAnimation(parent: _bounceCtrl, curve: Curves.elasticOut));

    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn));

    _startQuestion();
  }

  void _startQuestion() {
    _bounceCtrl.forward(from: 0);
    _fadeCtrl.forward(from: 0);
    _startTimer();
    _tts.speak(_current.question);
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = 20;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _timeLeft--);
      if (_timeLeft <= 0) {
        t.cancel();
        _handleTimeout();
      }
    });
  }

  void _handleTimeout() {
    setState(() {
      _answered = true;
      _selectedOption = null;
    });
    _tts.speak(
        'Tiempo agotado. La respuesta correcta era: '
            '${_current.options[_current.correctIndex]}. '
            '${_current.explanation}');
  }

  void _selectOption(int index) {
    if (_answered) return;
    _timer?.cancel();
    final correct = index == _current.correctIndex;
    setState(() {
      _selectedOption = index;
      _answered = true;
      if (correct) _score += _timeLeft > 10 ? 2 : 1;
    });
    if (correct) {
      _tts.speak('¡Correcto! ${_current.explanation}');
    } else {
      _tts.speak(
          'Incorrecto. La respuesta era: '
              '${_current.options[_current.correctIndex]}. '
              '${_current.explanation}');
    }
  }

  void _nextQuestion() {
    if (_currentIndex + 1 >= widget.questions.length) {
      setState(() => _finished = true);
      _tts.speak(
          'Quiz terminado. Obtuviste $_score puntos '
              'de ${widget.questions.length * 2} posibles.');
    } else {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
        _timeLeft = 20;
      });
      _startQuestion();
    }
  }

  Color _optionColor(int index) {
    if (!_answered) return const Color(0xFF1E1E2E);
    if (index == _current.correctIndex) return const Color(0xFF1B4332);
    if (index == _selectedOption) return const Color(0xFF4A1010);
    return const Color(0xFF1E1E2E).withOpacity(0.5);
  }

  Color _optionBorder(int index) {
    if (!_answered) return Colors.white12;
    if (index == _current.correctIndex) return Colors.greenAccent;
    if (index == _selectedOption) return Colors.redAccent;
    return Colors.white12;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bounceCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return _buildResultScreen();

    final progress = (_currentIndex + 1) / widget.questions.length;
    final timerColor = _timeLeft > 10
        ? Colors.greenAccent
        : _timeLeft > 5
        ? Colors.orange
        : Colors.redAccent;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: Column(
          children: [
            // ── Barra de progreso y puntaje ───────────────────
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close,
                        color: Colors.white54, size: 22),
                    padding: EdgeInsets.zero,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_currentIndex + 1} / ${widget.questions.length}',
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 12),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: Colors.amber.withOpacity(0.4)),
                              ),
                              child: Text(
                                '⭐ $_score pts',
                                style: const TextStyle(
                                    color: Colors.amber,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 5,
                            backgroundColor: Colors.white12,
                            valueColor: const AlwaysStoppedAnimation(
                                Colors.amber),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Categoría badge ───────────────────────
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _current.category ==
                                  QuizCategory.historia
                                  ? Colors.blue.withOpacity(0.2)
                                  : Colors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _current.category ==
                                    QuizCategory.historia
                                    ? Colors.blue.withOpacity(0.5)
                                    : Colors.greenAccent.withOpacity(0.5),
                              ),
                            ),
                            child: Text(
                              _current.category == QuizCategory.historia
                                  ? '🏛️  Historia'
                                  : '🔍  Detección',
                              style: TextStyle(
                                color: _current.category ==
                                    QuizCategory.historia
                                    ? Colors.blue[300]
                                    : Colors.greenAccent,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Spacer(),
                          // Temporizador
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: timerColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: timerColor.withOpacity(0.5)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.timer_outlined,
                                    color: timerColor, size: 14),
                                const SizedBox(width: 4),
                                Text(
                                  '$_timeLeft s',
                                  style: TextStyle(
                                    color: timerColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // ── Pregunta ──────────────────────────────
                      ScaleTransition(
                        scale: _bounceAnim,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1A2E),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Column(
                            children: [
                              Text(
                                _current.icon,
                                style: const TextStyle(fontSize: 36),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _current.question,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ── Opciones ──────────────────────────────
                      ...List.generate(
                        _current.options.length,
                            (i) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GestureDetector(
                            onTap: () => _selectOption(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: _optionColor(i),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: _optionBorder(i), width: 1.5),
                              ),
                              child: Row(
                                children: [
                                  // Letra de opción
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: !_answered
                                          ? Colors.white12
                                          : i == _current.correctIndex
                                          ? Colors.greenAccent
                                          .withOpacity(0.3)
                                          : i == _selectedOption
                                          ? Colors.redAccent
                                          .withOpacity(0.3)
                                          : Colors.white12,
                                    ),
                                    child: Center(
                                      child: Text(
                                        String.fromCharCode(65 + i), // A B C D
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _current.options[i],
                                      style: TextStyle(
                                        color: _answered &&
                                            i == _current.correctIndex
                                            ? Colors.greenAccent
                                            : _answered &&
                                            i == _selectedOption
                                            ? Colors.redAccent
                                            : Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  if (_answered &&
                                      i == _current.correctIndex)
                                    const Icon(Icons.check_circle,
                                        color: Colors.greenAccent,
                                        size: 18),
                                  if (_answered &&
                                      i == _selectedOption &&
                                      i != _current.correctIndex)
                                    const Icon(Icons.cancel,
                                        color: Colors.redAccent, size: 18),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // ── Explicación ───────────────────────────
                      if (_answered) ...[
                        const SizedBox(height: 8),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: (_selectedOption ==
                                _current.correctIndex ||
                                _selectedOption == null)
                                ? const Color(0xFF0F2A1B)
                                : const Color(0xFF2A0F0F),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: (_selectedOption ==
                                  _current.correctIndex ||
                                  _selectedOption == null)
                                  ? Colors.greenAccent.withOpacity(0.4)
                                  : Colors.redAccent.withOpacity(0.4),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedOption == _current.correctIndex
                                    ? '✅'
                                    : _selectedOption == null
                                    ? '⏰'
                                    : '❌',
                                style: const TextStyle(fontSize: 18),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _selectedOption ==
                                          _current.correctIndex
                                          ? '¡Correcto!'
                                          : _selectedOption == null
                                          ? 'Tiempo agotado'
                                          : 'Incorrecto',
                                      style: TextStyle(
                                        color: _selectedOption ==
                                            _current.correctIndex
                                            ? Colors.greenAccent
                                            : Colors.redAccent,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _current.explanation,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _nextQuestion,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              foregroundColor: Colors.black,
                              padding:
                              const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              _currentIndex + 1 < widget.questions.length
                                  ? 'Siguiente pregunta →'
                                  : 'Ver resultado',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Pantalla de resultado final ─────────────────────────────────
  Widget _buildResultScreen() {
    final total      = widget.questions.length;
    final maxScore   = total * 2;
    final percentage = (_score / maxScore * 100).round();

    String medal;
    String message;
    Color  color;

    if (percentage >= 80) {
      medal   = '🏆';
      message = '¡Excelente! Eres un experto en billetes.';
      color   = Colors.amber;
    } else if (percentage >= 60) {
      medal   = '🥈';
      message = '¡Muy bien! Tienes buen conocimiento.';
      color   = Colors.blue[300]!;
    } else if (percentage >= 40) {
      medal   = '🥉';
      message = 'No está mal, pero puedes mejorar.';
      color   = Colors.orange;
    } else {
      medal   = '📚';
      message = 'Sigue practicando para mejorar.';
      color   = Colors.redAccent;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // ── Trofeo ────────────────────────────────────────
              Text(medal, style: const TextStyle(fontSize: 72)),
              const SizedBox(height: 16),

              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // ── Estadísticas ──────────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(16),
                  border:
                  Border.all(color: color.withOpacity(0.4), width: 1.5),
                ),
                child: Column(
                  children: [
                    _StatRow(
                        label: 'Puntuación',
                        value: '$_score / $maxScore pts',
                        color: color),
                    const Divider(color: Colors.white12, height: 20),
                    _StatRow(
                        label: 'Porcentaje',
                        value: '$percentage%',
                        color: color),
                    const Divider(color: Colors.white12, height: 20),
                    _StatRow(
                        label: 'Preguntas',
                        value: '$total respondidas',
                        color: Colors.white70),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Acciones ──────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const BillQuizScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.refresh),
                  label: const Text(
                    'Jugar de nuevo',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    side: const BorderSide(color: Colors.white24),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('Volver al inicio',
                      style: TextStyle(fontSize: 15)),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
//  WIDGETS AUXILIARES
// ══════════════════════════════════════════════════════════════════

class _ModeCard extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final int questionCount;
  final Color color;
  final Color accentColor;
  final VoidCallback onTap;

  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.questionCount,
    required this.color,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accentColor.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 36)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.55),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$questionCount preguntas',
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                color: accentColor.withOpacity(0.7), size: 16),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatRow(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white54, fontSize: 13)),
        Text(value,
            style: TextStyle(
                color: color, fontSize: 15, fontWeight: FontWeight.bold)),
      ],
    );
  }
}