import 'package:flutter/material.dart';
// ignore: unused_import — será usado quando conectar ao Supabase
import 'package:supabase_flutter/supabase_flutter.dart';

// ─────────────────────────────────────────────────────────────
// DESIGN SYSTEM — ADAPTATIVO (CLARO / ESCURO)
// ─────────────────────────────────────────────────────────────
class _T {
  static bool get _dark =>
      WidgetsBinding.instance.platformDispatcher.platformBrightness ==
      Brightness.dark;

  // Superfícies
  static Color get bg       => _dark ? const Color(0xFF0A0F1A) : const Color(0xFFF4F3EF);
  static Color get surface0 => _dark ? const Color(0xFF0F1825) : const Color(0xFFEFEEEA);
  static Color get surface1 => _dark ? const Color(0xFF162035) : const Color(0xFFFFFFFF);
  static Color get surface2 => _dark ? const Color(0xFF1E2D45) : const Color(0xFFF5F4F0);
  // ignore: unused_element
  static Color get glass    => _dark ? const Color(0x1AFFFFFF) : const Color(0x0A000000);

  // Acentos semânticos
  static Color get esmeralda    => _dark ? const Color(0xFF00D9A3) : const Color(0xFF059669);
  static Color get esmeraldaDim => _dark ? const Color(0xFF0A3D2E) : const Color(0xFFD1FAE5);
  static Color get ouro         => _dark ? const Color(0xFFFFB830) : const Color(0xFFD97706);
  static Color get ouroDim      => _dark ? const Color(0xFF3D2D00) : const Color(0xFFFEF3C7);
  static Color get coral        => _dark ? const Color(0xFFFF5757) : const Color(0xFFDC2626);
  static Color get coralDim     => _dark ? const Color(0xFF3D0F0F) : const Color(0xFFFEE2E2);
  static Color get azul         => _dark ? const Color(0xFF4D9FFF) : const Color(0xFF2563EB);
  static Color get azulDim      => _dark ? const Color(0xFF0D2140) : const Color(0xFFDBEAFE);
  static Color get violeta      => _dark ? const Color(0xFF9B6DFF) : const Color(0xFF7C3AED);
  static Color get violetaDim   => _dark ? const Color(0xFF1E1040) : const Color(0xFFEDE9FE);
  static Color get ciano        => _dark ? const Color(0xFF00C8E0) : const Color(0xFF0891B2);
  static Color get cianoDim     => _dark ? const Color(0xFF002D35) : const Color(0xFFCFFAFE);

  // Texto
  static Color get txt1 => _dark ? const Color(0xFFEEF2FF) : const Color(0xFF0F1C2E);
  static Color get txt2 => _dark ? const Color(0xFF8A9BB8) : const Color(0xFF6B7280);
  static Color get txt3 => _dark ? const Color(0xFF445570) : const Color(0xFF9CA3AF);

  // Borda
  static Color get borda    => _dark ? const Color(0xFF1E2D45) : const Color(0xFFE5E7EB);
  // ignore: unused_element
  static Color get bordaGlow => _dark ? const Color(0xFF00D9A3) : const Color(0xFF059669);
}

// ─────────────────────────────────────────────────────────────
// MODELOS
// ─────────────────────────────────────────────────────────────
enum ColunaKanban {
  lead, cotacao, proposta, ganho, perdido, renovacao
}

extension ColunaExt on ColunaKanban {
  String get titulo => switch (this) {
    ColunaKanban.lead      => 'LEAD',
    ColunaKanban.cotacao   => 'COTAÇÃO',
    ColunaKanban.proposta  => 'PROPOSTA',
    ColunaKanban.ganho     => 'GANHO',
    ColunaKanban.perdido   => 'PERDIDO',
    ColunaKanban.renovacao => 'RENOVAÇÃO',
  };

  Color get acento => switch (this) {
    ColunaKanban.lead      => _T.azul,
    ColunaKanban.cotacao   => _T.violeta,
    ColunaKanban.proposta  => _T.ciano,
    ColunaKanban.ganho     => _T.esmeralda,
    ColunaKanban.perdido   => _T.coral,
    ColunaKanban.renovacao => _T.ouro,
  };

  Color get acentoDim => switch (this) {
    ColunaKanban.lead      => _T.azulDim,
    ColunaKanban.cotacao   => _T.violetaDim,
    ColunaKanban.proposta  => _T.cianoDim,
    ColunaKanban.ganho     => _T.esmeraldaDim,
    ColunaKanban.perdido   => _T.coralDim,
    ColunaKanban.renovacao => _T.ouroDim,
  };

  IconData get icone => switch (this) {
    ColunaKanban.lead      => Icons.person_add_outlined,
    ColunaKanban.cotacao   => Icons.calculate_outlined,
    ColunaKanban.proposta  => Icons.description_outlined,
    ColunaKanban.ganho     => Icons.verified_outlined,
    ColunaKanban.perdido   => Icons.cancel_outlined,
    ColunaKanban.renovacao => Icons.autorenew_outlined,
  };
}

class CardCRM {
  final String id;
  final ColunaKanban coluna;
  final String titulo;
  final String cliente;
  final String ramo;
  final double valorEstimado;
  final int probabilidade;
  final String dataFechamento;
  final String corretor;
  final List<String> tags;
  final int diasNoFunil;
  final bool ehRenovacao;
  final String? motivoPerda;
  final int totalAtividades;
  final int atividadesPendentes;

  CardCRM({
    required this.id,
    required this.coluna,
    required this.titulo,
    required this.cliente,
    required this.ramo,
    required this.valorEstimado,
    required this.probabilidade,
    required this.dataFechamento,
    required this.corretor,
    required this.tags,
    required this.diasNoFunil,
    required this.ehRenovacao,
    required this.totalAtividades,
    required this.atividadesPendentes,
    this.motivoPerda,
  });
}

// ─────────────────────────────────────────────────────────────
// TELA PRINCIPAL — CRM KANBAN
// ─────────────────────────────────────────────────────────────
class CrmKanbanScreen extends StatefulWidget {
  final bool standalone;
  const CrmKanbanScreen({super.key, this.standalone = true});

  @override
  State<CrmKanbanScreen> createState() => _CrmKanbanScreenState();
}

class _CrmKanbanScreenState extends State<CrmKanbanScreen>
    with TickerProviderStateMixin {
  bool _loading = false;
  Map<ColunaKanban, List<CardCRM>> _cards = {};
  final _busca = TextEditingController();
  String _filtroRamo = 'Todos';
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  // ignore: unused_field
  CardCRM? _cardArrastando;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    _carregar();
    _busca.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _busca.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 500));
    // Dados zerados — usuário cadastra do zero
    setState(() {
      _cards = {for (var c in ColunaKanban.values) c: []};
      _loading = false;
    });
  }

  // KPIs globais
  int get _totalCards => _cards.values.fold(0, (s, l) => s + l.length);
  double get _valorPipeline => _cards.values
      .expand((l) => l)
      .where((c) => c.coluna != ColunaKanban.perdido)
      .fold(0, (s, c) => s + c.valorEstimado);
  int get _ganhos => _cards[ColunaKanban.ganho]?.length ?? 0;
  double get _taxaConversao => _totalCards == 0
      ? 0
      : (_ganhos / _totalCards * 100);

  List<CardCRM> _cardsColuna(ColunaKanban col) {
    final lista = _cards[col] ?? [];
    final q = _busca.text.toLowerCase();
    if (q.isEmpty && _filtroRamo == 'Todos') return lista;
    return lista.where((c) {
      final buscaOk = q.isEmpty ||
          c.titulo.toLowerCase().contains(q) ||
          c.cliente.toLowerCase().contains(q);
      final ramoOk = _filtroRamo == 'Todos' || c.ramo == _filtroRamo;
      return buscaOk && ramoOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final conteudo = Column(
      children: [
        _buildTopBar(),
        _buildKPIBar(),
        _buildToolbar(),
        Expanded(
          child: _loading ? _buildLoading() : _buildKanban(),
        ),
      ],
    );

    if (!widget.standalone) {
      return ColoredBox(color: _T.bg, child: conteudo);
    }

    return Scaffold(
      backgroundColor: _T.bg,
      body: conteudo,
      floatingActionButton: _buildFAB(),
    );
  }

  // ── TOP BAR
  Widget _buildTopBar() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: _T.surface0,
        border: Border(
          bottom: BorderSide(color: _T.borda, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Título com acento
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _T.esmeraldaDim,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: _T.esmeralda.withValues(alpha: 0.4)),
                ),
                child: Icon(Icons.view_kanban_outlined,
                    color: _T.esmeralda, size: 15),
              ),
              const SizedBox(width: 10),
              Text(
                'CRM',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _T.txt1,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'KANBAN',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w300,
                  color: _T.txt2,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),

          const Spacer(),

          // Busca compacta
          SizedBox(
            width: 240,
            height: 34,
            child: TextField(
              controller: _busca,
              style: TextStyle(fontSize: 12, color: _T.txt1),
              decoration: InputDecoration(
                hintText: 'Buscar cards...',
                hintStyle: TextStyle(fontSize: 12, color: _T.txt3),
                prefixIcon: Icon(Icons.search,
                    size: 16, color: _T.txt3),
                filled: true,
                fillColor: _T.surface1,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: _T.borda),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: _T.borda),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide:
                      BorderSide(color: _T.esmeralda, width: 1.5),
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Filtro ramo
          _dropRamo(),

          const SizedBox(width: 10),

          // Refresh
          GestureDetector(
            onTap: _carregar,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _T.surface1,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _T.borda),
              ),
              child: Icon(Icons.refresh_outlined,
                  size: 16, color: _T.txt2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropRamo() {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: _T.surface1,
        border: Border.all(color: _T.borda),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _filtroRamo,
          isDense: true,
          dropdownColor: _T.surface1,
          style: TextStyle(fontSize: 12, color: _T.txt1),
          items: ['Todos', 'Auto', 'Vida', 'Saúde', 'Residencial', 'Empresarial']
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: (v) => setState(() => _filtroRamo = v!),
        ),
      ),
    );
  }

  // ── KPI BAR
  Widget _buildKPIBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: _T.surface0,
        border: Border(bottom: BorderSide(color: _T.borda, width: 0.5)),
      ),
      child: Row(
        children: [
          _kpi('PIPELINE TOTAL', _fReal(_valorPipeline), _T.esmeralda),
          _kpiDivider(),
          _kpi('CARDS ATIVOS', '$_totalCards negócios', _T.azul),
          _kpiDivider(),
          _kpi('FECHAMENTOS', '$_ganhos ganhos', _T.esmeralda),
          _kpiDivider(),
          _kpi('CONVERSÃO', '${_taxaConversao.toStringAsFixed(1)}%', _T.violeta),
          _kpiDivider(),
          _kpi('RENOVAÇÕES', '${_cards[ColunaKanban.renovacao]?.length ?? 0} pendentes', _T.ouro),
        ],
      ),
    );
  }

  Widget _kpi(String label, String valor, Color cor) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: _T.txt3,
                  letterSpacing: 1.2)),
          const SizedBox(height: 3),
          Text(valor,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: cor)),
        ],
      ),
    );
  }

  Widget _kpiDivider() => Container(
      width: 0.5, height: 32, color: _T.borda,
      margin: const EdgeInsets.symmetric(horizontal: 16));

  // ── TOOLBAR
  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      color: _T.bg,
      child: Row(
        children: [
          Text(
            '${_totalCards == 0 ? 'Nenhum' : _totalCards} card${_totalCards != 1 ? 's' : ''} no funil',
            style: TextStyle(fontSize: 12, color: _T.txt3),
          ),
          const Spacer(),
          // Legenda rápida
          ...ColunaKanban.values.map((c) => Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: c.acento,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${c.titulo} (${_cardsColuna(c).length})',
                      style: TextStyle(
                          fontSize: 10, color: _T.txt3),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  // ── KANBAN BOARD
  Widget _buildKanban() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: ColunaKanban.values
            .map((col) => _buildColuna(col))
            .toList(),
      ),
    );
  }

  Widget _buildColuna(ColunaKanban col) {
    final cards = _cardsColuna(col);
    final total = cards.length;
    final valorCol = cards.fold(0.0, (s, c) => s + c.valorEstimado);

    return DragTarget<CardCRM>(
      onAcceptWithDetails: (details) {
        final card = details.data;
        if (card.coluna == col) return;
        if (col == ColunaKanban.perdido) {
          _moverCardPerdido(card, col);
        } else {
          _moverCard(card, col);
        }
      },
      onWillAcceptWithDetails: (details) => details.data.coluna != col,
      builder: (ctx, candidatos, rejeitados) {
        final isReceiving = candidatos.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 272,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: isReceiving
                ? col.acentoDim
                : _T.surface0,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isReceiving
                  ? col.acento.withValues(alpha: 0.6)
                  : _T.borda,
              width: isReceiving ? 1.5 : 0.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header da coluna
              _buildHeaderColuna(col, total, valorCol),

              // Empty state da coluna
              if (cards.isEmpty)
                _buildColunaEmpty(col)
              else
                // Lista de cards
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height - 280,
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                    itemCount: cards.length,
                    itemBuilder: (_, i) => _buildCard(cards[i]),
                  ),
                ),

              // Botão adicionar
              _buildBotaoAdicionar(col),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderColuna(ColunaKanban col, int total, double valor) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 12),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(14),
          topRight: Radius.circular(14),
        ),
        border: Border(
          bottom: BorderSide(color: _T.borda, width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Indicador colorido
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: col.acento,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: col.acento.withValues(alpha: 0.5),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                col.titulo,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: col.acento,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              // Badge count
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: col.acentoDim,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: col.acento.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '$total',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: col.acento,
                  ),
                ),
              ),
            ],
          ),
          if (valor > 0) ...[
            const SizedBox(height: 6),
            Text(
              _fReal(valor),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _T.txt1.withValues(alpha: 0.8),
              ),
            ),
            Text(
              'valor estimado',
              style: TextStyle(fontSize: 9, color: _T.txt3),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildColunaEmpty(ColunaKanban col) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: _T.surface1.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: col.acento.withValues(alpha: 0.1),
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, __) => Opacity(
              opacity: _pulseAnim.value,
              child: Icon(col.icone, size: 28, color: col.acento.withValues(alpha: 0.4)),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Nenhum card',
            style: TextStyle(
              fontSize: 11,
              color: _T.txt3,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Arraste ou adicione',
            style: TextStyle(fontSize: 10, color: _T.txt3.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(CardCRM card) {
    return Draggable<CardCRM>(
      data: card,
      onDragStarted: () => setState(() => _cardArrastando = card),
      onDragEnd: (_) => setState(() => _cardArrastando = null),
      feedback: Material(
        color: Colors.transparent,
        child: Opacity(
          opacity: 0.85,
          child: SizedBox(
            width: 252,
            child: _cardWidget(card, isDragging: true),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.2,
        child: _cardWidget(card),
      ),
      child: GestureDetector(
        onTap: () => _abrirDetalheCard(card),
        child: _cardWidget(card),
      ),
    );
  }

  Widget _cardWidget(CardCRM card, {bool isDragging = false}) {
    final col = card.coluna;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: isDragging ? _T.surface2 : _T.surface1,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDragging
              ? col.acento.withValues(alpha: 0.5)
              : _T.borda,
          width: isDragging ? 1.5 : 0.5,
        ),
        boxShadow: isDragging
            ? [
                BoxShadow(
                  color: col.acento.withValues(alpha: 0.2),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Linha topo: ramo + renovação tag
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: col.acentoDim,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  card.ramo.toUpperCase(),
                  style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      color: col.acento,
                      letterSpacing: 0.8),
                ),
              ),
              if (card.ehRenovacao) ...[
                const SizedBox(width: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: _T.ouroDim,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'RENOVAÇÃO',
                    style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: _T.ouro,
                        letterSpacing: 0.5),
                  ),
                ),
              ],
              const Spacer(),
              // Dias no funil
              Text(
                '${card.diasNoFunil}d',
                style: TextStyle(
                  fontSize: 10,
                  color: card.diasNoFunil > 30
                      ? _T.coral
                      : _T.txt3,
                  fontWeight: card.diasNoFunil > 30
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Título
          Text(
            card.titulo,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _T.txt1,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 3),

          // Cliente
          Row(
            children: [
              Icon(Icons.person_outline,
                  size: 11, color: _T.txt3),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  card.cliente,
                  style: TextStyle(
                      fontSize: 11, color: _T.txt2),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Valor estimado
          Text(
            _fReal(card.valorEstimado),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _T.txt1,
            ),
          ),

          const SizedBox(height: 8),

          // Barra de probabilidade
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Probabilidade',
                      style: TextStyle(
                          fontSize: 9, color: _T.txt3)),
                  Text('${card.probabilidade}%',
                      style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: col.acento)),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: card.probabilidade / 100,
                  backgroundColor: _T.surface2,
                  valueColor: AlwaysStoppedAnimation(col.acento),
                  minHeight: 3,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Footer: corretor + atividades + data
          Row(
            children: [
              // Avatar corretor
              CircleAvatar(
                radius: 10,
                backgroundColor: col.acentoDim,
                child: Text(
                  card.corretor.substring(0, 1).toUpperCase(),
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: col.acento),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  card.corretor,
                  style: TextStyle(
                      fontSize: 10, color: _T.txt3),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Atividades pendentes
              if (card.atividadesPendentes > 0) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: _T.coralDim,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.notifications_outlined,
                          size: 9, color: _T.coral),
                      const SizedBox(width: 2),
                      Text('${card.atividadesPendentes}',
                          style: TextStyle(
                              fontSize: 9,
                              color: _T.coral,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
              const SizedBox(width: 6),
              // Data prevista
              Text(
                card.dataFechamento,
                style: TextStyle(fontSize: 9, color: _T.txt3),
              ),
            ],
          ),

          // Motivo de perda
          if (card.motivoPerda != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: _T.coralDim,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: _T.coral.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline,
                      size: 11, color: _T.coral),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      card.motivoPerda!,
                      style: TextStyle(
                          fontSize: 10, color: _T.coral),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBotaoAdicionar(ColunaKanban col) {
    return GestureDetector(
      onTap: () => _abrirFormularioCard(col),
      child: Container(
        margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: _T.surface1.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: col.acento.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 14, color: col.acento.withValues(alpha: 0.6)),
            const SizedBox(width: 5),
            Text(
              'Adicionar card',
              style: TextStyle(
                fontSize: 11,
                color: col.acento.withValues(alpha: 0.6),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── LOADING
  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, __) => Opacity(
              opacity: _pulseAnim.value,
              child: Icon(Icons.view_kanban_outlined,
                  size: 48, color: _T.esmeralda),
            ),
          ),
          const SizedBox(height: 16),
          Text('Carregando funil...',
              style: TextStyle(
                  fontSize: 14,
                  color: _T.txt2,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  // ── FAB
  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: () => _abrirFormularioCard(ColunaKanban.lead),
      backgroundColor: _T.esmeralda,
      foregroundColor: _T.bg,
      elevation: 0,
      icon: const Icon(Icons.add, size: 18),
      label: const Text('Novo lead',
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5)),
    );
  }

  // ── AÇÕES
  void _moverCard(CardCRM card, ColunaKanban destino) {
    setState(() {
      _cards[card.coluna]?.remove(card);
      final novo = CardCRM(
        id: card.id,
        coluna: destino,
        titulo: card.titulo,
        cliente: card.cliente,
        ramo: card.ramo,
        valorEstimado: card.valorEstimado,
        probabilidade: card.probabilidade,
        dataFechamento: card.dataFechamento,
        corretor: card.corretor,
        tags: card.tags,
        diasNoFunil: card.diasNoFunil,
        ehRenovacao: card.ehRenovacao,
        motivoPerda: card.motivoPerda,
        totalAtividades: card.totalAtividades,
        atividadesPendentes: card.atividadesPendentes,
      );
      _cards[destino]?.add(novo);
    });
  }

  Future<void> _moverCardPerdido(CardCRM card, ColunaKanban destino) async {
    final motivoCtrl = TextEditingController();
    final resultado = await showDialog<String>(
      context: context,
      builder: (_) => _DialogMotivoPerdida(controller: motivoCtrl),
    );
    if (resultado != null && resultado.isNotEmpty) {
      setState(() {
        _cards[card.coluna]?.remove(card);
        final novo = CardCRM(
          id: card.id,
          coluna: destino,
          titulo: card.titulo,
          cliente: card.cliente,
          ramo: card.ramo,
          valorEstimado: card.valorEstimado,
          probabilidade: 0,
          dataFechamento: card.dataFechamento,
          corretor: card.corretor,
          tags: card.tags,
          diasNoFunil: card.diasNoFunil,
          ehRenovacao: card.ehRenovacao,
          motivoPerda: resultado,
          totalAtividades: card.totalAtividades,
          atividadesPendentes: card.atividadesPendentes,
        );
        _cards[destino]?.add(novo);
      });
    }
  }

  void _abrirFormularioCard(ColunaKanban coluna) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DialogNovoCard(
        colunaInicial: coluna,
        onSalvar: (card) {
          setState(() {
            _cards[card.coluna]?.add(card);
          });
        },
      ),
    );
  }

  void _abrirDetalheCard(CardCRM card) {
    showDialog(
      context: context,
      builder: (_) => _DialogDetalheCard(card: card),
    );
  }

  String _fReal(double v) => v == 0
      ? 'R\$ 0,00'
      : 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',').replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
}

// ─────────────────────────────────────────────────────────────
// DIALOG — MOTIVO DE PERDA
// ─────────────────────────────────────────────────────────────
class _DialogMotivoPerdida extends StatelessWidget {
  final TextEditingController controller;
  const _DialogMotivoPerdida({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: _T.surface1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 440,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _T.coralDim,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(Icons.cancel_outlined,
                      color: _T.coral, size: 18),
                ),
                const SizedBox(width: 12),
                Text('Marcar como Perdido',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _T.txt1)),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Informe o motivo da perda. Este dado alimenta os relatórios de análise.',
              style: TextStyle(fontSize: 13, color: _T.txt2, height: 1.5),
            ),
            const SizedBox(height: 16),
            Text('Motivo*',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _T.txt2,
                    letterSpacing: 0.5)),
            const SizedBox(height: 6),
            TextField(
              controller: controller,
              maxLines: 3,
              style: TextStyle(fontSize: 13, color: _T.txt1),
              decoration: InputDecoration(
                hintText: 'Ex: Preço acima do concorrente...',
                hintStyle: TextStyle(color: _T.txt3, fontSize: 13),
                filled: true,
                fillColor: _T.surface2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: _T.borda),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: _T.borda),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: _T.coral, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _T.txt2,
                      side: BorderSide(color: _T.borda),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (controller.text.trim().isNotEmpty) {
                        Navigator.of(context).pop(controller.text.trim());
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _T.coral,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Confirmar perda',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// DIALOG — NOVO CARD
// ─────────────────────────────────────────────────────────────
class _DialogNovoCard extends StatefulWidget {
  final ColunaKanban colunaInicial;
  final void Function(CardCRM) onSalvar;

  const _DialogNovoCard({
    required this.colunaInicial,
    required this.onSalvar,
  });

  @override
  State<_DialogNovoCard> createState() => _DialogNovoCardState();
}

class _DialogNovoCardState extends State<_DialogNovoCard> {
  final _formKey   = GlobalKey<FormState>();
  final _titulo    = TextEditingController();
  final _cliente   = TextEditingController();
  final _valor     = TextEditingController();
  final _dataFech  = TextEditingController();
  final _corretor  = TextEditingController();

  late ColunaKanban _coluna;
  String _ramo = 'Auto';
  int _prob = 50;
  bool _ehRenovacao = false;

  @override
  void initState() {
    super.initState();
    _coluna = widget.colunaInicial;
  }

  @override
  void dispose() {
    _titulo.dispose();
    _cliente.dispose();
    _valor.dispose();
    _dataFech.dispose();
    _corretor.dispose();
    super.dispose();
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;
    final card = CardCRM(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      coluna: _coluna,
      titulo: _titulo.text.trim(),
      cliente: _cliente.text.trim(),
      ramo: _ramo,
      valorEstimado: double.tryParse(_valor.text.replaceAll(',', '.')) ?? 0,
      probabilidade: _prob,
      dataFechamento: _dataFech.text.trim(),
      corretor: _corretor.text.trim().isEmpty ? 'Eu' : _corretor.text.trim(),
      tags: [],
      diasNoFunil: 0,
      ehRenovacao: _ehRenovacao,
      totalAtividades: 0,
      atividadesPendentes: 0,
    );
    widget.onSalvar(card);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: _T.surface1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 480,
        constraints: const BoxConstraints(maxHeight: 620),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _coluna.acentoDim,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                border: Border(
                  bottom: BorderSide(
                      color: _coluna.acento.withValues(alpha: 0.3)),
                ),
              ),
              child: Row(
                children: [
                  Icon(_coluna.icone, color: _coluna.acento, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    'Novo card — ${_coluna.titulo}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _coluna.acento,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(Icons.close, color: _T.txt3, size: 18),
                  ),
                ],
              ),
            ),

            // Formulário
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Coluna destino
                      _lbl('Coluna'),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ColunaKanban.values.map((c) {
                            final sel = _coluna == c;
                            return GestureDetector(
                              onTap: () => setState(() => _coluna = c),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: sel ? c.acentoDim : _T.surface2,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: sel
                                        ? c.acento.withValues(alpha: 0.6)
                                        : _T.borda,
                                  ),
                                ),
                                child: Text(
                                  c.titulo,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: sel ? c.acento : _T.txt3,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 16),
                      _campo('Título do negócio*', _titulo,
                          hint: 'Ex: Seguro Auto — Honda Civic 2024'),
                      const SizedBox(height: 12),
                      _campo('Cliente*', _cliente,
                          hint: 'Nome do cliente'),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _lbl('Ramo'),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  initialValue: _ramo,
                                  dropdownColor: _T.surface2,
                                  style: TextStyle(
                                      fontSize: 13, color: _T.txt1),
                                  decoration: _dec(''),
                                  items: ['Auto', 'Vida', 'Saúde',
                                    'Residencial', 'Empresarial']
                                      .map((o) => DropdownMenuItem(
                                          value: o, child: Text(o)))
                                      .toList(),
                                  onChanged: (v) =>
                                      setState(() => _ramo = v!),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _campo('Valor estimado (R\$)', _valor,
                                hint: '0,00', numero: true),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _campo('Data prevista fechamento',
                                _dataFech, hint: 'DD/MM/AAAA'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _campo('Corretor responsável',
                                _corretor, hint: 'Nome'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      _lbl('Probabilidade de fechamento: $_prob%'),
                      const SizedBox(height: 6),
                      SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: _coluna.acento,
                          inactiveTrackColor: _T.surface2,
                          thumbColor: _coluna.acento,
                          overlayColor:
                              _coluna.acento.withValues(alpha: 0.2),
                          trackHeight: 4,
                        ),
                        child: Slider(
                          value: _prob.toDouble(),
                          min: 0,
                          max: 100,
                          divisions: 20,
                          onChanged: (v) =>
                              setState(() => _prob = v.round()),
                        ),
                      ),

                      const SizedBox(height: 8),
                      // Toggle renovação
                      GestureDetector(
                        onTap: () =>
                            setState(() => _ehRenovacao = !_ehRenovacao),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: _ehRenovacao
                                    ? _T.ouro
                                    : _T.surface2,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: _ehRenovacao
                                      ? _T.ouro
                                      : _T.borda,
                                ),
                              ),
                              child: _ehRenovacao
                                  ? Icon(Icons.check,
                                      size: 12, color: _T.bg)
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            Text('Este card é uma renovação',
                                style: TextStyle(
                                    fontSize: 13, color: _T.txt2)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: _T.borda)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _T.txt2,
                        side: BorderSide(color: _T.borda),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _salvar,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Criar card',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _coluna.acento,
                        foregroundColor: _T.bg,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lbl(String t) => Text(t,
      style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _T.txt2,
          letterSpacing: 0.3));

  Widget _campo(String label, TextEditingController ctrl,
      {String? hint, bool numero = false, bool obrig = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _lbl(label),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: numero ? TextInputType.number : TextInputType.text,
          style: TextStyle(fontSize: 13, color: _T.txt1),
          decoration: _dec(hint ?? ''),
          validator: obrig
              ? (v) => (v == null || v.isEmpty) ? 'Obrigatório' : null
              : null,
        ),
      ],
    );
  }

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: _T.txt3, fontSize: 12),
        filled: true,
        fillColor: _T.surface2,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: _T.borda)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: _T.borda)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
                color: _coluna.acento, width: 1.5)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: _T.coral)),
      );
}

// ─────────────────────────────────────────────────────────────
// DIALOG — DETALHE DO CARD
// ─────────────────────────────────────────────────────────────
class _DialogDetalheCard extends StatelessWidget {
  final CardCRM card;
  const _DialogDetalheCard({required this.card});

  String _fReal(double v) => v == 0
      ? 'R\$ 0,00'
      : 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',').replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

  @override
  Widget build(BuildContext context) {
    final col = card.coluna;
    return Dialog(
      backgroundColor: _T.surface1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        constraints: const BoxConstraints(maxHeight: 580),
        child: Column(
          children: [
            // Header colorido
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: col.acentoDim,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: col.acento.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                    color: col.acento.withValues(alpha: 0.4)),
                              ),
                              child: Text(col.titulo,
                                  style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: col.acento,
                                      letterSpacing: 1)),
                            ),
                            if (card.ehRenovacao) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: _T.ouroDim,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text('RENOVAÇÃO',
                                    style: TextStyle(
                                        fontSize: 9,
                                        color: _T.ouro,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.5)),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(card.titulo,
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: _T.txt1)),
                        const SizedBox(height: 2),
                        Text(card.cliente,
                            style: TextStyle(
                                fontSize: 13, color: _T.txt2)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(Icons.close,
                        color: _T.txt3, size: 20),
                  ),
                ],
              ),
            ),

            // Conteúdo
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Valor em destaque
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _T.surface2,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: col.acento.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Valor estimado',
                                  style: TextStyle(
                                      fontSize: 10, color: _T.txt3)),
                              Text(_fReal(card.valorEstimado),
                                  style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      color: col.acento)),
                            ],
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Probabilidade',
                                  style: TextStyle(
                                      fontSize: 10, color: _T.txt3)),
                              Text('${card.probabilidade}%',
                                  style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      color: col.acento)),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Informações
                    _info('Ramo', card.ramo),
                    _info('Corretor', card.corretor),
                    _info('Fechamento previsto', card.dataFechamento),
                    _info('Dias no funil', '${card.diasNoFunil} dias'),
                    _info('Atividades',
                        '${card.totalAtividades} total / ${card.atividadesPendentes} pendentes'),

                    if (card.motivoPerda != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _T.coralDim,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: _T.coral.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline,
                                color: _T.coral, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text('Motivo da perda',
                                      style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: _T.coral)),
                                  const SizedBox(height: 3),
                                  Text(card.motivoPerda!,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: _T.txt2)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                    // Barra de prob
                    Text('Probabilidade de fechamento',
                        style: TextStyle(
                            fontSize: 10,
                            color: _T.txt3,
                            letterSpacing: 0.5)),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: card.probabilidade / 100,
                        backgroundColor: _T.surface2,
                        valueColor:
                            AlwaysStoppedAnimation(col.acento),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: _T.borda)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, size: 14),
                      label: const Text('Fechar'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _T.txt2,
                        side: BorderSide(color: _T.borda),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.edit_outlined, size: 14),
                      label: const Text('Editar card'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: col.acento,
                        foregroundColor: _T.bg,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 150,
            child: Text(label,
                style: TextStyle(fontSize: 12, color: _T.txt3)),
          ),
          Expanded(
            child: Text(valor,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _T.txt1)),
          ),
        ],
      ),
    );
  }
}