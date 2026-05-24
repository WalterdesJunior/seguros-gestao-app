import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/sync/sync_manager.dart';

// ─────────────────────────────────────────────────────────────
// PALETA
// ─────────────────────────────────────────────────────────────
class _C {
  static const fundo        = Color(0xFFF4F3EF);
  static const superficie   = Colors.white;
  static const primario     = Color(0xFF0F1C2E);
  static const verde        = Color(0xFF1D9E75);
  static const verdeClaro   = Color(0xFFE1F5EE);
  static const verdeTexto   = Color(0xFF0F6E56);
  static const amarelo      = Color(0xFFEF9F27);
  static const amareloClaro = Color(0xFFFAEEDA);
  static const amareloTexto = Color(0xFF854F0B);
  static const vermelho     = Color(0xFFE24B4A);
  static const vermelhoClaro= Color(0xFFFCEBEB);
  static const vermelhoTexto= Color(0xFFA32D2D);
  static const azul         = Color(0xFF378ADD);
  static const azulClaro    = Color(0xFFE6F1FB);
  static const azulTexto    = Color(0xFF185FA5);
  static const roxo         = Color(0xFF7C3AED);
  static const roxoClaro    = Color(0xFFEDE9FE);
  static const roxoTexto    = Color(0xFF4C1D95);
  static const borda        = Color(0xFFE5E7EB);
  static const textoSec     = Color(0xFF6B7280);
}

// ─────────────────────────────────────────────────────────────
// ENUMS E MODELOS
// ─────────────────────────────────────────────────────────────
enum StatusProposta { rascunho, enviada, pendente, recusada, aprovada }

extension StatusPropostaExt on StatusProposta {
  String get label => switch (this) {
    StatusProposta.rascunho  => 'Rascunho',
    StatusProposta.enviada   => 'Enviada',
    StatusProposta.pendente  => 'Pendente',
    StatusProposta.recusada  => 'Recusada',
    StatusProposta.aprovada  => 'Aprovada',
  };

  Color get cor => switch (this) {
    StatusProposta.rascunho  => _C.textoSec,
    StatusProposta.enviada   => _C.azul,
    StatusProposta.pendente  => _C.amarelo,
    StatusProposta.recusada  => _C.vermelho,
    StatusProposta.aprovada  => _C.verde,
  };

  Color get corClara => switch (this) {
    StatusProposta.rascunho  => const Color(0xFFF3F4F6),
    StatusProposta.enviada   => _C.azulClaro,
    StatusProposta.pendente  => _C.amareloClaro,
    StatusProposta.recusada  => _C.vermelhoClaro,
    StatusProposta.aprovada  => _C.verdeClaro,
  };

  Color get corTexto => switch (this) {
    StatusProposta.rascunho  => _C.textoSec,
    StatusProposta.enviada   => _C.azulTexto,
    StatusProposta.pendente  => _C.amareloTexto,
    StatusProposta.recusada  => _C.vermelhoTexto,
    StatusProposta.aprovada  => _C.verdeTexto,
  };

  IconData get icone => switch (this) {
    StatusProposta.rascunho  => Icons.edit_note_outlined,
    StatusProposta.enviada   => Icons.send_outlined,
    StatusProposta.pendente  => Icons.hourglass_empty_outlined,
    StatusProposta.recusada  => Icons.cancel_outlined,
    StatusProposta.aprovada  => Icons.check_circle_outlined,
  };

  // Próximos status possíveis
  List<StatusProposta> get proximosStatus => switch (this) {
    StatusProposta.rascunho  => [StatusProposta.enviada],
    StatusProposta.enviada   => [StatusProposta.pendente, StatusProposta.recusada, StatusProposta.aprovada],
    StatusProposta.pendente  => [StatusProposta.enviada, StatusProposta.recusada, StatusProposta.aprovada],
    StatusProposta.recusada  => [],
    StatusProposta.aprovada  => [],
  };

  String get dbValue => name; // ex: 'rascunho', 'enviada', etc.
}

StatusProposta _statusFromDb(String? v) =>
    StatusProposta.values.firstWhere(
      (e) => e.name == (v ?? 'rascunho'),
      orElse: () => StatusProposta.rascunho,
    );

class Proposta {
  final String id;
  final String numeroProposta;
  final String clienteNome;
  final String clienteId;
  final String seguradora;
  final String ramo;
  StatusProposta status;
  final double premioLiquido;
  final double iof;
  final double custoApolice;
  final double premioTotal;
  final double percentualComissao;
  final double valorComissao;
  final int numeroParcelas;
  final String formaPagamento;
  final String dataInicio;
  final String dataFim;
  final String dataTransmissao;
  final String? motivoRecusa;
  final List<String> simulacoesPdf; // até 3 PDFs
  final String criadoEm;

  Proposta({
    required this.id,
    required this.numeroProposta,
    required this.clienteNome,
    required this.clienteId,
    required this.seguradora,
    required this.ramo,
    required this.status,
    required this.premioLiquido,
    required this.iof,
    required this.custoApolice,
    required this.premioTotal,
    required this.percentualComissao,
    required this.valorComissao,
    required this.numeroParcelas,
    required this.formaPagamento,
    required this.dataInicio,
    required this.dataFim,
    required this.dataTransmissao,
    required this.criadoEm,
    this.motivoRecusa,
    this.simulacoesPdf = const [],
  });

  factory Proposta.fromMap(Map<String, dynamic> m, {String clienteNome = '—'}) =>
      Proposta(
        id: m['id'] as String? ?? '',
        numeroProposta: m['numero_proposta'] as String? ?? '',
        clienteNome: m['cliente_nome'] as String? ?? clienteNome,
        clienteId: m['cliente_id'] as String? ?? '',
        seguradora: m['seguradora_nome'] as String? ?? '',
        ramo: m['ramo_tipo'] as String? ?? '',
        status: _statusFromDb(m['status'] as String?),
        premioLiquido: (m['premio_liquido'] as num? ?? 0).toDouble(),
        iof: (m['iof'] as num? ?? 0).toDouble(),
        custoApolice: (m['custo_apolice'] as num? ?? 0).toDouble(),
        premioTotal: (m['premio_total'] as num? ?? 0).toDouble(),
        percentualComissao: (m['percentual_comissao'] as num? ?? 0).toDouble(),
        valorComissao: (m['valor_comissao'] as num? ?? 0).toDouble(),
        numeroParcelas: (m['num_parcelas'] as int? ?? 1),
        formaPagamento: m['forma_pagamento'] as String? ?? 'Boleto',
        dataInicio: m['data_inicio'] as String? ?? '',
        dataFim: m['data_fim'] as String? ?? '',
        dataTransmissao: m['data_transmissao'] as String? ?? '',
        criadoEm: m['criado_em'] as String? ?? '',
        motivoRecusa: m['motivo_recusa'] as String?,
      );
}

// ─────────────────────────────────────────────────────────────
// TELA PRINCIPAL
// ─────────────────────────────────────────────────────────────
class PropostasScreen extends StatefulWidget {
  final bool standalone;
  const PropostasScreen({super.key, this.standalone = true});

  @override
  State<PropostasScreen> createState() => _PropostasScreenState();
}

class _PropostasScreenState extends State<PropostasScreen> {
  final _busca = TextEditingController();
  bool _loading = false;
  List<Proposta> _propostas = [];
  List<Proposta> _filtradas = [];
  StatusProposta? _filtroStatus;
  String _filtroRamo = 'Todos';
  int _pagina = 0;
  static const _porPagina = 10;

  @override
  void initState() {
    super.initState();
    _carregar();
    _busca.addListener(_filtrar);
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    setState(() => _loading = true);
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id ?? '';
      final db = await LocalDatabase.instance;
      final rows = await db.rawQuery('''
        SELECT p.*, COALESCE(c.nome_razao_social, '—') AS cliente_nome
        FROM propostas p
        LEFT JOIN clientes c ON c.id = p.cliente_id
        WHERE p.corretor_id = ?
        ORDER BY p.criado_em DESC
      ''', [uid]);
      final lista = rows.map((r) => Proposta.fromMap(r)).toList();
      setState(() {
        _propostas = lista;
        _loading = false;
      });
      _filtrar();
    } catch (e) {
      debugPrint('[Propostas] Erro ao carregar: $e');
      setState(() => _loading = false);
    }
  }

  void _filtrar() {
    final q = _busca.text.toLowerCase();
    setState(() {
      _filtradas = _propostas.where((p) {
        final buscaOk = q.isEmpty ||
            p.numeroProposta.toLowerCase().contains(q) ||
            p.clienteNome.toLowerCase().contains(q) ||
            p.seguradora.toLowerCase().contains(q);
        final statusOk = _filtroStatus == null || p.status == _filtroStatus;
        final ramoOk   = _filtroRamo == 'Todos' || p.ramo == _filtroRamo;
        return buscaOk && statusOk && ramoOk;
      }).toList();
      _pagina = 0;
    });
  }

  List<Proposta> get _paginadas {
    final ini = _pagina * _porPagina;
    final fim = (ini + _porPagina).clamp(0, _filtradas.length);
    return _filtradas.sublist(ini, fim);
  }

  int get _totalPaginas => (_filtradas.length / _porPagina).ceil().clamp(1, 999);

  // Totais para o resumo
  double get _totalPremio => _filtradas.fold(0, (s, p) => s + p.premioTotal);
  double get _totalComissao => _filtradas.fold(0, (s, p) => s + p.valorComissao);

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          _buildKPIs(),
          const SizedBox(height: 16),
          _buildFluxoStatus(),
          const SizedBox(height: 16),
          _buildFiltros(),
          const SizedBox(height: 14),
          Expanded(child: _buildTabela()),
          const SizedBox(height: 10),
          _buildPaginacao(),
        ],
      ),
    );

    if (!widget.standalone) return body;

    return Scaffold(
      backgroundColor: _C.fundo,
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(context),
        backgroundColor: _C.primario,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Nova proposta',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ),
    );
  }

  // ── HEADER
  Widget _buildHeader() {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Propostas',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _C.primario)),
            Text('${_filtradas.length} proposta(s) encontrada(s)',
                style: const TextStyle(fontSize: 13, color: _C.textoSec)),
          ],
        ),
        const Spacer(),
        IconButton(
          onPressed: _carregar,
          icon: const Icon(Icons.refresh_outlined, color: _C.textoSec, size: 20),
          tooltip: 'Atualizar',
        ),
        if (!widget.standalone) ...[
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () => _abrirFormulario(context),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Nova proposta',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _C.primario,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ],
    );
  }

  // ── KPIs
  Widget _buildKPIs() {
    final contagem = {
      for (var s in StatusProposta.values)
        s: _propostas.where((p) => p.status == s).length
    };
    return Row(
      children: [
        _kpi('Prêmio total', _fReal(_totalPremio),
            Icons.monetization_on_outlined, _C.azul, _C.azulClaro),
        const SizedBox(width: 10),
        _kpi('Comissão', _fReal(_totalComissao),
            Icons.account_balance_wallet_outlined, _C.verde, _C.verdeClaro),
        const SizedBox(width: 10),
        _kpi('Aprovadas', '${contagem[StatusProposta.aprovada]}',
            Icons.check_circle_outlined, _C.verde, _C.verdeClaro),
        const SizedBox(width: 10),
        _kpi('Pendentes', '${contagem[StatusProposta.pendente]}',
            Icons.hourglass_empty_outlined, _C.amarelo, _C.amareloClaro),
        const SizedBox(width: 10),
        _kpi('Recusadas', '${contagem[StatusProposta.recusada]}',
            Icons.cancel_outlined, _C.vermelho, _C.vermelhoClaro),
      ],
    );
  }

  Widget _kpi(String label, String valor, IconData icon, Color cor, Color corClara) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _C.superficie,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _C.borda, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                  color: corClara, borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: cor, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(valor,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: _C.primario)),
                Text(label,
                    style: const TextStyle(fontSize: 11, color: _C.textoSec)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── FLUXO DE STATUS VISUAL
  Widget _buildFluxoStatus() {
    const etapas = StatusProposta.values;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _C.superficie,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _C.borda, width: 0.5),
      ),
      child: Row(
        children: etapas.expand((s) sync* {
          final selecionado = _filtroStatus == s;
          final count = _propostas.where((p) => p.status == s).length;
          yield GestureDetector(
            onTap: () {
              setState(() {
                _filtroStatus = selecionado ? null : s;
              });
              _filtrar();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selecionado ? s.cor : s.corClara,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: selecionado ? s.cor : Colors.transparent,
                    width: 1.5),
              ),
              child: Row(
                children: [
                  Icon(s.icone,
                      size: 14,
                      color: selecionado ? Colors.white : s.corTexto),
                  const SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.label,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: selecionado ? Colors.white : s.corTexto)),
                      Text('$count proposta${count != 1 ? 's' : ''}',
                          style: TextStyle(
                              fontSize: 10,
                              color: selecionado
                                  ? Colors.white70
                                  : s.corTexto.withValues(alpha: 0.7))),
                    ],
                  ),
                ],
              ),
            ),
          );
          if (s != etapas.last) {
            yield const SizedBox(width: 4);
            yield const Icon(Icons.chevron_right, size: 16, color: _C.borda);
            yield const SizedBox(width: 4);
          }
        }).toList(),
      ),
    );
  }

  // ── FILTROS
  Widget _buildFiltros() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _C.superficie,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _C.borda, width: 0.5),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 38,
              child: TextField(
                controller: _busca,
                decoration: InputDecoration(
                  hintText: 'Buscar por número, cliente ou seguradora...',
                  hintStyle:
                      const TextStyle(fontSize: 13, color: Color(0xFFD1D5DB)),
                  prefixIcon:
                      const Icon(Icons.search, size: 18, color: _C.textoSec),
                  filled: true,
                  fillColor: _C.fundo,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: _C.borda)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: _C.borda)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide:
                          const BorderSide(color: _C.verde, width: 1.5)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _dropFiltro(
            'Ramo',
            ['Todos', 'Auto', 'Vida', 'Saúde', 'Residencial', 'Empresarial'],
            _filtroRamo,
            (v) => setState(() { _filtroRamo = v!; _filtrar(); }),
          ),
          if (_filtroStatus != null || _filtroRamo != 'Todos' || _busca.text.isNotEmpty) ...[
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: () {
                _busca.clear();
                setState(() { _filtroStatus = null; _filtroRamo = 'Todos'; });
                _filtrar();
              },
              icon: const Icon(Icons.clear, size: 14),
              label: const Text('Limpar', style: TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(foregroundColor: _C.textoSec),
            ),
          ],
        ],
      ),
    );
  }

  Widget _dropFiltro(String label, List<String> opcoes, String valor,
      void Function(String?) onChange) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: _C.fundo,
        border: Border.all(color: _C.borda),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: valor,
          isDense: true,
          style: const TextStyle(fontSize: 12, color: _C.primario),
          items: opcoes
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: onChange,
        ),
      ),
    );
  }

  // ── TABELA
  Widget _buildTabela() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: _C.verde));
    }
    if (_filtradas.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.description_outlined,
                size: 48, color: _C.textoSec),
            const SizedBox(height: 12),
            const Text('Nenhuma proposta encontrada',
                style: TextStyle(fontSize: 15, color: _C.textoSec)),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => _abrirFormulario(context),
              child: const Text('Criar nova proposta'),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: _C.superficie,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _C.borda, width: 0.5),
      ),
      child: Column(
        children: [
          // Cabeçalho
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: _C.fundo,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: const Row(
              children: [
                Expanded(flex: 2, child: _ColH('PROPOSTA / CLIENTE')),
                Expanded(flex: 1, child: _ColH('SEGURADORA / RAMO')),
                Expanded(flex: 1, child: _ColH('PRÊMIO TOTAL')),
                Expanded(flex: 1, child: _ColH('COMISSÃO')),
                Expanded(flex: 1, child: _ColH('VIGÊNCIA')),
                SizedBox(width: 100, child: _ColH('STATUS')),
                SizedBox(width: 44),
              ],
            ),
          ),
          const Divider(height: 1, color: _C.borda),
          Expanded(
            child: ListView.separated(
              itemCount: _paginadas.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: _C.borda),
              itemBuilder: (_, i) => _buildLinha(_paginadas[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinha(Proposta p) {
    return InkWell(
      onTap: () => _abrirDetalhe(context, p),
      hoverColor: _C.fundo,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // Proposta / Cliente
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(p.numeroProposta,
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _C.primario)),
                      if (p.simulacoesPdf.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Tooltip(
                          message: '${p.simulacoesPdf.length} simulação(ões) anexada(s)',
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: _C.roxoClaro,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.attach_file,
                                    size: 9, color: _C.roxo),
                                Text('${p.simulacoesPdf.length}',
                                    style: const TextStyle(
                                        fontSize: 9,
                                        color: _C.roxoTexto,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(p.clienteNome,
                      style: const TextStyle(
                          fontSize: 11, color: _C.textoSec)),
                  Text('Transmitida em ${p.dataTransmissao}',
                      style: const TextStyle(
                          fontSize: 10, color: _C.textoSec)),
                ],
              ),
            ),

            // Seguradora / Ramo
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.seguradora,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500,
                          color: _C.primario)),
                  Container(
                    margin: const EdgeInsets.only(top: 3),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: _C.azulClaro,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(p.ramo,
                        style: const TextStyle(
                            fontSize: 10,
                            color: _C.azulTexto,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),

            // Prêmio total
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_fReal(p.premioTotal),
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _C.primario)),
                  Text('${p.numeroParcelas}x ${_fReal(p.premioTotal / p.numeroParcelas)}',
                      style: const TextStyle(
                          fontSize: 10, color: _C.textoSec)),
                ],
              ),
            ),

            // Comissão
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_fReal(p.valorComissao),
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _C.verde)),
                  Text('${p.percentualComissao.toStringAsFixed(0)}% do líquido',
                      style: const TextStyle(
                          fontSize: 10, color: _C.textoSec)),
                ],
              ),
            ),

            // Vigência
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.dataInicio,
                      style: const TextStyle(
                          fontSize: 11, color: _C.primario)),
                  Text('até ${p.dataFim}',
                      style: const TextStyle(
                          fontSize: 11, color: _C.textoSec)),
                ],
              ),
            ),

            // Status badge
            SizedBox(
              width: 100,
              child: _badge(p.status.label, p.status.cor,
                  p.status.corClara, p.status.corTexto),
            ),

            // Ações
            SizedBox(
              width: 44,
              child: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert,
                    size: 16, color: _C.textoSec),
                onSelected: (v) {
                  if (v == 'ver')    _abrirDetalhe(context, p);
                  if (v == 'editar') _abrirFormulario(context, proposta: p);
                  if (v == 'aprovar' && p.status != StatusProposta.aprovada) {
                    _aprovar(context, p);
                  }
                  if (v == 'recusar') _recusar(context, p);
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'ver',
                      child: Text('Ver detalhes')),
                  if (p.status == StatusProposta.rascunho ||
                      p.status == StatusProposta.enviada ||
                      p.status == StatusProposta.pendente)
                    const PopupMenuItem(value: 'editar',
                        child: Text('Editar')),
                  if (p.status != StatusProposta.aprovada &&
                      p.status != StatusProposta.recusada) ...[
                    const PopupMenuItem(
                        value: 'aprovar',
                        child: Text('Marcar como Aprovada',
                            style: TextStyle(color: _C.verde))),
                    const PopupMenuItem(
                        value: 'recusar',
                        child: Text('Recusar proposta',
                            style: TextStyle(color: _C.vermelho))),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── AÇÕES
  Future<void> _aprovar(BuildContext ctx, Proposta p) async {
    final numCtrl = TextEditingController();
    final resultado = await showDialog<bool>(
      context: ctx,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_outline, color: _C.verde),
            SizedBox(width: 8),
            Text('Aprovar proposta', style: TextStyle(fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ao aprovar, o sistema criará automaticamente a Apólice, '
              'gerará as parcelas e moverá o card CRM para "Ganho".',
              style: TextStyle(fontSize: 13, color: _C.textoSec),
            ),
            const SizedBox(height: 16),
            const Text('Número definitivo da apólice*',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _C.primario)),
            const SizedBox(height: 6),
            TextField(
              controller: numCtrl,
              decoration: InputDecoration(
                hintText: 'Ex: APL-2025-00123',
                hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFD1D5DB)),
                filled: true,
                fillColor: _C.fundo,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _C.borda)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _C.verde, width: 1.5)),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _C.amareloClaro,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, size: 14, color: _C.amarelo),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'O PDF da apólice deverá ser enviado na tela de Apólices.',
                      style: TextStyle(fontSize: 11, color: _C.amareloTexto),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar',
                style: TextStyle(color: _C.textoSec)),
          ),
          ElevatedButton(
            onPressed: () {
              if (numCtrl.text.trim().isEmpty) return;
              Navigator.of(context).pop(true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _C.verde,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Confirmar aprovação'),
          ),
        ],
      ),
    );

    if (resultado == true) {
      setState(() => p.status = StatusProposta.aprovada);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 16),
                SizedBox(width: 8),
                Text('Proposta aprovada! Apólice criada automaticamente.'),
              ],
            ),
            backgroundColor: _C.verde,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
          ),
        );
      }
    }
  }

  Future<void> _recusar(BuildContext ctx, Proposta p) async {
    final motivoCtrl = TextEditingController();
    final resultado = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.cancel_outlined, color: _C.vermelho),
            SizedBox(width: 8),
            Text('Recusar proposta', style: TextStyle(fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Motivo da recusa*',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _C.primario)),
            const SizedBox(height: 6),
            TextField(
              controller: motivoCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Descreva o motivo da recusa...',
                hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFD1D5DB)),
                filled: true,
                fillColor: _C.fundo,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _C.borda)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        const BorderSide(color: _C.vermelho, width: 1.5)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar',
                style: TextStyle(color: _C.textoSec)),
          ),
          ElevatedButton(
            onPressed: () {
              if (motivoCtrl.text.trim().isEmpty) return;
              Navigator.of(context).pop(true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _C.vermelho,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Confirmar recusa'),
          ),
        ],
      ),
    );

    if (resultado == true) {
      setState(() => p.status = StatusProposta.recusada);
    }
  }

  // ── PAGINAÇÃO
  Widget _buildPaginacao() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Mostrando ${_pagina * _porPagina + 1}–'
          '${((_pagina + 1) * _porPagina).clamp(0, _filtradas.length)} '
          'de ${_filtradas.length}',
          style: const TextStyle(fontSize: 12, color: _C.textoSec),
        ),
        Row(
          children: [
            _btnPag(Icons.chevron_left, _pagina > 0,
                () => setState(() => _pagina--)),
            const SizedBox(width: 4),
            ...List.generate(_totalPaginas, (i) {
              final ativo = i == _pagina;
              return GestureDetector(
                onTap: () => setState(() => _pagina = i),
                child: Container(
                  width: 30,
                  height: 30,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: ativo ? _C.primario : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: ativo ? _C.primario : _C.borda),
                  ),
                  child: Center(
                    child: Text('${i + 1}',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: ativo ? Colors.white : _C.textoSec)),
                  ),
                ),
              );
            }),
            const SizedBox(width: 4),
            _btnPag(Icons.chevron_right, _pagina < _totalPaginas - 1,
                () => setState(() => _pagina++)),
          ],
        ),
      ],
    );
  }

  Widget _btnPag(IconData icon, bool ativo, VoidCallback onTap) {
    return GestureDetector(
      onTap: ativo ? onTap : null,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          border: Border.all(color: _C.borda),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon,
            size: 16, color: ativo ? _C.primario : _C.textoSec),
      ),
    );
  }

  // ── HELPERS
  Widget _badge(String t, Color cor, Color corClara, Color corTexto) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: corClara, borderRadius: BorderRadius.circular(20)),
      child: Text(t,
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: corTexto)),
    );
  }

  String _fReal(double v) =>
      'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',').replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

  void _abrirFormulario(BuildContext ctx, {Proposta? proposta}) {
    showDialog(
      context: ctx,
      barrierDismissible: false,
      builder: (_) => FormularioPropostaDialog(proposta: proposta),
    ).then((_) => _carregar());
  }

  void _abrirDetalhe(BuildContext ctx, Proposta p) {
    showDialog(
      context: ctx,
      builder: (_) => DetalhePropostaDialog(proposta: p),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// CABEÇALHO DE COLUNA
// ─────────────────────────────────────────────────────────────
class _ColH extends StatelessWidget {
  final String texto;
  const _ColH(this.texto);

  @override
  Widget build(BuildContext context) => Text(texto,
      style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: _C.textoSec,
          letterSpacing: 0.5));
}

// ─────────────────────────────────────────────────────────────
// FORMULÁRIO DE NOVA PROPOSTA
// ─────────────────────────────────────────────────────────────
class FormularioPropostaDialog extends StatefulWidget {
  final Proposta? proposta;
  const FormularioPropostaDialog({super.key, this.proposta});

  @override
  State<FormularioPropostaDialog> createState() =>
      _FormularioPropostaDialogState();
}

class _FormularioPropostaDialogState extends State<FormularioPropostaDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  final _cliente      = TextEditingController();
  final _numProposta  = TextEditingController();
  final _dataTransmit = TextEditingController();
  final _dataInicio   = TextEditingController();
  final _dataFim      = TextEditingController();
  final _premioLiq    = TextEditingController();
  final _iof          = TextEditingController();
  final _custo        = TextEditingController();
  final _premioTotal  = TextEditingController();
  final _pctComissao  = TextEditingController();
  final _valComissao  = TextEditingController();
  final _obs          = TextEditingController();

  String _seguradora = 'Porto Seguro';
  String _ramo = 'Auto';
  int _parcelas = 1;
  String _forma = 'Boleto';
  List<String> _simulacoes = [];

  @override
  void initState() {
    super.initState();
    _premioLiq.addListener(_calcular);
    _iof.addListener(_calcular);
    _custo.addListener(_calcular);
    _pctComissao.addListener(_calcular);

    if (widget.proposta != null) {
      final p = widget.proposta!;
      _cliente.text     = p.clienteNome;
      _numProposta.text = p.numeroProposta;
      _dataInicio.text  = p.dataInicio;
      _dataFim.text     = p.dataFim;
      _seguradora       = p.seguradora;
      _ramo             = p.ramo;
      _premioLiq.text   = p.premioLiquido.toStringAsFixed(2);
      _iof.text         = p.iof.toStringAsFixed(2);
      _custo.text       = p.custoApolice.toStringAsFixed(2);
      _pctComissao.text = p.percentualComissao.toStringAsFixed(0);
      _parcelas         = p.numeroParcelas;
      _forma            = p.formaPagamento;
      _simulacoes       = List.from(p.simulacoesPdf);
    }
  }

  void _calcular() {
    final liq  = double.tryParse(_premioLiq.text.replaceAll(',', '.')) ?? 0;
    final iof  = double.tryParse(_iof.text.replaceAll(',', '.')) ?? 0;
    final cst  = double.tryParse(_custo.text.replaceAll(',', '.')) ?? 0;
    final pct  = double.tryParse(_pctComissao.text.replaceAll(',', '.')) ?? 0;
    final total = liq + iof + cst;
    final com  = liq * pct / 100;
    _premioTotal.text = total.toStringAsFixed(2);
    _valComissao.text = com.toStringAsFixed(2);
  }

  @override
  void dispose() {
    for (final c in [_cliente, _numProposta, _dataTransmit, _dataInicio,
      _dataFim, _premioLiq, _iof, _custo, _premioTotal, _pctComissao,
      _valComissao, _obs]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id ?? '';
      final p = widget.proposta;
      await SyncManager().salvarLocal(
        tabela: 'propostas',
        dados: {
          'corretor_id': uid,
          'cliente_id': p?.clienteId ?? '',
          'numero_proposta': _numProposta.text.trim(),
          'seguradora_nome': _seguradora,
          'ramo_tipo': _ramo,
          'status': (p?.status ?? StatusProposta.rascunho).dbValue,
          'premio_liquido': double.tryParse(_premioLiq.text.replaceAll(',', '.')) ?? 0,
          'iof': double.tryParse(_iof.text.replaceAll(',', '.')) ?? 0,
          'custo_apolice': double.tryParse(_custo.text.replaceAll(',', '.')) ?? 0,
          'premio_total': double.tryParse(_premioTotal.text.replaceAll(',', '.')) ?? 0,
          'percentual_comissao': double.tryParse(_pctComissao.text.replaceAll(',', '.')) ?? 0,
          'valor_comissao': double.tryParse(_valComissao.text.replaceAll(',', '.')) ?? 0,
          'num_parcelas': _parcelas,
          'forma_pagamento': _forma,
          'data_inicio': _dataInicio.text.trim(),
          'data_fim': _dataFim.text.trim(),
          'data_transmissao': _dataTransmit.text.trim(),
          'criado_em': p?.criadoEm ?? DateTime.now().toIso8601String(),
        },
        idExistente: p?.id,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Erro ao salvar: $e'),
          backgroundColor: _C.vermelho,
        ));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdicao = widget.proposta != null;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 720,
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.88),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: const BoxDecoration(
                color: _C.primario,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.description_outlined,
                      color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                  Text(isEdicao ? 'Editar proposta' : 'Nova proposta',
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.close,
                        color: Colors.white70, size: 20),
                  ),
                ],
              ),
            ),

            // Corpo
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Identificação
                      _secao('Identificação'),
                      _linha([
                        _campo('Cliente*', _cliente, obrig: true, flex: 2,
                            hint: 'Buscar cliente...'),
                        _campo('Nº proposta seguradora', _numProposta,
                            hint: 'Ex: 123456789'),
                        _campo('Data transmissão', _dataTransmit,
                            hint: 'DD/MM/AAAA'),
                      ]),
                      _linha([
                        _drop('Seguradora*',
                            ['Porto Seguro', 'Bradesco Seg.', 'Allianz', 'Tokio Marine', 'HDI'],
                            _seguradora,
                            (v) => setState(() => _seguradora = v!)),
                        _drop('Ramo*',
                            ['Auto', 'Vida', 'Saúde', 'Residencial', 'Empresarial', 'Rural', 'Transportes'],
                            _ramo,
                            (v) => setState(() => _ramo = v!)),
                      ]),

                      const SizedBox(height: 16),
                      _secao('Vigência'),
                      _linha([
                        _campo('Início*', _dataInicio,
                            obrig: true, hint: 'DD/MM/AAAA'),
                        _campo('Fim*', _dataFim,
                            obrig: true, hint: 'DD/MM/AAAA'),
                      ]),

                      const SizedBox(height: 16),
                      _secao('Composição financeira'),
                      _linha([
                        _campoNum('Prêmio líquido*', _premioLiq, obrig: true),
                        _campoNum('IOF', _iof),
                        _campoNum('Custo de apólice', _custo),
                      ]),
                      _linha([
                        _campoNumReadOnly('Prêmio total (calculado)',
                            _premioTotal, _C.azul),
                        _campoNum('% Comissão*', _pctComissao, obrig: true,
                            hint: 'Ex: 15'),
                        _campoNumReadOnly('Valor comissão (calculado)',
                            _valComissao, _C.verde),
                      ]),

                      const SizedBox(height: 16),
                      _secao('Pagamento'),
                      _linha([
                        _dropParcelas(),
                        _drop('Forma de pagamento',
                            ['Boleto', 'Cartão de crédito', 'Débito em conta', 'PIX'],
                            _forma,
                            (v) => setState(() => _forma = v!)),
                      ]),

                      const SizedBox(height: 16),
                      _secao('Simulações (máx. 3 PDFs)'),
                      _buildSimulacoes(),

                      const SizedBox(height: 16),
                      _secao('Observações'),
                      TextFormField(
                        controller: _obs,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 13),
                        decoration: _dec('Notas internas sobre esta proposta...'),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: _C.borda))),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar',
                        style: TextStyle(color: _C.textoSec)),
                  ),
                  const Spacer(),
                  // Salvar como rascunho
                  OutlinedButton(
                    onPressed: _loading ? null : _salvar,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _C.primario,
                      side: const BorderSide(color: _C.borda),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Salvar rascunho',
                        style: TextStyle(fontSize: 13)),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _salvar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _C.primario,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : Text(
                              isEdicao ? 'Salvar alterações' : 'Enviar proposta',
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600)),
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

  Widget _buildSimulacoes() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _C.fundo,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _C.borda),
      ),
      child: Column(
        children: [
          ..._simulacoes.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    const Icon(Icons.picture_as_pdf_outlined,
                        color: _C.vermelho, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(e.value,
                          style: const TextStyle(
                              fontSize: 12, color: _C.primario)),
                    ),
                    GestureDetector(
                      onTap: () =>
                          setState(() => _simulacoes.removeAt(e.key)),
                      child: const Icon(Icons.close,
                          size: 14, color: _C.textoSec),
                    ),
                  ],
                ),
              )),
          if (_simulacoes.length < 3)
            GestureDetector(
              onTap: () {
                if (_simulacoes.length < 3) {
                  setState(() => _simulacoes.add(
                      'simulacao_${_simulacoes.length + 1}.pdf'));
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: _C.borda, style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add, size: 14, color: _C.textoSec),
                    SizedBox(width: 6),
                    Text('Anexar simulação PDF',
                        style:
                            TextStyle(fontSize: 12, color: _C.textoSec)),
                  ],
                ),
              ),
            ),
          if (_simulacoes.length >= 3)
            const Text('Máximo de 3 simulações atingido.',
                style: TextStyle(fontSize: 11, color: _C.textoSec)),
        ],
      ),
    );
  }

  // Helpers do formulário
  Widget _secao(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(t,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _C.textoSec,
                letterSpacing: 0.3)),
      );

  Widget _linha(List<Widget> w) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: w.expand((e) sync* {
            yield e;
            if (e != w.last) yield const SizedBox(width: 10);
          }).toList(),
        ),
      );

  Widget _campo(String label, TextEditingController ctrl,
      {bool obrig = false, int flex = 1, String? hint}) {
    return Expanded(
      flex: flex,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _lbl(label),
        const SizedBox(height: 4),
        TextFormField(
          controller: ctrl,
          style: const TextStyle(fontSize: 13),
          decoration: _dec(hint ?? ''),
          validator: obrig
              ? (v) => (v == null || v.isEmpty) ? 'Obrigatório' : null
              : null,
        ),
      ]),
    );
  }

  Widget _campoNum(String label, TextEditingController ctrl,
      {bool obrig = false, String? hint}) {
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _lbl(label),
        const SizedBox(height: 4),
        TextFormField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          style: const TextStyle(fontSize: 13),
          decoration: _dec(hint ?? '0,00'),
          validator: obrig
              ? (v) => (v == null || v.isEmpty) ? 'Obrigatório' : null
              : null,
        ),
      ]),
    );
  }

  Widget _campoNumReadOnly(String label, TextEditingController ctrl, Color cor) {
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _lbl(label),
        const SizedBox(height: 4),
        TextFormField(
          controller: ctrl,
          readOnly: true,
          style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w700, color: cor),
          decoration: _dec('0,00').copyWith(fillColor: cor.withValues(alpha: 0.06)),
        ),
      ]),
    );
  }

  Widget _drop(String label, List<String> opcoes, String valor,
      void Function(String?) onChange) {
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _lbl(label),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          initialValue: valor,
          decoration: _dec(''),
          style: const TextStyle(fontSize: 13, color: _C.primario),
          items: opcoes
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: onChange,
        ),
      ]),
    );
  }

  Widget _dropParcelas() {
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _lbl('Nº de parcelas'),
        const SizedBox(height: 4),
        DropdownButtonFormField<int>(
          initialValue: _parcelas,
          decoration: _dec(''),
          style: const TextStyle(fontSize: 13, color: _C.primario),
          items: [1, 2, 3, 4, 6, 8, 10, 12]
              .map((n) =>
                  DropdownMenuItem(value: n, child: Text('${n}x')))
              .toList(),
          onChanged: (v) => setState(() => _parcelas = v!),
        ),
      ]),
    );
  }

  Widget _lbl(String t) => Text(t,
      style: const TextStyle(
          fontSize: 11, fontWeight: FontWeight.w600, color: _C.primario));

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(fontSize: 12, color: Color(0xFFD1D5DB)),
        filled: true,
        fillColor: _C.fundo,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: _C.borda)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: _C.borda)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: _C.verde, width: 1.5)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: _C.vermelho)),
      );
}

// ─────────────────────────────────────────────────────────────
// DETALHE DA PROPOSTA
// ─────────────────────────────────────────────────────────────
class DetalhePropostaDialog extends StatelessWidget {
  final Proposta proposta;
  const DetalhePropostaDialog({super.key, required this.proposta});

  @override
  Widget build(BuildContext context) {
    final p = proposta;
    // ignore: no_leading_underscores_for_local_identifiers
    String _fReal(double v) =>
        'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',').replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 580,
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: _C.primario,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.numeroProposta,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700)),
                        Text(p.clienteNome,
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 13)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.status.cor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(p.status.label,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.close, color: Colors.white70),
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
                    // Fluxo visual
                    _buildFluxoVisual(p),
                    const SizedBox(height: 20),

                    // Grid financeiro
                    _titulo('Composição financeira'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _financeiro('Prêmio líquido', _fReal(p.premioLiquido), _C.primario),
                        const SizedBox(width: 8),
                        _financeiro('IOF', _fReal(p.iof), _C.textoSec),
                        const SizedBox(width: 8),
                        _financeiro('Custo apólice', _fReal(p.custoApolice), _C.textoSec),
                        const SizedBox(width: 8),
                        _financeiro('Prêmio total', _fReal(p.premioTotal), _C.azul),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _financeiro('% Comissão', '${p.percentualComissao.toStringAsFixed(0)}%', _C.verde),
                        const SizedBox(width: 8),
                        _financeiro('Valor comissão', _fReal(p.valorComissao), _C.verde),
                        const SizedBox(width: 8),
                        _financeiro('Parcelas', '${p.numeroParcelas}x ${_fReal(p.premioTotal / p.numeroParcelas)}', _C.primario),
                        const SizedBox(width: 8),
                        _financeiro('Pagamento', p.formaPagamento, _C.textoSec),
                      ],
                    ),

                    const SizedBox(height: 20),
                    _titulo('Informações gerais'),
                    const SizedBox(height: 10),
                    _info('Seguradora', p.seguradora),
                    _info('Ramo', p.ramo),
                    _info('Vigência', '${p.dataInicio} até ${p.dataFim}'),
                    _info('Transmissão', p.dataTransmissao),
                    if (p.motivoRecusa != null)
                      _info('Motivo recusa', p.motivoRecusa!,
                          cor: _C.vermelho),

                    if (p.simulacoesPdf.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _titulo('Simulações anexadas'),
                      const SizedBox(height: 8),
                      ...p.simulacoesPdf.map((s) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                const Icon(Icons.picture_as_pdf_outlined,
                                    color: _C.vermelho, size: 16),
                                const SizedBox(width: 8),
                                Text(s,
                                    style: const TextStyle(
                                        fontSize: 12, color: _C.primario)),
                                const Spacer(),
                                const Icon(Icons.download_outlined,
                                    size: 14, color: _C.textoSec),
                              ],
                            ),
                          )),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFluxoVisual(Proposta p) {
    const etapas = StatusProposta.values;
    final atualIdx = etapas.indexOf(p.status);
    return Row(
      children: etapas.asMap().entries.expand((e) sync* {
        final idx = e.key;
        final s   = e.value;
        final ativo    = idx == atualIdx;
        final completo = idx < atualIdx && p.status != StatusProposta.recusada;
        yield Expanded(
          child: Column(
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color: completo || ativo ? s.cor : _C.borda,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 4),
              Text(s.label,
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight:
                          ativo ? FontWeight.w700 : FontWeight.normal,
                      color: ativo ? s.cor : _C.textoSec)),
            ],
          ),
        );
        if (s != etapas.last) {
          yield const SizedBox(width: 4);
        }
      }).toList(),
    );
  }

  Widget _titulo(String t) => Text(t,
      style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _C.textoSec,
          letterSpacing: 0.3));

  Widget _financeiro(String label, String valor, Color cor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _C.fundo,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _C.borda, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 10, color: _C.textoSec)),
            const SizedBox(height: 3),
            Text(valor,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: cor)),
          ],
        ),
      ),
    );
  }

  Widget _info(String label, String valor, {Color? cor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(fontSize: 12, color: _C.textoSec)),
          ),
          Expanded(
            child: Text(valor,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: cor ?? _C.primario)),
          ),
        ],
      ),
    );
  }
}