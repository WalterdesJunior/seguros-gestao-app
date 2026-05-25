import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ─────────────────────────────────────────────────────────────
// DESIGN SYSTEM — TEMA EDITORIAL / DOCUMENTAL
// ─────────────────────────────────────────────────────────────
class _C {
  static const bg          = Color(0xFFFAF8F5);
  static const superficie  = Colors.white;
  // ignore: unused_field
  static const superficie2 = Color(0xFFF5F2EE);
  static const primario    = Color(0xFF1A1A2E);
  static const ambar       = Color(0xFFD97706);
  static const ambarClaro  = Color(0xFFFEF3C7);
  static const ambarTexto  = Color(0xFF92400E);
  static const coral       = Color(0xFFDC2626);
  static const coralClaro  = Color(0xFFFEE2E2);
  static const coralTexto  = Color(0xFF991B1B);
  static const musgo       = Color(0xFF15803D);
  static const musgoClaro  = Color(0xFFDCFCE7);
  static const musgoTexto  = Color(0xFF14532D);
  static const ardosia     = Color(0xFF475569);
  static const ardosiaClaro= Color(0xFFF1F5F9);
  static const ardosiaTexto= Color(0xFF1E293B);
  static const azulAco     = Color(0xFF1D4ED8);
  static const azulAcoClaro= Color(0xFFEFF6FF);
  static const borda       = Color(0xFFE7E2DA);
  static const textoSec    = Color(0xFF6B7280);
  static const textoTer    = Color(0xFF9CA3AF);
}

enum StatusSinistro { aviso, vistoria, emAnalise, indenizado, recusado, encerrado }

extension StatusSinistroExt on StatusSinistro {
  String get label => switch (this) {
    StatusSinistro.aviso      => 'Aviso',
    StatusSinistro.vistoria   => 'Vistoria',
    StatusSinistro.emAnalise  => 'Em Análise',
    StatusSinistro.indenizado => 'Indenizado',
    StatusSinistro.recusado   => 'Recusado',
    StatusSinistro.encerrado  => 'Encerrado',
  };
  Color get cor => switch (this) {
    StatusSinistro.aviso      => _C.ambar,
    StatusSinistro.vistoria   => _C.azulAco,
    StatusSinistro.emAnalise  => _C.ardosia,
    StatusSinistro.indenizado => _C.musgo,
    StatusSinistro.recusado   => _C.coral,
    StatusSinistro.encerrado  => _C.textoSec,
  };
  Color get corClara => switch (this) {
    StatusSinistro.aviso      => _C.ambarClaro,
    StatusSinistro.vistoria   => _C.azulAcoClaro,
    StatusSinistro.emAnalise  => _C.ardosiaClaro,
    StatusSinistro.indenizado => _C.musgoClaro,
    StatusSinistro.recusado   => _C.coralClaro,
    StatusSinistro.encerrado  => _C.ardosiaClaro,
  };
  Color get corTexto => switch (this) {
    StatusSinistro.aviso      => _C.ambarTexto,
    StatusSinistro.vistoria   => _C.azulAco,
    StatusSinistro.emAnalise  => _C.ardosiaTexto,
    StatusSinistro.indenizado => _C.musgoTexto,
    StatusSinistro.recusado   => _C.coralTexto,
    StatusSinistro.encerrado  => _C.textoSec,
  };
  IconData get icone => switch (this) {
    StatusSinistro.aviso      => Icons.notifications_active_outlined,
    StatusSinistro.vistoria   => Icons.search_outlined,
    StatusSinistro.emAnalise  => Icons.manage_search_outlined,
    StatusSinistro.indenizado => Icons.check_circle_outlined,
    StatusSinistro.recusado   => Icons.cancel_outlined,
    StatusSinistro.encerrado  => Icons.lock_outline,
  };
  int get ordem => switch (this) {
    StatusSinistro.aviso      => 0,
    StatusSinistro.vistoria   => 1,
    StatusSinistro.emAnalise  => 2,
    StatusSinistro.indenizado => 3,
    StatusSinistro.recusado   => 3,
    StatusSinistro.encerrado  => 4,
  };
}

class EventoTimeline {
  final String id;
  final StatusSinistro status;
  final String descricao;
  final String usuario;
  final String dataHora;
  const EventoTimeline({required this.id, required this.status, required this.descricao, required this.usuario, required this.dataHora});
}

class DocumentoSinistro {
  final String id;
  final String nome;
  final String tipo;
  final String tamanho;
  final String dataEnvio;
  const DocumentoSinistro({required this.id, required this.nome, required this.tipo, required this.tamanho, required this.dataEnvio});
}

class Sinistro {
  final String id;
  final String numero;
  final String clienteNome;
  final String apoliceNumero;
  final String seguradora;
  final String ramo;
  final String tipoSinistro;
  final StatusSinistro status;
  final String dataOcorrencia;
  final String dataAviso;
  final String? dataVistoria;
  final String? dataIndenizacao;
  final double? valorIndenizado;
  final String descricaoOcorrencia;
  final String? motivoRecusa;
  final String? empresaVistoria;
  final List<EventoTimeline> timeline;
  final List<DocumentoSinistro> documentos;
  final int diasAberto;
  const Sinistro({required this.id, required this.numero, required this.clienteNome, required this.apoliceNumero, required this.seguradora, required this.ramo, required this.tipoSinistro, required this.status, required this.dataOcorrencia, required this.dataAviso, required this.descricaoOcorrencia, required this.timeline, required this.documentos, required this.diasAberto, this.dataVistoria, this.dataIndenizacao, this.valorIndenizado, this.motivoRecusa, this.empresaVistoria});
}

// ─────────────────────────────────────────────────────────────
// TELA PRINCIPAL
// ─────────────────────────────────────────────────────────────
class SinistrosScreen extends StatefulWidget {
  final bool standalone;
  const SinistrosScreen({super.key, this.standalone = true});
  @override
  State<SinistrosScreen> createState() => _SinistrosScreenState();
}

class _SinistrosScreenState extends State<SinistrosScreen>
    with SingleTickerProviderStateMixin {
  final _busca = TextEditingController();
  bool _loading = false;
  List<Sinistro> _sinistros = [];
  StatusSinistro? _filtroStatus;
  String _filtroRamo = 'Todos';
  late AnimationController _shimmerCtrl;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    _carregar();
    _busca.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    _busca.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 400));
    setState(() { _sinistros = []; _loading = false; });
  }

  List<Sinistro> get _filtrados {
    final q = _busca.text.toLowerCase();
    return _sinistros.where((s) {
      final buscaOk = q.isEmpty || s.numero.toLowerCase().contains(q) || s.clienteNome.toLowerCase().contains(q) || s.tipoSinistro.toLowerCase().contains(q);
      final statusOk = _filtroStatus == null || s.status == _filtroStatus;
      final ramoOk   = _filtroRamo == 'Todos' || s.ramo == _filtroRamo;
      return buscaOk && statusOk && ramoOk;
    }).toList();
  }

  int get _ativos => _sinistros.where((s) => s.status != StatusSinistro.encerrado && s.status != StatusSinistro.indenizado && s.status != StatusSinistro.recusado).length;
  double get _totalIndenizado => _sinistros.where((s) => s.status == StatusSinistro.indenizado).fold(0, (s, sin) => s + (sin.valorIndenizado ?? 0));

  @override
  Widget build(BuildContext context) {
    final body = Column(
      children: [
        _buildTopBar(),
        _buildKPIs(),
        _buildFiltros(),
        Expanded(child: _loading ? _buildLoading() : _sinistros.isEmpty ? _buildEmptyState() : _buildLista()),
      ],
    );
    if (!widget.standalone) return ColoredBox(color: _C.bg, child: body);
    return Scaffold(backgroundColor: _C.bg, body: body, floatingActionButton: _buildFAB());
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      decoration: const BoxDecoration(color: _C.superficie, border: Border(bottom: BorderSide(color: _C.borda, width: 0.5))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 4, height: 24, decoration: BoxDecoration(color: _C.coral, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 10),
              const Text('Sinistros', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: _C.primario, letterSpacing: -0.5)),
            ]),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Text(_sinistros.isEmpty ? 'Nenhum sinistro registrado' : '${_filtrados.length} de ${_sinistros.length} sinistro(s)', style: const TextStyle(fontSize: 13, color: _C.textoSec)),
            ),
          ]),
          const Spacer(),
          IconButton(onPressed: _carregar, icon: const Icon(Icons.refresh_outlined, color: _C.textoSec, size: 20), tooltip: 'Atualizar'),
        ],
      ),
    );
  }

  Widget _buildKPIs() {
    final contagem = {for (var s in StatusSinistro.values) s: _sinistros.where((sin) => sin.status == s).length};
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      color: _C.superficie,
      child: Row(children: [
        _kpi('Ativos', '$_ativos', Icons.warning_amber_outlined, _C.ambar, _C.ambarClaro, sub: 'em acompanhamento'),
        _divider(),
        _kpi('Vistoria', '${contagem[StatusSinistro.vistoria]}', Icons.search_outlined, _C.azulAco, _C.azulAcoClaro, sub: 'aguardando laudo'),
        _divider(),
        _kpi('Indenizados', '${contagem[StatusSinistro.indenizado]}', Icons.check_circle_outlined, _C.musgo, _C.musgoClaro, sub: 'encerrados com pag.'),
        _divider(),
        _kpi('Total pago', _fReal(_totalIndenizado), Icons.account_balance_outlined, _C.musgo, _C.musgoClaro, sub: 'indenizações'),
        _divider(),
        _kpi('Recusados', '${contagem[StatusSinistro.recusado]}', Icons.cancel_outlined, _C.coral, _C.coralClaro, sub: 'negados'),
      ]),
    );
  }

  Widget _kpi(String label, String valor, IconData icon, Color cor, Color corClara, {String sub = ''}) {
    return Expanded(child: Row(children: [
      Container(width: 36, height: 36, decoration: BoxDecoration(color: corClara, borderRadius: BorderRadius.circular(9)), child: Icon(icon, color: cor, size: 18)),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(valor, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: cor), overflow: TextOverflow.ellipsis),
        Text(label, style: const TextStyle(fontSize: 11, color: _C.primario, fontWeight: FontWeight.w600)),
        if (sub.isNotEmpty) Text(sub, style: const TextStyle(fontSize: 10, color: _C.textoSec)),
      ])),
    ]));
  }

  Widget _divider() => Container(width: 0.5, height: 36, color: _C.borda, margin: const EdgeInsets.symmetric(horizontal: 12));

  Widget _buildFiltros() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: const BoxDecoration(color: _C.superficie, border: Border(top: BorderSide(color: _C.borda, width: 0.5), bottom: BorderSide(color: _C.borda, width: 0.5))),
      child: Row(children: [
        Expanded(flex: 3, child: SizedBox(height: 38, child: TextField(
          controller: _busca,
          style: const TextStyle(fontSize: 13, color: _C.primario),
          decoration: InputDecoration(
            hintText: 'Buscar por número, cliente ou tipo...',
            hintStyle: const TextStyle(fontSize: 13, color: _C.textoTer),
            prefixIcon: const Icon(Icons.search, size: 18, color: _C.textoSec),
            filled: true, fillColor: _C.bg,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _C.borda)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _C.borda)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _C.ambar, width: 1.5)),
          ),
        ))),
        const SizedBox(width: 10),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
          _chipStatus(null, 'Todos'),
          ...StatusSinistro.values.map((s) => _chipStatus(s, s.label)),
        ])),
        const SizedBox(width: 10),
        _dropRamo(),
      ]),
    );
  }

  Widget _chipStatus(StatusSinistro? status, String label) {
    final sel = _filtroStatus == status;
    final cor = status?.cor ?? _C.primario;
    final corClara = status?.corClara ?? _C.ardosiaClaro;
    return GestureDetector(
      onTap: () => setState(() => _filtroStatus = status),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: sel ? cor : corClara, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? cor : Colors.transparent, width: 1.5)),
        child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: sel ? Colors.white : (status?.corTexto ?? _C.primario))),
      ),
    );
  }

  Widget _dropRamo() {
    return Container(
      height: 38, padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: _C.bg, border: Border.all(color: _C.borda), borderRadius: BorderRadius.circular(8)),
      child: DropdownButtonHideUnderline(child: DropdownButton<String>(
        value: _filtroRamo, isDense: true,
        style: const TextStyle(fontSize: 12, color: _C.primario),
        items: ['Todos', 'Auto', 'Vida', 'Saúde', 'Residencial'].map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
        onChanged: (v) => setState(() => _filtroRamo = v!),
      )),
    );
  }

  Widget _buildLista() {
    if (_filtrados.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.search_off_outlined, size: 48, color: _C.textoTer),
        const SizedBox(height: 12),
        const Text('Nenhum sinistro encontrado', style: TextStyle(fontSize: 15, color: _C.textoSec)),
        TextButton(onPressed: () { _busca.clear(); setState(() { _filtroStatus = null; _filtroRamo = 'Todos'; }); }, child: const Text('Limpar filtros')),
      ]));
    }
    return ListView.builder(padding: const EdgeInsets.all(24), itemCount: _filtrados.length, itemBuilder: (_, i) => _buildCardSinistro(_filtrados[i], i));
  }

  Widget _buildCardSinistro(Sinistro s, int idx) {
    return GestureDetector(
      onTap: () => _abrirDetalhe(s),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: _C.superficie, borderRadius: BorderRadius.circular(12), border: Border.all(color: _C.borda, width: 0.5),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))]),
        child: Column(children: [
          Container(height: 3, decoration: BoxDecoration(color: s.status.cor, borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)))),
          Padding(padding: const EdgeInsets.all(16), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 52, height: 52, decoration: BoxDecoration(color: s.status.corClara, borderRadius: BorderRadius.circular(10)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(s.status.icone, color: s.status.cor, size: 20),
                const SizedBox(height: 2),
                Text('#${(idx + 1).toString().padLeft(2, '0')}', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: s.status.corTexto)),
              ])),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(s.numero, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _C.primario, letterSpacing: 0.3))),
                _badge(s.status.label, s.status.cor, s.status.corClara, s.status.corTexto),
              ]),
              const SizedBox(height: 4),
              Text(s.clienteNome, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _C.primario)),
              const SizedBox(height: 2),
              Row(children: [
                const Icon(Icons.shield_outlined, size: 11, color: _C.textoSec), const SizedBox(width: 4),
                Text(s.apoliceNumero, style: const TextStyle(fontSize: 11, color: _C.textoSec)), const SizedBox(width: 10),
                const Icon(Icons.local_offer_outlined, size: 11, color: _C.textoSec), const SizedBox(width: 4),
                Text(s.tipoSinistro, style: const TextStyle(fontSize: 11, color: _C.textoSec)),
              ]),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: s.diasAberto > 30 ? _C.coralClaro : _C.ardosiaClaro, borderRadius: BorderRadius.circular(6)),
                child: Text('${s.diasAberto}d aberto', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: s.diasAberto > 30 ? _C.coralTexto : _C.ardosiaTexto)),
              ),
              const SizedBox(height: 6),
              if (s.valorIndenizado != null) Text(_fReal(s.valorIndenizado!), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _C.musgo)),
              const SizedBox(height: 4),
              Text('Ocorrência: ${s.dataOcorrencia}', style: const TextStyle(fontSize: 10, color: _C.textoSec)),
            ]),
          ])),
          Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 14), child: _buildMiniTimeline(s)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(color: _C.bg, borderRadius: BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12)), border: Border(top: BorderSide(color: _C.borda, width: 0.5))),
            child: Row(children: [
              const Icon(Icons.business_outlined, size: 12, color: _C.textoSec), const SizedBox(width: 5),
              Text(s.seguradora, style: const TextStyle(fontSize: 11, color: _C.textoSec)), const SizedBox(width: 12),
              Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: _C.ardosiaClaro, borderRadius: BorderRadius.circular(4)),
                child: Text(s.ramo, style: const TextStyle(fontSize: 10, color: _C.ardosiaTexto, fontWeight: FontWeight.w600))),
              const Spacer(),
              const Icon(Icons.attach_file, size: 12, color: _C.textoSec), const SizedBox(width: 3),
              Text('${s.documentos.length} doc(s)', style: const TextStyle(fontSize: 11, color: _C.textoSec)), const SizedBox(width: 12),
              const Text('Ver detalhes →', style: TextStyle(fontSize: 11, color: _C.ambar, fontWeight: FontWeight.w600)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _buildMiniTimeline(Sinistro s) {
    final etapas = [StatusSinistro.aviso, StatusSinistro.vistoria, StatusSinistro.emAnalise, StatusSinistro.indenizado];
    final atual = s.status.ordem;
    return Row(children: etapas.asMap().entries.expand((e) sync* {
      final idx = e.key; final etapa = e.value;
      final completo = idx <= atual && s.status != StatusSinistro.recusado;
      final ativo = idx == atual;
      yield Expanded(child: Column(children: [
        Container(height: 3, decoration: BoxDecoration(color: completo ? etapa.cor : _C.borda, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 4),
        Text(etapa.label, style: TextStyle(fontSize: 8, fontWeight: ativo ? FontWeight.w700 : FontWeight.normal, color: ativo ? etapa.cor : _C.textoTer), textAlign: TextAlign.center),
      ]));
      if (idx < etapas.length - 1) yield const SizedBox(width: 4);
    }).toList());
  }

  Widget _buildEmptyState() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: 100, height: 100,
        decoration: BoxDecoration(color: _C.ambarClaro, shape: BoxShape.circle, border: Border.all(color: _C.ambar.withValues(alpha: 0.3), width: 2)),
        child: const Icon(Icons.health_and_safety_outlined, size: 48, color: _C.ambar)),
      const SizedBox(height: 24),
      const Text('Nenhum sinistro registrado', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _C.primario, letterSpacing: -0.5)),
      const SizedBox(height: 10),
      const Text('Quando um segurado acionar o seguro, registre\no sinistro aqui e acompanhe toda a jornada.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: _C.textoSec, height: 1.6)),
      const SizedBox(height: 32),
      ElevatedButton.icon(
        onPressed: () => _abrirFormulario(context),
        icon: const Icon(Icons.add, size: 16),
        label: const Text('Registrar sinistro', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        style: ElevatedButton.styleFrom(backgroundColor: _C.ambar, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
      ),
    ]));
  }

  Widget _buildLoading() => const Center(child: CircularProgressIndicator(color: _C.ambar));

  Widget _buildFAB() => FloatingActionButton.extended(
    onPressed: () => _abrirFormulario(context),
    backgroundColor: _C.primario, foregroundColor: Colors.white, elevation: 2,
    icon: const Icon(Icons.add, size: 18),
    label: const Text('Registrar sinistro', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
  );

  void _abrirDetalhe(Sinistro s) => showDialog(context: context, builder: (_) => DetalhesSinistroDialog(sinistro: s));
  void _abrirFormulario(BuildContext ctx) => showDialog(context: ctx, barrierDismissible: false, builder: (_) => FormularioSinistroDialog(onSalvar: (s) => setState(() => _sinistros.insert(0, s))));

  Widget _badge(String t, Color cor, Color corClara, Color corTexto) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: corClara, borderRadius: BorderRadius.circular(20)),
    child: Text(t, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: corTexto)),
  );

  String _fReal(double v) => v == 0 ? 'R\$ 0,00' : 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',').replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
}

// ─────────────────────────────────────────────────────────────
// DETALHE DO SINISTRO
// ─────────────────────────────────────────────────────────────
class DetalhesSinistroDialog extends StatefulWidget {
  final Sinistro sinistro;
  const DetalhesSinistroDialog({super.key, required this.sinistro});
  @override
  State<DetalhesSinistroDialog> createState() => _DetalhesSinistroDialogState();
}

class _DetalhesSinistroDialogState extends State<DetalhesSinistroDialog> {
  int _aba = 0;
  final _abas = ['Dados', 'Timeline', 'Documentos'];

  String _fReal(double v) => v == 0 ? 'R\$ 0,00' : 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',').replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

  @override
  Widget build(BuildContext context) {
    final s = widget.sinistro;
    return Dialog(
      backgroundColor: _C.bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(width: 640, height: MediaQuery.of(context).size.height * 0.82, child: Column(children: [
        _buildHeader(s), _buildAbas(),
        const Divider(height: 1, color: _C.borda),
        Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: _buildConteudo(s))),
      ])),
    );
  }

  Widget _buildHeader(Sinistro s) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(color: _C.superficie, borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)), border: Border(bottom: BorderSide(color: _C.borda, width: 0.5))),
      child: Row(children: [
        Container(width: 4, height: 44, decoration: BoxDecoration(color: s.status.cor, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.numero, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _C.primario, letterSpacing: 0.5)),
          const SizedBox(height: 2),
          Text('${s.clienteNome} · ${s.tipoSinistro}', style: const TextStyle(fontSize: 13, color: _C.textoSec)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: s.status.corClara, borderRadius: BorderRadius.circular(20), border: Border.all(color: s.status.cor.withValues(alpha: 0.3))),
          child: Row(children: [Icon(s.status.icone, size: 13, color: s.status.cor), const SizedBox(width: 5), Text(s.status.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: s.status.corTexto))]),
        ),
        const SizedBox(width: 12),
        GestureDetector(onTap: () => Navigator.of(context).pop(), child: const Icon(Icons.close, color: _C.textoSec)),
      ]),
    );
  }

  Widget _buildAbas() {
    return Container(color: _C.superficie, child: Row(children: _abas.asMap().entries.map((e) {
      final sel = _aba == e.key;
      return GestureDetector(
        onTap: () => setState(() => _aba = e.key),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: sel ? _C.ambar : Colors.transparent, width: 2))),
          child: Text(e.value, style: TextStyle(fontSize: 13, fontWeight: sel ? FontWeight.w700 : FontWeight.normal, color: sel ? _C.ambar : _C.textoSec)),
        ),
      );
    }).toList()));
  }

  Widget _buildConteudo(Sinistro s) => switch (_aba) { 0 => _buildDados(s), 1 => _buildTimeline(s), 2 => _buildDocumentos(s), _ => const SizedBox() };

  Widget _buildDados(Sinistro s) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (s.valorIndenizado != null) Container(
        padding: const EdgeInsets.all(16), margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(color: _C.musgoClaro, borderRadius: BorderRadius.circular(10), border: Border.all(color: _C.musgo.withValues(alpha: 0.3))),
        child: Row(children: [
          const Icon(Icons.check_circle_outlined, color: _C.musgo, size: 28), const SizedBox(width: 14),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Valor indenizado', style: TextStyle(fontSize: 11, color: _C.musgoTexto)),
            Text(_fReal(s.valorIndenizado!), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: _C.musgo)),
          ]),
          const Spacer(),
          if (s.dataIndenizacao != null) Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Text('Data pagamento', style: TextStyle(fontSize: 10, color: _C.musgoTexto)),
            Text(s.dataIndenizacao!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _C.musgo)),
          ]),
        ]),
      ),
      if (s.motivoRecusa != null) Container(
        padding: const EdgeInsets.all(14), margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(color: _C.coralClaro, borderRadius: BorderRadius.circular(10), border: Border.all(color: _C.coral.withValues(alpha: 0.3))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.cancel_outlined, color: _C.coral, size: 18), const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Motivo da recusa', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _C.coralTexto)),
            const SizedBox(height: 4),
            Text(s.motivoRecusa!, style: const TextStyle(fontSize: 13, color: _C.coralTexto)),
          ])),
        ]),
      ),
      const SizedBox(height: 4),
      _grupo('Identificação', [_info('Número', s.numero), _info('Cliente', s.clienteNome), _info('Apólice', s.apoliceNumero), _info('Seguradora', s.seguradora), _info('Ramo', s.ramo), _info('Tipo', s.tipoSinistro)]),
      _grupo('Datas', [_info('Ocorrência', s.dataOcorrencia), _info('Aviso', s.dataAviso), if (s.dataVistoria != null) _info('Vistoria', s.dataVistoria!), _info('Dias aberto', '${s.diasAberto} dias')]),
      _grupo('Ocorrência', [Padding(padding: const EdgeInsets.all(14), child: Text(s.descricaoOcorrencia, style: const TextStyle(fontSize: 13, color: _C.primario, height: 1.6)))]),
      if (s.empresaVistoria != null) _grupo('Vistoria', [_info('Empresa', s.empresaVistoria!)]),
    ]);
  }

  Widget _buildTimeline(Sinistro s) {
    if (s.timeline.isEmpty) {
      return const Center(child: Padding(padding: EdgeInsets.all(40), child: Column(children: [
        Icon(Icons.timeline_outlined, size: 40, color: _C.textoTer), SizedBox(height: 12),
        Text('Nenhum evento registrado', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _C.primario)),
        SizedBox(height: 6),
        Text('Os eventos aparecerão aqui conforme o progresso.', style: TextStyle(fontSize: 13, color: _C.textoSec), textAlign: TextAlign.center),
      ])));
    }
    return Column(children: s.timeline.asMap().entries.map((e) => _eventoTimeline(e.value, e.key == s.timeline.length - 1)).toList());
  }

  Widget _eventoTimeline(EventoTimeline evt, bool ultimo) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Column(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: evt.status.corClara, shape: BoxShape.circle, border: Border.all(color: evt.status.cor.withValues(alpha: 0.4), width: 1.5)), child: Icon(evt.status.icone, color: evt.status.cor, size: 16)),
        if (!ultimo) Container(width: 2, height: 50, color: _C.borda, margin: const EdgeInsets.symmetric(vertical: 4)),
      ]),
      const SizedBox(width: 14),
      Expanded(child: Container(
        margin: EdgeInsets.only(bottom: ultimo ? 0 : 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: _C.superficie, borderRadius: BorderRadius.circular(10), border: Border.all(color: _C.borda, width: 0.5)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(color: evt.status.corClara, borderRadius: BorderRadius.circular(4)), child: Text(evt.status.label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: evt.status.corTexto))),
            const Spacer(),
            Text(evt.dataHora, style: const TextStyle(fontSize: 10, color: _C.textoSec)),
          ]),
          const SizedBox(height: 8),
          Text(evt.descricao, style: const TextStyle(fontSize: 13, color: _C.primario, height: 1.5)),
          const SizedBox(height: 6),
          Row(children: [const Icon(Icons.person_outline, size: 11, color: _C.textoSec), const SizedBox(width: 4), Text(evt.usuario, style: const TextStyle(fontSize: 11, color: _C.textoSec))]),
        ]),
      )),
    ]);
  }

  Widget _buildDocumentos(Sinistro s) {
    if (s.documentos.isEmpty) {
      return Center(child: Padding(padding: const EdgeInsets.all(40), child: Column(children: [
        const Icon(Icons.folder_open_outlined, size: 40, color: _C.textoTer), const SizedBox(height: 12),
        const Text('Pasta vazia', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _C.primario)),
        const SizedBox(height: 6),
        const Text('Adicione fotos, laudos e documentos do sinistro.', style: TextStyle(fontSize: 13, color: _C.textoSec), textAlign: TextAlign.center),
        const SizedBox(height: 20),
        ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.upload_outlined, size: 16), label: const Text('Enviar documento'), style: ElevatedButton.styleFrom(backgroundColor: _C.primario, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)))),
      ])));
    }
    return Column(children: s.documentos.map((d) {
      final cor = d.tipo == 'foto' ? _C.azulAco : d.tipo == 'laudo' ? _C.ambar : _C.ardosia;
      final icon = d.tipo == 'foto' ? Icons.image_outlined : d.tipo == 'laudo' ? Icons.assignment_outlined : Icons.attach_file;
      return Container(
        margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: _C.superficie, borderRadius: BorderRadius.circular(8), border: Border.all(color: _C.borda, width: 0.5)),
        child: Row(children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: cor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: cor, size: 18)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(d.nome, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: _C.primario)),
            Text('${d.tamanho} · ${d.dataEnvio}', style: const TextStyle(fontSize: 11, color: _C.textoSec)),
          ])),
          IconButton(onPressed: () {}, icon: const Icon(Icons.download_outlined, size: 18, color: _C.textoSec), tooltip: 'Baixar'),
        ]),
      );
    }).toList());
  }

  Widget _grupo(String titulo, List<Widget> filhos) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(titulo, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _C.textoSec, letterSpacing: 1)),
    const SizedBox(height: 8),
    Container(decoration: BoxDecoration(color: _C.superficie, border: Border.all(color: _C.borda, width: 0.5), borderRadius: BorderRadius.circular(8)), child: Column(children: filhos)),
    const SizedBox(height: 20),
  ]);

  Widget _info(String label, String valor) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
    child: Row(children: [
      SizedBox(width: 120, child: Text(label, style: const TextStyle(fontSize: 12, color: _C.textoSec))),
      Expanded(child: Text(valor, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: _C.primario))),
    ]),
  );
}

// ─────────────────────────────────────────────────────────────
// FORMULÁRIO DE NOVO SINISTRO
// ─────────────────────────────────────────────────────────────
class FormularioSinistroDialog extends StatefulWidget {
  final void Function(Sinistro) onSalvar;
  const FormularioSinistroDialog({super.key, required this.onSalvar});
  @override
  State<FormularioSinistroDialog> createState() => _FormularioSinistroDialogState();
}

class _FormularioSinistroDialogState extends State<FormularioSinistroDialog> {
  final _formKey   = GlobalKey<FormState>();
  bool _loading    = false;
  final _numero    = TextEditingController();
  final _cliente   = TextEditingController();
  final _apolice   = TextEditingController();
  final _seguradora= TextEditingController();
  final _descricao = TextEditingController();
  String _ramo     = 'Auto';
  String _tipo     = 'Colisão';
  String _dataOco  = '';
  String _dataAvi  = '';

  @override
  void dispose() {
    for (final c in [_numero, _cliente, _apolice, _seguradora, _descricao]) { c.dispose(); }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid == null) throw Exception('Usuário não autenticado');
      await Supabase.instance.client.from('sinistros').insert({
        'corretor_id': uid, 'numero': _numero.text.trim(), 'cliente_id': _cliente.text.trim(),
        'apolice_id': _apolice.text.trim(), 'seguradora_nome': _seguradora.text.trim(),
        'ramo_tipo': _ramo, 'tipo_sinistro': _tipo, 'status': 'AVISO',
        'data_ocorrencia': _dataOco, 'data_aviso': _dataAvi,
        'descricao_ocorrencia': _descricao.text.trim(),
      });
      final novo = Sinistro(id: DateTime.now().millisecondsSinceEpoch.toString(), numero: _numero.text.trim(), clienteNome: _cliente.text.trim(), apoliceNumero: _apolice.text.trim(), seguradora: _seguradora.text.trim(), ramo: _ramo, tipoSinistro: _tipo, status: StatusSinistro.aviso, dataOcorrencia: _dataOco, dataAviso: _dataAvi, descricaoOcorrencia: _descricao.text.trim(), timeline: [], documentos: [], diasAberto: 0);
      widget.onSalvar(novo);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e'), backgroundColor: _C.coral, behavior: SnackBarBehavior.floating));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(width: 560, child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(padding: const EdgeInsets.all(20), decoration: const BoxDecoration(color: _C.primario, borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16))),
          child: Row(children: [const Icon(Icons.health_and_safety_outlined, color: Colors.white, size: 20), const SizedBox(width: 10), const Text('Registrar Sinistro', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)), const Spacer(), GestureDetector(onTap: () => Navigator.of(context).pop(), child: const Icon(Icons.close, color: Colors.white54))])),
        Flexible(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Form(key: _formKey, child: Column(children: [
          _field('Número do sinistro', _numero, obrigatorio: true),
          const SizedBox(height: 12),
          _field('Cliente (nome ou ID)', _cliente, obrigatorio: true),
          const SizedBox(height: 12),
          _field('Apólice', _apolice, obrigatorio: true),
          const SizedBox(height: 12),
          _field('Seguradora', _seguradora, obrigatorio: true),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _dropStr('Ramo', ['Auto', 'Vida', 'Saúde', 'Residencial'], _ramo, (v) => setState(() => _ramo = v!))),
            const SizedBox(width: 12),
            Expanded(child: _dropStr('Tipo', ['Colisão', 'Roubo', 'Incêndio', 'Morte', 'Invalidez', 'Dano'], _tipo, (v) => setState(() => _tipo = v!))),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _field('Data ocorrência (AAAA-MM-DD)', TextEditingController(text: _dataOco), onChanged: (v) => _dataOco = v)),
            const SizedBox(width: 12),
            Expanded(child: _field('Data aviso (AAAA-MM-DD)', TextEditingController(text: _dataAvi), onChanged: (v) => _dataAvi = v)),
          ]),
          const SizedBox(height: 12),
          _field('Descrição da ocorrência', _descricao, maxLines: 4, obrigatorio: true),
        ])))),
        Container(padding: const EdgeInsets.all(16), decoration: const BoxDecoration(border: Border(top: BorderSide(color: _C.borda))),
          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar', style: TextStyle(color: _C.textoSec))),
            const SizedBox(width: 10),
            ElevatedButton(onPressed: _loading ? null : _salvar, style: ElevatedButton.styleFrom(backgroundColor: _C.ambar, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: _loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Registrar', style: TextStyle(fontWeight: FontWeight.w700))),
          ])),
      ])),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {bool obrigatorio = false, int maxLines = 1, void Function(String)? onChanged}) {
    return TextFormField(controller: ctrl, maxLines: maxLines, onChanged: onChanged,
      style: const TextStyle(fontSize: 13, color: _C.primario),
      decoration: InputDecoration(labelText: label, labelStyle: const TextStyle(fontSize: 12, color: _C.textoSec), filled: true, fillColor: _C.bg, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _C.borda)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _C.borda)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _C.ambar, width: 1.5))),
      validator: obrigatorio ? (v) => (v == null || v.trim().isEmpty) ? 'Campo obrigatório' : null : null,
    );
  }

  Widget _dropStr(String label, List<String> opcoes, String valor, void Function(String?) onChange) {
    return DropdownButtonFormField<String>(
      initialValue: valor,
      decoration: InputDecoration(labelText: label, labelStyle: const TextStyle(fontSize: 12, color: _C.textoSec), filled: true, fillColor: _C.bg, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _C.borda)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _C.borda))),
      style: const TextStyle(fontSize: 13, color: _C.primario),
      items: opcoes.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
      onChanged: onChange,
    );
  }
}
