import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';

void main() => runApp(const DSUApp());

// ─── App ───────────────────────────────────────────────────────────────────
class DSUApp extends StatelessWidget {
  const DSUApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DSU Playground',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF378ADD),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF378ADD),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

// ─── Colour palette (cycles for any n) ────────────────────────────────────
const List<_ComponentColor> kColors = [
  _ComponentColor(Color(0xFFE6F1FB), Color(0xFF378ADD), Color(0xFF0C447C)),
  _ComponentColor(Color(0xFFE1F5EE), Color(0xFF1D9E75), Color(0xFF085041)),
  _ComponentColor(Color(0xFFFAEEDA), Color(0xFFBA7517), Color(0xFF633806)),
  _ComponentColor(Color(0xFFFBEAF0), Color(0xFFD4537E), Color(0xFF72243E)),
  _ComponentColor(Color(0xFFEEEDFE), Color(0xFF7F77DD), Color(0xFF3C3489)),
  _ComponentColor(Color(0xFFFAECE7), Color(0xFFD85A30), Color(0xFF993C1D)),
  _ComponentColor(Color(0xFFEAF3DE), Color(0xFF639922), Color(0xFF27500A)),
  _ComponentColor(Color(0xFFFCEBEB), Color(0xFFE24B4A), Color(0xFF501313)),
];

class _ComponentColor {
  final Color bg, border, text;
  const _ComponentColor(this.bg, this.border, this.text);
}

_ComponentColor colorFor(int compIndex) =>
    kColors[compIndex.abs() % kColors.length];

// ─── DSU logic ─────────────────────────────────────────────────────────────
class DSU {
  late List<int> parent;
  late List<int> rank;

  DSU(int n) {
    parent = List.generate(n, (i) => i);
    rank = List.filled(n, 0);
  }

  int find(int x) {
    if (parent[x] != x) parent[x] = find(parent[x]);
    return parent[x];
  }

  bool union(int a, int b) {
    int ra = find(a), rb = find(b);
    if (ra == rb) return false;
    if (rank[ra] < rank[rb]) {
      int tmp = ra;
      ra = rb;
      rb = tmp;
    }
    parent[rb] = ra;
    if (rank[ra] == rank[rb]) rank[ra]++;
    return true;
  }

  int get n => parent.length;
}

// ─── Setup Screen ──────────────────────────────────────────────────────────
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _controller = TextEditingController(text: '6');
  final _focusNode = FocusNode();
  int _nodeCount = 6;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String val) {
    final n = int.tryParse(val);
    setState(() {
      if (val.isEmpty) {
        _error = 'Enter a number';
        _nodeCount = 0;
      } else if (n == null || n < 2) {
        _error = 'Minimum 2 nodes';
        _nodeCount = 0;
      } else {
        _error = null;
        _nodeCount = n;
      }
    });
  }

  void _increment() {
    final next = _nodeCount < 2 ? 2 : _nodeCount + 1;
    _controller.text = '$next';
    _onChanged('$next');
  }

  void _decrement() {
    if (_nodeCount <= 2) return;
    final next = _nodeCount - 1;
    _controller.text = '$next';
    _onChanged('$next');
  }

  void _startGame() {
    if (_nodeCount >= 2 && _error == null) {
      FocusScope.of(context).unfocus();
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => GameScreen(nodeCount: _nodeCount)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final canStart = _nodeCount >= 2 && _error == null;
    final previewCount = min(_nodeCount, 20);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Title
                Text(
                  'DSU Playground',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Disjoint Set Union — interactive dry run',
                  style: TextStyle(
                    fontSize: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 40),

                // ── Input label
                Text(
                  'How many nodes?',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),

                // ── Counter row: − [input] +
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _RoundIconButton(
                      icon: Icons.remove,
                      enabled: _nodeCount > 2,
                      onTap: _decrement,
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 100,
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(5),
                        ],
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                        decoration: InputDecoration(
                          errorText: _error,
                          errorStyle: TextStyle(
                            fontSize: 11,
                            color: scheme.error,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 8,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: scheme.outline.withOpacity(0.4),
                              width: 0.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: scheme.primary,
                              width: 1.5,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: scheme.error,
                              width: 1,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: scheme.error,
                              width: 1.5,
                            ),
                          ),
                          filled: true,
                          fillColor: scheme.surfaceContainerLowest,
                        ),
                        onChanged: _onChanged,
                        onSubmitted: (_) => _startGame(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _RoundIconButton(
                      icon: Icons.add,
                      enabled: true,
                      onTap: _increment,
                    ),
                  ],
                ),

                const SizedBox(height: 6),
                Text(
                  'Minimum 2 nodes. Type any number you like.',
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),

                // ── Preview dots
                if (_nodeCount >= 2) ...[
                  const SizedBox(height: 28),
                  Text(
                    'Preview',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...List.generate(previewCount, (i) {
                        final c = colorFor(i);
                        return Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: c.bg,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.border, width: 2),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$i',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: c.text,
                            ),
                          ),
                        );
                      }),
                      if (_nodeCount > 20)
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '+${_nodeCount - 20}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],

                const SizedBox(height: 32),

                // ── Start button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: canStart ? _startGame : null,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Start Game',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Small icon button used in setup ──────────────────────────────────────
class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  const _RoundIconButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 44,
        height: 44,
        margin: const EdgeInsets.only(top: 7),
        decoration: BoxDecoration(
          color: enabled
              ? scheme.surfaceContainerHighest
              : scheme.surfaceContainerHighest.withOpacity(0.4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: scheme.outlineVariant.withOpacity(enabled ? 1.0 : 0.4),
            width: 0.5,
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled
              ? scheme.onSurfaceVariant
              : scheme.onSurfaceVariant.withOpacity(0.3),
        ),
      ),
    );
  }
}

// ─── Game Screen ───────────────────────────────────────────────────────────
enum GameMode { union, find }

class _LogEntry {
  final String prefix;
  final String message;
  _LogEntry(this.prefix, this.message);
}

class GameScreen extends StatefulWidget {
  final int nodeCount;
  const GameScreen({super.key, required this.nodeCount});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late DSU _dsu;
  GameMode _mode = GameMode.union;
  List<int> _selected = [];
  final List<(int, int)> _edges = [];
  Map<int, int> _compColorIndex = {};
  int _colorCounter = 0;
  final List<_LogEntry> _log = [];
  Set<int> _flashingNodes = {};

  final Map<int, Offset> _positions = {};
  Size _canvasSize = const Size(360, 300);

  // Adaptive node radius
  double get _nodeRadius {
    final n = widget.nodeCount;
    if (n <= 10) return 28.0;
    if (n <= 20) return 22.0;
    if (n <= 40) return 17.0;
    if (n <= 80) return 13.0;
    return 10.0;
  }

  double get _canvasHeight {
    final n = widget.nodeCount;
    if (n <= 12) return 260.0;
    if (n <= 30) return 340.0;
    if (n <= 60) return 440.0;
    return 560.0;
  }

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _dsu = DSU(widget.nodeCount);
    _selected = [];
    _edges.clear();
    _compColorIndex = {for (int i = 0; i < widget.nodeCount; i++) i: i};
    _colorCounter = widget.nodeCount;
    _log.clear();
    _log.add(
      _LogEntry(
        '🚀 Reset. ',
        '${widget.nodeCount} nodes, each in its own set.',
      ),
    );
    _flashingNodes = {};
    _computePositions();
  }

  void _computePositions() {
    final n = widget.nodeCount;
    _positions.clear();
    final w = _canvasSize.width;
    final h = _canvasSize.height;
    final r = _nodeRadius;

    if (n <= 6) {
      final topCount = (n / 2).ceil();
      final botCount = n - topCount;
      for (int i = 0; i < topCount; i++) {
        _positions[i] = Offset((w / (topCount + 1)) * (i + 1), h * 0.30);
      }
      for (int i = 0; i < botCount; i++) {
        _positions[topCount + i] = Offset(
          (w / (botCount + 1)) * (i + 1),
          h * 0.72,
        );
      }
    } else if (n <= 20) {
      // Circle
      final cx = w / 2, cy = h / 2;
      final circR = min(w, h) * 0.38;
      for (int i = 0; i < n; i++) {
        final angle = 2 * pi * i / n - pi / 2;
        _positions[i] = Offset(
          cx + circR * cos(angle),
          cy + circR * sin(angle),
        );
      }
    } else if (n <= 50) {
      // Double concentric rings
      final inner = (n * 0.45).round();
      final outer = n - inner;
      final cx = w / 2, cy = h / 2;
      final r1 = min(w, h) * 0.22;
      final r2 = min(w, h) * 0.42;
      for (int i = 0; i < inner; i++) {
        final a = 2 * pi * i / inner - pi / 2;
        _positions[i] = Offset(cx + r1 * cos(a), cy + r1 * sin(a));
      }
      for (int i = 0; i < outer; i++) {
        final a = 2 * pi * i / outer - pi / 2;
        _positions[inner + i] = Offset(cx + r2 * cos(a), cy + r2 * sin(a));
      }
    } else {
      // Grid
      final cols = max(5, sqrt(n * (w / h)).ceil());
      final rows = (n / cols).ceil();
      final cellW = w / cols;
      final cellH = h / rows;
      for (int i = 0; i < n; i++) {
        _positions[i] = Offset(
          cellW * (i % cols) + cellW / 2,
          cellH * (i ~/ cols) + cellH / 2,
        );
      }
    }

    // Clamp inside canvas
    final pad = r + 4;
    for (final key in _positions.keys) {
      final p = _positions[key]!;
      _positions[key] = Offset(
        p.dx.clamp(pad, w - pad),
        p.dy.clamp(pad, h - pad),
      );
    }
  }

  _ComponentColor _colorOf(int node) =>
      colorFor(_compColorIndex[_dsu.find(node)] ?? 0);

  void _flashNodes(List<int> nodes) {
    setState(() => _flashingNodes = nodes.toSet());
    Future.delayed(
      const Duration(milliseconds: 500),
      () => mounted ? setState(() => _flashingNodes = {}) : null,
    );
  }

  void _handleNodeTap(int i) {
    if (_mode == GameMode.union) {
      if (_selected.contains(i)) {
        setState(() => _selected = []);
        return;
      }
      if (_selected.isEmpty) {
        setState(() => _selected = [i]);
        return;
      }
      final a = _selected[0], b = i;
      final ra = _dsu.find(a), rb = _dsu.find(b);
      if (ra == rb) {
        _log.add(
          _LogEntry('Union($a, $b): ', 'Already in same set! Root = $ra'),
        );
        _flashNodes([a, b]);
      } else {
        _dsu.union(a, b);
        final nr = _dsu.find(a);
        _compColorIndex[nr] = _compColorIndex[nr] ?? _colorCounter++;
        _compColorIndex.remove(ra == nr ? rb : ra);
        _edges.add((a, b));
        _log.add(_LogEntry('Union($a, $b): ', 'Merged! New root = $nr'));
        _flashNodes([a, b]);
      }
      setState(() => _selected = []);
    } else {
      final root = _dsu.find(i);
      _log.add(_LogEntry('Find($i): ', 'Root = $root'));
      setState(() => _selected = [i, root]);
      _flashNodes([i, root]);
      Future.delayed(
        const Duration(milliseconds: 1200),
        () => mounted ? setState(() => _selected = []) : null,
      );
    }
  }

  void _toggleMode() => setState(() {
    _mode = _mode == GameMode.union ? GameMode.find : GameMode.union;
    _selected = [];
  });

  String get _hintText {
    if (_mode == GameMode.union) {
      return _selected.isEmpty
          ? 'Tap two nodes to union them.'
          : 'Node ${_selected[0]} selected — tap another node.';
    }
    return 'Tap any node to find its root.';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            Text(
              'DSU — ${widget.nodeCount} nodes',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(width: 10),
            _ModePill(mode: _mode),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _toggleMode,
            child: Text(
              _mode == GameMode.union ? 'Find mode' : 'Union mode',
              style: TextStyle(fontSize: 12, color: scheme.primary),
            ),
          ),
          IconButton(
            tooltip: 'Reset',
            icon: Icon(Icons.refresh, size: 20, color: scheme.error),
            onPressed: () => setState(_reset),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _hintText,
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 10),

              // Canvas
              LayoutBuilder(
                builder: (ctx, constraints) {
                  final w = constraints.maxWidth;
                  final h = _canvasHeight;
                  if ((_canvasSize.width - w).abs() > 1) {
                    _canvasSize = Size(w, h);
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => setState(_computePositions),
                    );
                  }
                  return _buildCanvas(w, h, scheme);
                },
              ),

              const SizedBox(height: 16),

              // State table — always horizontally scrollable
              _SectionLabel('Internal state'),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: _StateTable(dsu: _dsu, compColorIndex: _compColorIndex),
              ),

              const SizedBox(height: 16),
              _SectionLabel('Action log'),
              const SizedBox(height: 6),
              _LogPanel(log: _log),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCanvas(double w, double h, ColorScheme scheme) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withOpacity(0.5),
          width: 0.5,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _EdgePainter(
                positions: _positions,
                edges: _edges,
                dsu: _dsu,
                compColorIndex: _compColorIndex,
              ),
            ),
          ),
          ..._positions.entries.map((e) {
            final i = e.key;
            return Positioned(
              left: e.value.dx - _nodeRadius,
              top: e.value.dy - _nodeRadius,
              child: _NodeWidget(
                index: i,
                radius: _nodeRadius,
                color: _colorOf(i),
                isSelected: _selected.contains(i),
                isFlashing: _flashingNodes.contains(i),
                onTap: () => _handleNodeTap(i),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─── Edge Painter ──────────────────────────────────────────────────────────
class _EdgePainter extends CustomPainter {
  final Map<int, Offset> positions;
  final List<(int, int)> edges;
  final DSU dsu;
  final Map<int, int> compColorIndex;

  const _EdgePainter({
    required this.positions,
    required this.edges,
    required this.dsu,
    required this.compColorIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Solid union edges
    for (final (a, b) in edges) {
      final pa = positions[a], pb = positions[b];
      if (pa == null || pb == null) continue;
      final col = colorFor(compColorIndex[dsu.find(a)] ?? 0);
      canvas.drawLine(
        pa,
        pb,
        Paint()
          ..color = col.border.withOpacity(0.7)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
    }

    // Dashed parent pointers
    final dashPaint = Paint()
      ..color = Colors.grey.withOpacity(0.28)
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < dsu.n; i++) {
      if (dsu.parent[i] == i) continue;
      final pa = positions[i], pb = positions[dsu.parent[i]];
      if (pa == null || pb == null) continue;
      _drawDashed(canvas, pa, pb, dashPaint);
    }
  }

  void _drawDashed(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    const d = 4.0, g = 3.0;
    final dx = p2.dx - p1.dx, dy = p2.dy - p1.dy;
    final len = sqrt(dx * dx + dy * dy);
    if (len == 0) return;
    final ux = dx / len, uy = dy / len;
    double t = 0;
    bool draw = true;
    while (t < len) {
      final e = min(t + (draw ? d : g), len);
      if (draw) {
        canvas.drawLine(
          Offset(p1.dx + ux * t, p1.dy + uy * t),
          Offset(p1.dx + ux * e, p1.dy + uy * e),
          paint,
        );
      }
      t = e;
      draw = !draw;
    }
  }

  @override
  bool shouldRepaint(_EdgePainter old) => true;
}

// ─── Node Widget ───────────────────────────────────────────────────────────
class _NodeWidget extends StatefulWidget {
  final int index;
  final double radius;
  final _ComponentColor color;
  final bool isSelected;
  final bool isFlashing;
  final VoidCallback onTap;

  const _NodeWidget({
    required this.index,
    required this.radius,
    required this.color,
    required this.isSelected,
    required this.isFlashing,
    required this.onTap,
  });

  @override
  State<_NodeWidget> createState() => _NodeWidgetState();
}

class _NodeWidgetState extends State<_NodeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _anim = Tween(
      begin: 1.0,
      end: 0.15,
    ).chain(CurveTween(curve: Curves.easeInOut)).animate(_ctrl);
  }

  @override
  void didUpdateWidget(_NodeWidget old) {
    super.didUpdateWidget(old);
    if (widget.isFlashing && !old.isFlashing) {
      _ctrl.forward(from: 0).then((_) => _ctrl.reverse());
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.radius * 2;
    final fontSize = (widget.radius * 0.55).clamp(8.0, 16.0);

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, __) => AnimatedScale(
          scale: widget.isSelected ? 1.14 : 1.0,
          duration: const Duration(milliseconds: 140),
          child: Opacity(
            opacity: _ctrl.isAnimating ? _anim.value : 1.0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.bg,
                border: Border.all(
                  color: widget.isSelected
                      ? const Color(0xFF378ADD)
                      : widget.color.border,
                  width: widget.isSelected ? 2.5 : 1.8,
                ),
                boxShadow: widget.isSelected
                    ? [
                        BoxShadow(
                          color: const Color(0xFF378ADD).withOpacity(0.35),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                    : [],
              ),
              alignment: Alignment.center,
              child: Text(
                '${widget.index}',
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                  color: widget.color.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── State Table ───────────────────────────────────────────────────────────
class _StateTable extends StatelessWidget {
  final DSU dsu;
  final Map<int, int> compColorIndex;

  const _StateTable({required this.dsu, required this.compColorIndex});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final n = dsu.n;
    final cellW = n <= 12 ? 44.0 : (n <= 24 ? 36.0 : 30.0);
    const labelW = 58.0;

    Widget hdr(String t) => Container(
      width: cellW,
      padding: const EdgeInsets.symmetric(vertical: 5),
      color: scheme.surfaceContainerHighest.withOpacity(0.5),
      alignment: Alignment.center,
      child: Text(
        t,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );

    Widget cell(String t) => Container(
      width: cellW,
      padding: const EdgeInsets.symmetric(vertical: 5),
      alignment: Alignment.center,
      child: Text(t, style: TextStyle(fontSize: 11, color: scheme.onSurface)),
    );

    Widget lbl(String t) => Container(
      width: labelW,
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 6),
      color: scheme.surfaceContainerHighest.withOpacity(0.5),
      alignment: Alignment.centerLeft,
      child: Text(
        t,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );

    final divider = Divider(
      height: 0,
      thickness: 0.5,
      color: scheme.outlineVariant.withOpacity(0.4),
    );

    Widget rootBadge(int i) {
      final root = dsu.find(i);
      final col = colorFor(compColorIndex[root] ?? 0);
      return Container(
        width: cellW,
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        alignment: Alignment.center,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: col.bg,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: col.border, width: 0.5),
          ),
          child: Text(
            '$root',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: col.text,
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: scheme.outlineVariant.withOpacity(0.5),
          width: 0.5,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [lbl('Node'), ...List.generate(n, (i) => hdr('$i'))]),
          divider,
          Row(
            children: [
              lbl('Parent'),
              ...List.generate(n, (i) => cell('${dsu.parent[i]}')),
            ],
          ),
          divider,
          Row(
            children: [
              lbl('Rank'),
              ...List.generate(n, (i) => cell('${dsu.rank[i]}')),
            ],
          ),
          divider,
          Row(
            children: [lbl('Root'), ...List.generate(n, (i) => rootBadge(i))],
          ),
        ],
      ),
    );
  }
}

// ─── Log Panel ─────────────────────────────────────────────────────────────
class _LogPanel extends StatelessWidget {
  final List<_LogEntry> log;
  const _LogPanel({required this.log});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(maxHeight: 150),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: scheme.outlineVariant.withOpacity(0.5),
          width: 0.5,
        ),
      ),
      child: ListView.separated(
        reverse: true,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        itemCount: log.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          thickness: 0.5,
          color: scheme.outlineVariant.withOpacity(0.3),
        ),
        itemBuilder: (_, i) {
          final e = log[log.length - 1 - i];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: RichText(
              text: TextSpan(
                style: TextStyle(fontSize: 12, color: scheme.onSurface),
                children: [
                  TextSpan(
                    text: e.prefix,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  TextSpan(text: e.message),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Shared helpers ────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

class _ModePill extends StatelessWidget {
  final GameMode mode;
  const _ModePill({required this.mode});
  @override
  Widget build(BuildContext context) {
    final isUnion = mode == GameMode.union;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: isUnion ? const Color(0xFFE6F1FB) : const Color(0xFFE1F5EE),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        isUnion ? 'Union mode' : 'Find mode',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: isUnion ? const Color(0xFF0C447C) : const Color(0xFF085041),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════
// App Root
// ══════════════════════════════════════════════════════════
class GraphVisualizerApp extends StatelessWidget {
  const GraphVisualizerApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Graph Traversal Visualizer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0E0E0C),
        colorScheme: const ColorScheme.dark(
          surface: Color(0xFF141412),
          primary: Color(0xFF3B82F6),
        ),
        fontFamily: 'monospace',
      ),
      home: const GraphVisualizerScreen(),
    );
  }
}

// ══════════════════════════════════════════════════════════
// Data Models
// ══════════════════════════════════════════════════════════
class GraphNode {
  final int id;
  final String label;
  Offset position; // normalised 0..1
  GraphNode({required this.id, required this.label, required this.position});
}

class GraphEdge {
  final int u, v, weight;
  const GraphEdge({required this.u, required this.v, required this.weight});
}

enum NodeState { idle, source, inStack, current, visited, topoFinished, queued }

enum Algorithm { bfs, dfs, dijkstra, topo }

// ══════════════════════════════════════════════════════════
// Main Screen
// ══════════════════════════════════════════════════════════
class GraphVisualizerScreen extends StatefulWidget {
  const GraphVisualizerScreen({super.key});
  @override
  State<GraphVisualizerScreen> createState() => _GraphVisualizerScreenState();
}

class _GraphVisualizerScreenState extends State<GraphVisualizerScreen> {
  Algorithm _algo = Algorithm.bfs;
  List<GraphNode> _nodes = [];
  List<GraphEdge> _edges = [];
  int _source = 0;

  _VizState? _vizState;
  int _stepCount = 0;
  Timer? _autoTimer;
  bool _isRunning = false;
  int? _draggingNode;
  final List<String> _log = [];
  double _speedMs = 700;

  @override
  void initState() {
    super.initState();
    _buildDefaultGraph();
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    super.dispose();
  }

  // ── Graph Builders ─────────────────────────────────────
  void _buildDefaultGraph() {
    _nodes = [
      GraphNode(id: 0, label: 'A', position: const Offset(0.18, 0.20)),
      GraphNode(id: 1, label: 'B', position: const Offset(0.48, 0.10)),
      GraphNode(id: 2, label: 'C', position: const Offset(0.80, 0.20)),
      GraphNode(id: 3, label: 'D', position: const Offset(0.10, 0.52)),
      GraphNode(id: 4, label: 'E', position: const Offset(0.38, 0.48)),
      GraphNode(id: 5, label: 'F', position: const Offset(0.68, 0.48)),
      GraphNode(id: 6, label: 'G', position: const Offset(0.88, 0.58)),
      GraphNode(id: 7, label: 'H', position: const Offset(0.22, 0.80)),
      GraphNode(id: 8, label: 'I', position: const Offset(0.55, 0.78)),
      GraphNode(id: 9, label: 'J', position: const Offset(0.82, 0.82)),
    ];
    _edges = const [
      GraphEdge(u: 0, v: 1, weight: 4),
      GraphEdge(u: 0, v: 3, weight: 2),
      GraphEdge(u: 1, v: 2, weight: 5),
      GraphEdge(u: 1, v: 4, weight: 3),
      GraphEdge(u: 2, v: 5, weight: 2),
      GraphEdge(u: 2, v: 6, weight: 7),
      GraphEdge(u: 3, v: 4, weight: 1),
      GraphEdge(u: 3, v: 7, weight: 6),
      GraphEdge(u: 4, v: 5, weight: 4),
      GraphEdge(u: 4, v: 8, weight: 2),
      GraphEdge(u: 5, v: 6, weight: 3),
      GraphEdge(u: 5, v: 8, weight: 1),
      GraphEdge(u: 6, v: 9, weight: 4),
      GraphEdge(u: 7, v: 8, weight: 3),
      GraphEdge(u: 8, v: 9, weight: 5),
    ];
    _source = 0;
    _resetViz();
  }

  // Pre-built directed DAG for Topo Sort
  void _buildTopoGraph() {
    _nodes = [
      GraphNode(id: 0, label: 'A', position: const Offset(0.12, 0.50)),
      GraphNode(id: 1, label: 'B', position: const Offset(0.30, 0.20)),
      GraphNode(id: 2, label: 'C', position: const Offset(0.30, 0.75)),
      GraphNode(id: 3, label: 'D', position: const Offset(0.52, 0.35)),
      GraphNode(id: 4, label: 'E', position: const Offset(0.52, 0.70)),
      GraphNode(id: 5, label: 'F', position: const Offset(0.72, 0.20)),
      GraphNode(id: 6, label: 'G', position: const Offset(0.72, 0.60)),
      GraphNode(id: 7, label: 'H', position: const Offset(0.88, 0.40)),
    ];
    _edges = const [
      GraphEdge(u: 0, v: 1, weight: 1),
      GraphEdge(u: 0, v: 2, weight: 1),
      GraphEdge(u: 1, v: 3, weight: 1),
      GraphEdge(u: 2, v: 4, weight: 1),
      GraphEdge(u: 3, v: 5, weight: 1),
      GraphEdge(u: 3, v: 6, weight: 1),
      GraphEdge(u: 4, v: 6, weight: 1),
      GraphEdge(u: 5, v: 7, weight: 1),
      GraphEdge(u: 6, v: 7, weight: 1),
    ];
    _source = 0;
    _resetViz();
  }

  void _buildRandomGraph() {
    _stopAuto();
    final rng = Random();
    const labels = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final n = 8 + rng.nextInt(4);
    final newNodes = <GraphNode>[];
    const margin = 0.12;

    for (int i = 0; i < n; i++) {
      int tries = 0;
      late Offset pos;
      bool ok;
      do {
        pos = Offset(
          margin + rng.nextDouble() * (1 - 2 * margin),
          margin + rng.nextDouble() * (1 - 2 * margin),
        );
        ok = newNodes.every((nd) => (nd.position - pos).distance > 0.18);
        tries++;
      } while (!ok && tries < 80);
      newNodes.add(GraphNode(id: i, label: labels[i], position: pos));
    }

    final newEdges = <GraphEdge>[];
    final addedKeys = <String>{};

    if (_algo == Algorithm.topo) {
      // Build a random DAG: edges go from lower to higher index only
      for (int i = 0; i < n; i++) {
        final candidates = List.generate(n, (j) => j)
          ..removeWhere((j) => j <= i)
          ..sort(
            (a, b) => (newNodes[a].position - newNodes[i].position).distance
                .compareTo(
                  (newNodes[b].position - newNodes[i].position).distance,
                ),
          );
        for (final j in candidates.take(2)) {
          final key = '$i-$j';
          if (!addedKeys.contains(key)) {
            addedKeys.add(key);
            newEdges.add(GraphEdge(u: i, v: j, weight: 1));
          }
        }
      }
    } else {
      // Undirected graph
      void addEdge(int u, int v) {
        final key = '${min(u, v)}-${max(u, v)}';
        if (!addedKeys.contains(key)) {
          addedKeys.add(key);
          newEdges.add(GraphEdge(u: u, v: v, weight: 1 + rng.nextInt(9)));
        }
      }

      for (int i = 0; i < n; i++) {
        final sorted = List.generate(n, (j) => j)
          ..removeWhere((j) => j == i)
          ..sort(
            (a, b) => (newNodes[a].position - newNodes[i].position).distance
                .compareTo(
                  (newNodes[b].position - newNodes[i].position).distance,
                ),
          );
        addEdge(i, sorted[0]);
        addEdge(i, sorted[1]);
      }
      // Ensure connectivity
      final adj = List.generate(n, (_) => <int>[]);
      for (final e in newEdges) {
        adj[e.u].add(e.v);
        adj[e.v].add(e.u);
      }
      final vis = List.filled(n, false);
      void dfs(int node) {
        vis[node] = true;
        for (final nb in adj[node]) {
          if (!vis[nb]) dfs(nb);
        }
      }

      dfs(0);
      for (int i = 0; i < n; i++) {
        if (!vis[i]) {
          final key = '${min(0, i)}-${max(0, i)}';
          if (!addedKeys.contains(key)) {
            addedKeys.add(key);
            newEdges.add(GraphEdge(u: 0, v: i, weight: 1 + rng.nextInt(9)));
          }
          dfs(i);
        }
      }
    }

    setState(() {
      _nodes = newNodes;
      _edges = newEdges;
      _source = 0;
    });
    _resetViz();
  }

  // ── Viz Control ────────────────────────────────────────
  void _resetViz() {
    _stopAuto();
    setState(() {
      _vizState = null;
      _stepCount = 0;
      _log.clear();
    });
  }

  bool get _isDirected => _algo == Algorithm.topo;

  void _initViz() {
    final n = _nodes.length;
    final adjDir = List.generate(n, (_) => <({int v, int w})>[]);
    final adjUndir = List.generate(n, (_) => <({int v, int w})>[]);
    for (final e in _edges) {
      adjDir[e.u].add((v: e.v, w: e.weight));
      adjUndir[e.u].add((v: e.v, w: e.weight));
      adjUndir[e.v].add((v: e.u, w: e.weight));
    }
    switch (_algo) {
      case Algorithm.bfs:
        _vizState = _BFSState(n: n, source: _source, adj: adjUndir);
      case Algorithm.dfs:
        _vizState = _DFSState(n: n, source: _source, adj: adjUndir);
      case Algorithm.dijkstra:
        _vizState = _DijkstraState(n: n, source: _source, adj: adjUndir);
      case Algorithm.topo:
        _vizState = _TopoState(n: n, adj: adjDir);
    }
  }

  void _stepOnce() {
    setState(() {
      if (_vizState == null) _initViz();
      if (_vizState!.done) return;
      _stepCount++;
      final logLine = _vizState!.step(_nodes);
      if (logLine.isNotEmpty) _log.add(logLine);
    });
  }

  void _runAuto() {
    if (_isRunning) {
      _stopAuto();
      return;
    }
    if (_vizState == null) _initViz();
    setState(() => _isRunning = true);
    void tick() {
      if (_vizState == null || _vizState!.done) {
        _stopAuto();
        return;
      }
      _stepOnce();
      _autoTimer = Timer(
        Duration(milliseconds: (1600 - _speedMs).round()),
        tick,
      );
    }

    tick();
  }

  void _stopAuto() {
    _autoTimer?.cancel();
    _autoTimer = null;
    setState(() => _isRunning = false);
  }

  int? _nodeAt(Offset local, Size size) {
    final r = min(size.width, size.height) * 0.045;
    for (final n in _nodes) {
      final pos = Offset(
        n.position.dx * size.width,
        n.position.dy * size.height,
      );
      if ((pos - local).distance < r) return n.id;
    }
    return null;
  }

  // ── Build ──────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0E0C),
      body: Column(
        children: [
          _buildHeader(),
          _buildControls(),
          if (_algo == Algorithm.topo) _buildTopoStrip(),
          Expanded(
            child: Row(
              children: [
                Expanded(child: _buildCanvas()),
                _buildSidebar(),
              ],
            ),
          ),
          _buildStatusBar(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFF2A2A28), width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'GRAPH TRAVERSAL DRY-RUN',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.3,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                _algo == Algorithm.topo
                    ? 'Directed acyclic graph · Kahn\'s BFS-based algorithm'
                    : _algo == Algorithm.dfs
                    ? 'Iterative DFS with explicit call stack'
                    : 'Tap node to set source · Drag to rearrange',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 0.4,
                  color: Colors.white.withOpacity(0.35),
                ),
              ),
            ],
          ),
          const Spacer(),
          if (_algo == Algorithm.topo)
            _badge('DIRECTED', const Color(0xFFA78BFA)),
          if (_algo == Algorithm.dfs)
            _badge('UNDIRECTED', const Color(0xFF22C55E)),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      border: Border.all(color: color.withOpacity(0.4), width: 0.5),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 9,
        color: color,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    ),
  );

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFF2A2A28), width: 0.5),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _algoBtn('BFS', Algorithm.bfs, const Color(0xFF3B82F6)),
            const SizedBox(width: 5),
            _algoBtn('DFS', Algorithm.dfs, const Color(0xFF22C55E)),
            const SizedBox(width: 5),
            _algoBtn('DIJKSTRA', Algorithm.dijkstra, const Color(0xFFFBBF24)),
            const SizedBox(width: 5),
            _algoBtn('TOPO SORT', Algorithm.topo, const Color(0xFFA78BFA)),
            _divider(),
            _actionBtn(
              _isRunning ? '⏸ Pause' : '▶ Run',
              const Color(0xFF22C55E),
              _runAuto,
            ),
            const SizedBox(width: 6),
            _actionBtn('⊳ Step', const Color(0xFF3B82F6), _stepOnce),
            const SizedBox(width: 6),
            _actionBtn('↺ Reset', const Color(0xFFEF4444), _resetViz),
            _divider(),
            _actionBtn(
              '⟳ New Graph',
              const Color(0xFF6B6B60),
              _buildRandomGraph,
            ),
            if (_algo == Algorithm.topo) ...[
              const SizedBox(width: 6),
              _actionBtn(
                '⊞ DAG Preset',
                const Color(0xFFA78BFA),
                _buildTopoGraph,
              ),
            ],
            _divider(),
            const Text(
              'Speed',
              style: TextStyle(
                fontSize: 10,
                color: Color(0xFF5A5A55),
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 90,
              child: Slider(
                value: _speedMs,
                min: 100,
                max: 1500,
                divisions: 14,
                activeColor: const Color(0xFF3B82F6),
                inactiveColor: const Color(0xFF2A2A28),
                onChanged: (v) => setState(() => _speedMs = v),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _algoBtn(String label, Algorithm a, Color accent) {
    final active = _algo == a;
    return GestureDetector(
      onTap: () {
        setState(() => _algo = a);
        if (a == Algorithm.topo) {
          _buildTopoGraph();
        } else {
          _buildDefaultGraph();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: active ? accent.withOpacity(0.18) : Colors.transparent,
          border: Border.all(
            color: active ? accent.withOpacity(0.7) : const Color(0xFF3A3A38),
            width: active ? 1.0 : 0.5,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: active ? accent : const Color(0xFF7A7A70),
          ),
        ),
      ),
    );
  }

  Widget _actionBtn(String label, Color color, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            border: Border.all(color: color.withOpacity(0.55), width: 0.5),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            label,
            style: TextStyle(fontSize: 10, color: color, letterSpacing: 0.3),
          ),
        ),
      );

  Widget _divider() => Container(
    margin: const EdgeInsets.symmetric(horizontal: 10),
    width: 0.5,
    height: 20,
    color: const Color(0xFF2A2A28),
  );

  // ── Topo Order Strip ───────────────────────────────────
  Widget _buildTopoStrip() {
    final topo = (_vizState is _TopoState)
        ? (_vizState as _TopoState).topoOrder
        : <int>[];
    final hasCycle =
        (_vizState is _TopoState) && (_vizState as _TopoState).hasCycle;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      color: const Color(0xFF0C0C0A),
      child: Row(
        children: [
          const Text(
            'TOPO ORDER:',
            style: TextStyle(
              fontSize: 9,
              color: Color(0xFF5A5A55),
              letterSpacing: 0.9,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: topo.isEmpty
                ? Text(
                    '—',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.18),
                    ),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: topo
                          .asMap()
                          .entries
                          .map(
                            (e) => Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFFA78BFA,
                                    ).withOpacity(0.14),
                                    border: Border.all(
                                      color: const Color(
                                        0xFFA78BFA,
                                      ).withOpacity(0.4),
                                      width: 0.5,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        '${e.key + 1}.',
                                        style: const TextStyle(
                                          fontSize: 9,
                                          color: Color(0xFF7C3AED),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        _nodes[e.value].label,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFFC4B5FD),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (e.key < topo.length - 1)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: Text(
                                      '→',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF3A3A38),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          )
                          .toList(),
                    ),
                  ),
          ),
          if (hasCycle)
            Container(
              margin: const EdgeInsets.only(left: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withOpacity(0.12),
                border: Border.all(
                  color: const Color(0xFFEF4444).withOpacity(0.4),
                  width: 0.5,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                '⚠ CYCLE — not a DAG',
                style: TextStyle(fontSize: 9, color: Color(0xFFEF4444)),
              ),
            ),
        ],
      ),
    );
  }

  // ── Canvas ─────────────────────────────────────────────
  Widget _buildCanvas() {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return GestureDetector(
          onPanStart: (d) => _draggingNode = _nodeAt(d.localPosition, size),
          onPanUpdate: (d) {
            if (_draggingNode == null) return;
            setState(() {
              final n = _nodes[_draggingNode!];
              n.position = Offset(
                (n.position.dx + d.delta.dx / size.width).clamp(0.05, 0.95),
                (n.position.dy + d.delta.dy / size.height).clamp(0.05, 0.95),
              );
            });
          },
          onPanEnd: (_) => _draggingNode = null,
          onTapDown: (d) {
            final hit = _nodeAt(d.localPosition, size);
            if (hit != null && _vizState == null && _algo != Algorithm.topo) {
              setState(() => _source = hit);
            }
          },
          child: CustomPaint(
            size: size,
            painter: _GraphPainter(
              nodes: _nodes,
              edges: _edges,
              source: _source,
              vizState: _vizState,
              algo: _algo,
              isDirected: _isDirected,
            ),
          ),
        );
      },
    );
  }

  // ── Sidebar ────────────────────────────────────────────
  Widget _buildSidebar() {
    return Container(
      width: 205,
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: Color(0xFF2A2A28), width: 0.5)),
      ),
      child: Column(
        children: [
          _sbSection(_sidebarQueueLabel(), _buildQueuePanel()),
          if (_algo == Algorithm.dijkstra)
            _sbSection('DISTANCES', _buildDistTable()),
          if (_algo == Algorithm.dfs)
            _sbSection('CALL STACK', _buildCallStack()),
          if (_algo == Algorithm.topo)
            _sbSection('READY QUEUE', _buildTopoReady()),
          Expanded(child: _sbSection('LOG', _buildLog(), flex: true)),
        ],
      ),
    );
  }

  String _sidebarQueueLabel() => switch (_algo) {
    Algorithm.bfs => 'QUEUE / FRONTIER',
    Algorithm.dfs => 'VISIT ORDER',
    Algorithm.dijkstra => 'PRIORITY QUEUE',
    Algorithm.topo => 'IN-DEGREE TABLE',
  };

  Widget _buildQueuePanel() {
    if (_vizState == null) {
      return Text(
        '—',
        style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.18)),
      );
    }
    switch (_algo) {
      case Algorithm.bfs:
        final vs = _vizState as _BFSState;
        return Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            if (vs.current >= 0)
              _chip('→${_nodes[vs.current].label}', const Color(0xFFFBBF24)),
            ...vs.queue.map(
              (n) => _chip(_nodes[n].label, const Color(0xFF3B82F6)),
            ),
          ],
        );
      case Algorithm.dfs:
        final vs = _vizState as _DFSState;
        return Wrap(
          spacing: 4,
          runSpacing: 4,
          children: vs.visitOrder
              .map((n) => _chip(_nodes[n].label, const Color(0xFF22C55E)))
              .toList(),
        );
      case Algorithm.dijkstra:
        final vs = _vizState as _DijkstraState;
        final pq = vs.pqSnapshot();
        return Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            if (vs.current >= 0)
              _chip('→${_nodes[vs.current].label}', const Color(0xFFFBBF24)),
            ...pq
                .take(7)
                .map(
                  (item) => _chip(
                    '${_nodes[item.$1].label}:${item.$2}',
                    const Color(0xFF3B82F6),
                  ),
                ),
          ],
        );
      case Algorithm.topo:
        final vs = _vizState as _TopoState;
        return Table(
          columnWidths: const {0: FixedColumnWidth(20), 1: FlexColumnWidth()},
          children: _nodes.map((n) {
            final deg = vs.inDegree[n.id];
            final settled = vs.settled[n.id];
            final isCur = vs.current == n.id;
            final color = isCur
                ? const Color(0xFFFBBF24)
                : settled
                ? const Color(0xFFA78BFA)
                : deg == 0
                ? const Color(0xFF22C55E)
                : const Color(0xFF5A5A55);
            return TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    n.label,
                    style: TextStyle(fontSize: 10, color: color),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    'indeg=$deg',
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 10, color: color),
                  ),
                ),
              ],
            );
          }).toList(),
        );
    }
  }

  Widget _buildCallStack() {
    if (_vizState is! _DFSState) return const SizedBox();
    final vs = _vizState as _DFSState;
    if (vs.callStack.isEmpty) {
      return Text(
        'empty',
        style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.2)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: vs.callStack.reversed.toList().asMap().entries.map((e) {
        final isTop = e.key == 0;
        return Container(
          margin: const EdgeInsets.only(bottom: 3),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: isTop
                ? const Color(0xFFFBBF24).withOpacity(0.14)
                : const Color(0xFF3B82F6).withOpacity(0.07),
            border: Border.all(
              color: isTop
                  ? const Color(0xFFFBBF24).withOpacity(0.35)
                  : const Color(0xFF2A2A28),
              width: 0.5,
            ),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Row(
            children: [
              Text(
                _nodes[e.value].label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: isTop
                      ? const Color(0xFFFBBF24)
                      : const Color(0xFF5A8FD4),
                ),
              ),
              const Spacer(),
              if (isTop)
                const Text(
                  '← top',
                  style: TextStyle(fontSize: 9, color: Color(0xFF4A4A45)),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTopoReady() {
    if (_vizState is! _TopoState) return const SizedBox();
    final vs = _vizState as _TopoState;
    if (vs.readyQueue.isEmpty) {
      return Text(
        '—',
        style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.2)),
      );
    }
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: vs.readyQueue
          .map((n) => _chip(_nodes[n].label, const Color(0xFF22C55E)))
          .toList(),
    );
  }

  Widget _buildDistTable() {
    if (_vizState is! _DijkstraState) return const SizedBox();
    final vs = _vizState as _DijkstraState;
    return Table(
      columnWidths: const {0: FixedColumnWidth(20), 1: FlexColumnWidth()},
      children: _nodes.map((n) {
        final d = vs.dist[n.id];
        final isCur = vs.current == n.id;
        final color = isCur
            ? const Color(0xFFFBBF24)
            : vs.settled[n.id]
            ? const Color(0xFF4ADE80)
            : const Color(0xFF5A5A55);
        return TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                n.label,
                style: TextStyle(fontSize: 10, color: color),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                d >= 1000000000 ? '∞' : '$d',
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: 10, color: color),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _sbSection(String title, Widget child, {bool flex = false}) {
    final inner = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 9,
            letterSpacing: 0.9,
            color: Color(0xFF5A5A55),
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFF2A2A28), width: 0.5),
        ),
      ),
      child: flex ? SizedBox(height: 150, child: inner) : inner,
    );
  }

  Widget _chip(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      border: Border.all(color: color.withOpacity(0.38), width: 0.5),
      borderRadius: BorderRadius.circular(3),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
    ),
  );

  Widget _buildLog() => SingleChildScrollView(
    reverse: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _log
          .map(
            (l) => Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                l,
                style: const TextStyle(
                  fontSize: 9,
                  color: Color(0xFF7A7A70),
                  height: 1.5,
                ),
              ),
            ),
          )
          .toList(),
    ),
  );

  Widget _buildStatusBar() {
    final legends = <(Color, String)>[
      if (_algo != Algorithm.topo) (const Color(0xFFEF4444), 'Source'),
      (const Color(0xFFFBBF24), 'Current'),
      if (_algo == Algorithm.bfs || _algo == Algorithm.dijkstra)
        (const Color(0xFF3B82F6), 'Queued'),
      if (_algo == Algorithm.dfs) (const Color(0xFF3B82F6), 'In Stack'),
      if (_algo == Algorithm.topo) (const Color(0xFF22C55E), 'Ready (indeg=0)'),
      (const Color(0xFF22C55E), 'Visited'),
      if (_algo == Algorithm.topo) (const Color(0xFFA78BFA), 'Settled'),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFF2A2A28), width: 0.5)),
      ),
      child: Row(
        children: [
          ...legends.map(
            (l) => Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: l.$1,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    l.$2,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF5A5A55),
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Text(
            'Step $_stepCount',
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF4A4A45),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════
// VizState Interface
// ══════════════════════════════════════════════════════════
abstract class _VizState {
  int get current;
  bool get done;
  String step(List<GraphNode> nodes);
  NodeState stateOf(int id, int source);
  bool isPathEdge(int u, int v);
}

// ══════════════════════════════════════════════════════════
// BFS State
// ══════════════════════════════════════════════════════════
class _BFSState implements _VizState {
  final List<List<({int v, int w})>> adj;
  final List<bool> visited, inQueue;
  final List<int> queue, parent, visitOrder;
  @override
  int current = -1;
  @override
  bool done = false;

  _BFSState({required int n, required int source, required this.adj})
    : visited = List.filled(n, false),
      inQueue = List.filled(n, false),
      queue = [source],
      parent = List.filled(n, -1),
      visitOrder = [source] {
    visited[source] = true;
    inQueue[source] = true;
  }

  @override
  String step(List<GraphNode> nodes) {
    if (queue.isEmpty) {
      done = true;
      return '✓ Done: ${visitOrder.map((i) => nodes[i].label).join('→')}';
    }
    final u = queue.removeAt(0);
    inQueue[u] = false;
    current = u;
    final newN = <int>[];
    for (final nb in adj[u]) {
      if (!visited[nb.v]) {
        visited[nb.v] = inQueue[nb.v] = true;
        parent[nb.v] = u;
        queue.add(nb.v);
        visitOrder.add(nb.v);
        newN.add(nb.v);
      }
    }
    if (queue.isEmpty) done = true;
    final nbStr = newN.isEmpty
        ? '(no new)'
        : '→ enqueue ${newN.map((i) => nodes[i].label).join(',')}';
    return 'visit ${nodes[u].label} $nbStr';
  }

  @override
  NodeState stateOf(int id, int source) {
    if (id == current) return NodeState.current;
    if (id == source && current < 0) return NodeState.source;
    if (visited[id]) return NodeState.visited;
    if (inQueue[id]) return NodeState.inStack;
    if (id == source) return NodeState.source;
    return NodeState.idle;
  }

  @override
  bool isPathEdge(int u, int v) => parent[u] == v || parent[v] == u;
}

// ══════════════════════════════════════════════════════════
// DFS State  (iterative with explicit call stack)
// ══════════════════════════════════════════════════════════
class _DFSState implements _VizState {
  final List<List<({int v, int w})>> adj;
  final List<bool> visited;
  final List<int> parent, visitOrder;
  // Each frame: (nodeId, nextNeighborIndex)
  final List<(int, int)> _stack;
  List<int> callStack = [];
  @override
  int current = -1;
  @override
  bool done = false;

  _DFSState({required int n, required int source, required this.adj})
    : visited = List.filled(n, false),
      parent = List.filled(n, -1),
      visitOrder = [],
      _stack = [] {
    visited[source] = true;
    visitOrder.add(source);
    _stack.add((source, 0));
    callStack = [source];
    current = source;
  }

  @override
  String step(List<GraphNode> nodes) {
    if (_stack.isEmpty) {
      done = true;
      return '✓ Done: ${visitOrder.map((i) => nodes[i].label).join('→')}';
    }

    while (_stack.isNotEmpty) {
      final (u, ni) = _stack.last;
      final neighbors = adj[u];

      if (ni >= neighbors.length) {
        // All neighbors explored — backtrack
        _stack.removeLast();
        callStack = _stack.map((f) => f.$1).toList();
        current = _stack.isNotEmpty ? _stack.last.$1 : -1;
        if (_stack.isEmpty) {
          done = true;
          return '✓ Done: ${visitOrder.map((i) => nodes[i].label).join('→')}';
        }
        return 'backtrack ← ${nodes[u].label}';
      }

      // Advance neighbor index
      _stack[_stack.length - 1] = (u, ni + 1);
      final nb = neighbors[ni].v;
      if (!visited[nb]) {
        visited[nb] = true;
        parent[nb] = u;
        visitOrder.add(nb);
        _stack.add((nb, 0));
        callStack = _stack.map((f) => f.$1).toList();
        current = nb;
        return 'explore ${nodes[u].label} → ${nodes[nb].label}';
      }
    }
    done = true;
    return '✓ Done: ${visitOrder.map((i) => nodes[i].label).join('→')}';
  }

  @override
  NodeState stateOf(int id, int source) {
    if (id == current) return NodeState.current;
    if (_stack.any((f) => f.$1 == id)) return NodeState.inStack;
    if (visited[id]) return NodeState.visited;
    if (id == source) return NodeState.source;
    return NodeState.idle;
  }

  @override
  bool isPathEdge(int u, int v) => parent[u] == v || parent[v] == u;
}

// ══════════════════════════════════════════════════════════
// Dijkstra State
// ══════════════════════════════════════════════════════════
class _DijkstraState implements _VizState {
  final List<List<({int v, int w})>> adj;
  final List<int> dist, parent;
  final List<bool> settled;
  final List<(int, int)> pq;
  final List<int> visitOrder;
  @override
  int current = -1;
  @override
  bool done = false;

  _DijkstraState({required int n, required int source, required this.adj})
    : dist = List.filled(n, 1000000000),
      settled = List.filled(n, false),
      parent = List.filled(n, -1),
      pq = [(source, 0)],
      visitOrder = [] {
    dist[source] = 0;
  }

  List<(int, int)> pqSnapshot() {
    final unsettled = pq.where((x) => !settled[x.$1]).toList()
      ..sort((a, b) => a.$2.compareTo(b.$2));
    final seen = <int>{};
    return unsettled.where((x) => seen.add(x.$1)).toList();
  }

  @override
  String step(List<GraphNode> nodes) {
    while (pq.isNotEmpty) {
      pq.sort((a, b) => a.$2.compareTo(b.$2));
      final (u, _) = pq.removeAt(0);
      if (settled[u]) continue;
      settled[u] = true;
      current = u;
      visitOrder.add(u);
      final relaxed = <String>[];
      for (final nb in adj[u]) {
        if (!settled[nb.v] && dist[u] + nb.w < dist[nb.v]) {
          dist[nb.v] = dist[u] + nb.w;
          parent[nb.v] = u;
          pq.add((nb.v, dist[nb.v]));
          relaxed.add('${nodes[nb.v].label}→${dist[nb.v]}');
        }
      }
      if (pq.isEmpty || pq.every((x) => settled[x.$1])) done = true;
      final s = relaxed.isEmpty ? '' : ' relax ${relaxed.join(' ')}';
      return 'settle ${nodes[u].label} d=${dist[u]}$s';
    }
    done = true;
    return '✓ Done: ${visitOrder.map((i) => nodes[i].label).join('→')}';
  }

  @override
  NodeState stateOf(int id, int source) {
    if (id == current) return NodeState.current;
    if (settled[id]) return NodeState.visited;
    if (id == source && current < 0) return NodeState.source;
    if (pq.any((x) => x.$1 == id)) return NodeState.inStack;
    if (id == source) return NodeState.source;
    return NodeState.idle;
  }

  @override
  bool isPathEdge(int u, int v) => parent[u] == v || parent[v] == u;
}

// ══════════════════════════════════════════════════════════
// Topological Sort State  (Kahn's Algorithm)
// ══════════════════════════════════════════════════════════
class _TopoState implements _VizState {
  final List<List<({int v, int w})>> adj;
  final List<int> inDegree, topoOrder;
  final List<bool> settled;
  List<int> readyQueue;
  bool hasCycle = false;
  @override
  int current = -1;
  @override
  bool done = false;

  _TopoState({required int n, required this.adj})
    : inDegree = List.filled(n, 0),
      topoOrder = [],
      settled = List.filled(n, false),
      readyQueue = [] {
    for (int u = 0; u < n; u++) {
      for (final nb in adj[u]) inDegree[nb.v]++;
    }
    for (int i = 0; i < n; i++) {
      if (inDegree[i] == 0) readyQueue.add(i);
    }
  }

  @override
  String step(List<GraphNode> nodes) {
    if (readyQueue.isEmpty) {
      done = true;
      if (topoOrder.length < nodes.length) {
        hasCycle = true;
        return '⚠ Cycle detected — topological sort impossible';
      }
      return '✓ Topo: ${topoOrder.map((i) => nodes[i].label).join('→')}';
    }

    final u = readyQueue.removeAt(0);
    settled[u] = true;
    topoOrder.add(u);
    current = u;

    final reduced = <String>[];
    for (final nb in adj[u]) {
      inDegree[nb.v]--;
      reduced.add('${nodes[nb.v].label}(→${inDegree[nb.v]})');
      if (inDegree[nb.v] == 0) readyQueue.add(nb.v);
    }

    if (readyQueue.isEmpty) {
      done = true;
      if (topoOrder.length < nodes.length) hasCycle = true;
    }

    final s = reduced.isEmpty ? '' : ' → reduce ${reduced.join(' ')}';
    return 'process ${nodes[u].label}$s';
  }

  @override
  NodeState stateOf(int id, int source) {
    if (id == current) return NodeState.current;
    if (settled[id]) return NodeState.topoFinished;
    if (readyQueue.contains(id)) return NodeState.queued;
    return NodeState.idle;
  }

  @override
  bool isPathEdge(int u, int v) =>
      settled[u] &&
      topoOrder.contains(v) &&
      topoOrder.indexOf(u) < topoOrder.indexOf(v) &&
      adj[u].any((nb) => nb.v == v);
}

// ══════════════════════════════════════════════════════════
// Graph Painter
// ══════════════════════════════════════════════════════════
class _GraphPainter extends CustomPainter {
  final List<GraphNode> nodes;
  final List<GraphEdge> edges;
  final int source;
  final _VizState? vizState;
  final Algorithm algo;
  final bool isDirected;

  const _GraphPainter({
    required this.nodes,
    required this.edges,
    required this.source,
    required this.vizState,
    required this.algo,
    required this.isDirected,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final nr = min(size.width, size.height) * 0.045;

    // ── Draw Edges ──────────────────────────────────────
    for (final e in edges) {
      final u = nodes[e.u], v = nodes[e.v];
      final p1 = Offset(
        u.position.dx * size.width,
        u.position.dy * size.height,
      );
      final p2 = Offset(
        v.position.dx * size.width,
        v.position.dy * size.height,
      );
      final isPath = vizState?.isPathEdge(e.u, e.v) ?? false;
      final edgeColor = isPath
          ? const Color(0xFF22C55E).withOpacity(0.65)
          : const Color(0xFF3A3A38);
      final edgeWidth = isPath ? 2.2 : 0.8;

      if (isDirected) {
        _drawArrowEdge(canvas, p1, p2, nr, edgeColor, edgeWidth);
      } else {
        canvas.drawLine(
          p1,
          p2,
          Paint()
            ..color = edgeColor
            ..strokeWidth = edgeWidth,
        );
      }

      // Weight labels (Dijkstra only)
      if (algo == Algorithm.dijkstra) {
        final mid = (p1 + p2) / 2;
        final dx = p2.dx - p1.dx, dy = p2.dy - p1.dy;
        final len = sqrt(dx * dx + dy * dy);
        final ox = len > 0 ? -dy / len * 13 : 0.0;
        final oy = len > 0 ? dx / len * 13 : 0.0;
        _drawText(
          canvas,
          '${e.weight}',
          Offset(mid.dx + ox, mid.dy + oy),
          fontSize: 10,
          color: isPath ? const Color(0xFF4ADE80) : const Color(0xFF4A4A45),
        );
      }
    }

    // ── Draw Nodes ─────────────────────────────────────
    for (final n in nodes) {
      final pos = Offset(
        n.position.dx * size.width,
        n.position.dy * size.height,
      );
      final state =
          vizState?.stateOf(n.id, source) ??
          (n.id == source && algo != Algorithm.topo
              ? NodeState.source
              : NodeState.idle);

      final colors = _nodeColors(state);
      final fill = colors.$1, stroke = colors.$2, textColor = colors.$3;

      // Drop shadow
      canvas.drawCircle(
        pos + const Offset(0, 2.5),
        nr,
        Paint()..color = Colors.black.withOpacity(0.22),
      );

      canvas.drawCircle(pos, nr, Paint()..color = fill);
      canvas.drawCircle(
        pos,
        nr,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );

      // Node label
      _drawText(
        canvas,
        n.label,
        pos,
        fontSize: nr * 0.70,
        bold: true,
        color: textColor,
      );

      // ── Per-algo annotations ──
      // DFS: visit order badge (top-right)
      if (algo == Algorithm.dfs && vizState != null) {
        final vs = vizState as _DFSState;
        final ord = vs.visitOrder.indexOf(n.id);
        if (ord >= 0) {
          _drawBadge(
            canvas,
            '${ord + 1}',
            pos + Offset(nr * 0.72, -nr * 0.72),
            const Color(0xFF22C55E),
          );
        }
      }

      // Dijkstra: dist label below node
      if (algo == Algorithm.dijkstra && vizState != null) {
        final d = (vizState as _DijkstraState).dist[n.id];
        if (d < 1000000000) {
          _drawText(
            canvas,
            '$d',
            pos + Offset(0, nr + 11),
            fontSize: 9,
            color: state == NodeState.visited
                ? const Color(0xFF4ADE80)
                : const Color(0xFF5A5A55),
          );
        }
      }

      // Topo: in-degree below, order badge top-right
      if (algo == Algorithm.topo && vizState != null) {
        final vs = vizState as _TopoState;
        final deg = vs.inDegree[n.id];
        _drawText(
          canvas,
          'in=$deg',
          pos + Offset(0, nr + 11),
          fontSize: 9,
          color: deg == 0
              ? const Color(0xFF22C55E).withOpacity(0.75)
              : const Color(0xFF4A4A45),
        );
        final ord = vs.topoOrder.indexOf(n.id);
        if (ord >= 0) {
          _drawBadge(
            canvas,
            '${ord + 1}',
            pos + Offset(nr * 0.72, -nr * 0.72),
            const Color(0xFFA78BFA),
          );
        }
      }
    }
  }

  (Color, Color, Color) _nodeColors(NodeState state) => switch (state) {
    NodeState.current => (
      const Color(0xFFFBBF24),
      const Color(0xFFF59E0B),
      const Color(0xFF3D1A00),
    ),
    NodeState.source => (
      const Color(0xFFEF4444),
      const Color(0xFFDC2626),
      Colors.white,
    ),
    NodeState.visited => (
      const Color(0xFF22C55E).withOpacity(0.17),
      const Color(0xFF22C55E).withOpacity(0.50),
      const Color(0xFF86EFAC),
    ),
    NodeState.inStack => (
      const Color(0xFF3B82F6).withOpacity(0.18),
      const Color(0xFF3B82F6).withOpacity(0.55),
      const Color(0xFF93C5FD),
    ),
    NodeState.queued => (
      const Color(0xFF3B82F6).withOpacity(0.13),
      const Color(0xFF3B82F6).withOpacity(0.40),
      const Color(0xFF7DD3FC),
    ),
    NodeState.topoFinished => (
      const Color(0xFFA78BFA).withOpacity(0.18),
      const Color(0xFFA78BFA).withOpacity(0.50),
      const Color(0xFFC4B5FD),
    ),
    NodeState.idle => (
      const Color(0xFF1E1E1C),
      const Color(0xFF3A3A38),
      const Color(0xFFCDCBC1),
    ),
  };

  void _drawArrowEdge(
    Canvas canvas,
    Offset p1,
    Offset p2,
    double nodeRadius,
    Color color,
    double width,
  ) {
    final dx = p2.dx - p1.dx, dy = p2.dy - p1.dy;
    final len = sqrt(dx * dx + dy * dy);
    if (len < 1) return;
    final nx = dx / len, ny = dy / len;
    final start = p1 + Offset(nx * nodeRadius * 1.05, ny * nodeRadius * 1.05);
    final end =
        p2 - Offset(nx * (nodeRadius * 1.05 + 7), ny * (nodeRadius * 1.05 + 7));

    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start, end, paint);

    // Arrowhead
    const aLen = 11.0, aAngle = 0.38;
    final ax = -nx * aLen, ay = -ny * aLen;
    final left =
        end +
        Offset(
          ax * cos(aAngle) - ay * sin(aAngle),
          ax * sin(aAngle) + ay * cos(aAngle),
        );
    final right =
        end +
        Offset(
          ax * cos(-aAngle) - ay * sin(-aAngle),
          ax * sin(-aAngle) + ay * cos(-aAngle),
        );
    canvas.drawPath(
      Path()
        ..moveTo(left.dx, left.dy)
        ..lineTo(end.dx, end.dy)
        ..lineTo(right.dx, right.dy),
      Paint()
        ..color = color
        ..strokeWidth = width
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _drawBadge(Canvas canvas, String text, Offset center, Color color) {
    canvas.drawCircle(center, 8, Paint()..color = color.withOpacity(0.18));
    canvas.drawCircle(
      center,
      8,
      Paint()
        ..color = color.withOpacity(0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    _drawText(canvas, text, center, fontSize: 8, bold: true, color: color);
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center, {
    double fontSize = 12,
    bool bold = false,
    Color color = Colors.white,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: color,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_GraphPainter old) => true;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _controller = TextEditingController(text: '6');
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MaterialApp(
            theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0E0E0C),
        colorScheme: const ColorScheme.dark(
          surface: Color(0xFF141412),
          primary: Color(0xFF3B82F6),
        ),
        fontFamily: 'monospace',
      ),

      home : Home(context : context),
    );
  }
}

 Widget Home({required BuildContext context}) {
  final scheme = Theme.of(context).colorScheme;
       return Scaffold(
      backgroundColor: scheme.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Title
                Text(
                  'Graph Playground',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Graph — Interactive dry run for DSU, BFS, DFS, Dijektras, topo sort',
                  style: TextStyle(
                    fontSize: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 40),

                // ── Start button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(
                      context,
                    ).push(MaterialPageRoute(builder: (_) => SetupScreen())),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Disjoint Set Union',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => GraphVisualizerApp()),
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Other Graph Algo like DFS, BFS, Dijektras, TopoSort',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  
 }
