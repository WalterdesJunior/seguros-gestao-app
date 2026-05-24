import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ─────────────────────────────────────────────────────────────
// PALETA
// ─────────────────────────────────────────────────────────────
class _C {
  static const fundo         = Color(0xFFF4F3EF);
  static const superficie    = Colors.white;
  static const primario      = Color(0xFF0F1C2E);
  static const verde         = Color(0xFF1D9E75);
  static const verdeClaro    = Color(0xFFE1F5EE);
  static const verdeTexto    = Color(0xFF0F6E56);
  static const amarelo       = Color(0xFFEF9F27);
  static const amareloClaro  = Color(0xFFFAEEDA);
  static const amareloTexto  = Color(0xFF854F0B);
  static const vermelho      = Color(0xFFE24B4A);
  static const vermelhoClaro = Color(0xFFFCEBEB);
  static const vermelhoTexto = Color(0xFFA32D2D);
  static const azul          = Color(0xFF378ADD);
  static const azulClaro     = Color(0xFFE6F1FB);
  static const azulTexto     = Color(0xFF185FA5);
  static const borda         = Color(0xFFE5E7EB);
  static const textoSec      = Color(0xFF6B7280);
}

// ─────────────────────────────────────────────────────────────
// ENUMS
// ─────────────────────────────────────────────────────────────
enum StatusApolice { ativa, cancelada, suspensa, vencida, renovada }

extension StatusApoliceExt on StatusApolice {
  String get label => switch (this) {
        StatusApolice.ativa     => 'Ativa',
        StatusApolice.cancelada => 'Cancelada',
        StatusApolice.suspensa  => 'Suspensa',
        StatusApolice.vencida   => 'Vencida',
        StatusApolice.renovada  => 'Renovada',
      };

  Color get cor => switch (this) {
        StatusApolice.ativa     => _C.verde,
        StatusApolice.cancelada => _C.vermelho,
        StatusApolice.suspensa  => _C.amarelo,
        StatusApolice.vencida   => _C.textoSec,
        StatusApolice.renovada  => _C.azul,
      };

  Color get corClara => switch (this) {
        StatusApolice.ativa     => _C.verdeClaro,
        StatusApolice.cancelada => _C.vermelhoClaro,
        StatusApolice.suspensa  => _C.amareloClaro,
        StatusApolice.vencida   => const Color(0xFFF3F4F6),
        StatusApolice.renovada  => _C.azulClaro,
      };

  Color get corTexto => switch (this) {
        StatusApolice.ativa     => _C.verdeTexto,
        StatusApolice.cancelada => _C.vermelhoTexto,
        StatusApolice.suspensa  => _C.amareloTexto,
        StatusApolice.vencida   => _C.textoSec,
        StatusApolice.renovada  => _C.azulTexto,
      };

  IconData get icone => switch (this) {
        StatusApolice.ativa     => Icons.verified_outlined,
        StatusApolice.cancelada => Icons.cancel_outlined,
        StatusApolice.suspensa  => Icons.pause_circle_outlined,
        StatusApolice.vencida   => Icons.schedule_outlined,
        StatusApolice.renovada  => Icons.autorenew_outlined,
      };
}

// ─────────────────────────────────────────────────────────────
// MODELO
// ─────────────────────────────────────────────────────────────
class Apolice {
  final String id;
  final String numeroApolice;
  final String clienteNome;
  final String seguradora;
  final String ramo;
  final StatusApolice status;
  final double premioLiquido;
  final double premioTotal;
  final double valorComissao;
  final double percentualComissao;
  final String dataInicio;
  final String dataFim;
  final int diasParaVencer;
  final bool renovacaoCardCriado;
  final String? pdfUrl;
  final int totalParcelas;
  final int parcelasAtrasadas;

  const Apolice({
    required this.id,
    required this.numeroApolice,
    required this.clienteNome,
    required this.seguradora,
    required this.ramo,
    required this.status,
    required this.premioLiquido,
    required this.premioTotal,
    required this.valorComissao,
    required this.percentualComissao,
    required this.dataInicio,
    required this.dataFim,
    required this.diasParaVencer,
    required this.renovacaoCardCriado,
    required this.totalParcelas,
    required this.parcelasAtrasadas,
    this.pdfUrl,
  });
}

// ─────────────────────────────────────────────────────────────
// TELA PRINCIPAL
// ─────────────────────────────────────────────────────────────
class ApolicesScreen extends StatefulWidget {
  final bool standalone;
  const ApolicesScreen({super.key, this.standalone = true});

  @override
  State<ApolicesScreen> createState() => _ApolicesScreenState();
}

class _ApolicesScreenState extends State<ApolicesScreen> {
  final _busca = TextEditingController();
  bool _loading = false;
  List<Apolice> _apolices = [];
  List<Apolice> _filtradas = [];
  StatusApolice? _filtroStatus;
  String _filtroRamo = 'Todos';
  String _ordenacao = 'Vencimento';
  int _pagina = 0;
  static const _porPagina = 12;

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
    // Aqui será a query real do Supabase:
    // final data = await Supabase.instance.client
    //     .from('apolices')
    //     .select('*, clientes(nome_razao_social), seguradoras(nome_fantasia), ramos(tipo)')
    //     .order('data_fim_vigencia');
    await Future.delayed(const Duration(milliseconds: 400));
    setState(() {
      _apolices = [];
      _filtradas = [];
      _loading = false;
    });
  }

  void _filtrar() {
    final q = _busca.text.toLowerCase();
    var lista = _apolices.where((a) {
      final buscaOk = q.isEmpty ||
          a.numeroApolice.toLowerCase().contains(q) ||
          a.clienteNome.toLowerCase().contains(q) ||
          a.seguradora.toLowerCase().contains(q);
      final statusOk = _filtroStatus == null || a.status == _filtroStatus;
      final ramoOk   = _filtroRamo == 'Todos' || a.ramo == _filtroRamo;
      return buscaOk && statusOk && ramoOk;
    }).toList();

    // Ordenação
    lista.sort((a, b) => switch (_ordenacao) {
          'Vencimento' => a.diasParaVencer.compareTo(b.diasParaVencer),
          'Prêmio'     => b.premioTotal.compareTo(a.premioTotal),
          'Cliente'    => a.clienteNome.compareTo(b.clienteNome),
          _            => 0,
        });

    setState(() { _filtradas = lista; _pagina = 0; });
  }

  List<Apolice> get _paginadas {
    final ini = _pagina * _porPagina;
    final fim = (ini + _porPagina).clamp(0, _filtradas.length);
    return _filtradas.sublist(ini, fim);
  }

  int get _totalPaginas =>
      (_filtradas.length / _porPagina).ceil().clamp(1, 999);

  // KPIs
  int get _ativas      => _apolices.where((a) => a.status == StatusApolice.ativa).length;
  int get _vencendo60  => _apolices.where((a) => a.diasParaVencer <= 60 && a.status == StatusApolice.ativa).length;
  double get _premioTotal => _apolices.where((a) => a.status == StatusApolice.ativa).fold(0, (s, a) => s + a.premioTotal);
  double get _comissaoTotal => _apolices.where((a) => a.status == StatusApolice.ativa).fold(0, (s, a) => s + a.valorComissao);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.fundo,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildKPIs(),
            const SizedBox(height: 16),
            _buildFiltros(),
            const SizedBox(height: 14),
            _buildStatusBar(),
            const SizedBox(height: 14),
            Expanded(child: _buildConteudo()),
            if (_filtradas.isNotEmpty) ...[
              const SizedBox(height: 10),
              _buildPaginacao(),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(context),
        backgroundColor: _C.primario,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Nova apólice',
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
            const Text('Apólices',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _C.primario)),
            Text(
              _apolices.isEmpty
                  ? 'Nenhuma apólice cadastrada'
                  : '${_filtradas.length} apólice(s) encontrada(s)',
              style: const TextStyle(fontSize: 13, color: _C.textoSec),
            ),
          ],
        ),
        const Spacer(),
        // Ordenação
        Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: _C.superficie,
            border: Border.all(color: _C.borda),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _ordenacao,
              isDense: true,
              style: const TextStyle(fontSize: 12, color: _C.primario),
              items: ['Vencimento', 'Prêmio', 'Cliente']
                  .map((o) => DropdownMenuItem(
                      value: o,
                      child: Row(children: [
                        const Icon(Icons.sort, size: 14, color: _C.textoSec),
                        const SizedBox(width: 6),
                        Text('Ordenar: $o'),
                      ])))
                  .toList(),
              onChanged: (v) {
                setState(() => _ordenacao = v!);
                _filtrar();
              },
            ),
          ),
        ),
        const SizedBox(width: 10),
        IconButton(
          onPressed: _carregar,
          icon: const Icon(Icons.refresh_outlined,
              color: _C.textoSec, size: 20),
          tooltip: 'Atualizar',
        ),
      ],
    );
  }

  // ── KPIs
  Widget _buildKPIs() {
    return Row(
      children: [
        _kpi('Carteira ativa', '$_ativas apólice${_ativas != 1 ? 's' : ''}',
            Icons.verified_outlined, _C.verde, _C.verdeClaro,
            sub: 'em vigor'),
        const SizedBox(width: 10),
        _kpi('Prêmio total', _fReal(_premioTotal),
            Icons.monetization_on_outlined, _C.azul, _C.azulClaro,
            sub: 'carteira ativa'),
        const SizedBox(width: 10),
        _kpi('Comissões', _fReal(_comissaoTotal),
            Icons.account_balance_wallet_outlined, _C.verde, _C.verdeClaro,
            sub: 'a receber'),
        const SizedBox(width: 10),
        _kpi('Vencem em 60d', '$_vencendo60',
            Icons.update_outlined, _C.amarelo, _C.amareloClaro,
            sub: 'renovação urgente'),
      ],
    );
  }

  Widget _kpi(String label, String valor, IconData icon,
      Color cor, Color corClara, {String sub = ''}) {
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
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: corClara, borderRadius: BorderRadius.circular(9)),
              child: Icon(icon, color: cor, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(valor,
                      style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: _C.primario),
                      overflow: TextOverflow.ellipsis),
                  Text(label,
                      style: const TextStyle(
                          fontSize: 11, color: _C.textoSec)),
                  if (sub.isNotEmpty)
                    Text(sub,
                        style: TextStyle(fontSize: 10, color: cor)),
                ],
              ),
            ),
          ],
        ),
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
                  hintText:
                      'Buscar por número, cliente ou seguradora...',
                  hintStyle: const TextStyle(
                      fontSize: 13, color: Color(0xFFD1D5DB)),
                  prefixIcon: const Icon(Icons.search,
                      size: 18, color: _C.textoSec),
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
          if (_filtroStatus != null ||
              _filtroRamo != 'Todos' ||
              _busca.text.isNotEmpty) ...[
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: () {
                _busca.clear();
                setState(() {
                  _filtroStatus = null;
                  _filtroRamo = 'Todos';
                });
                _filtrar();
              },
              icon: const Icon(Icons.clear, size: 14),
              label: const Text('Limpar',
                  style: TextStyle(fontSize: 12)),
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

  // ── BARRA DE STATUS
  Widget _buildStatusBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // Todos
          GestureDetector(
            onTap: () {
              setState(() => _filtroStatus = null);
              _filtrar();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: _filtroStatus == null ? _C.primario : _C.superficie,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: _filtroStatus == null ? _C.primario : _C.borda),
              ),
              child: Text(
                'Todas (${_apolices.length})',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _filtroStatus == null
                        ? Colors.white
                        : _C.textoSec),
              ),
            ),
          ),
          ...StatusApolice.values.map((s) {
            final count = _apolices.where((a) => a.status == s).length;
            final sel   = _filtroStatus == s;
            return GestureDetector(
              onTap: () {
                setState(() => _filtroStatus = sel ? null : s);
                _filtrar();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: sel ? s.cor : s.corClara,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: sel ? s.cor : Colors.transparent,
                      width: 1.5),
                ),
                child: Row(
                  children: [
                    Icon(s.icone,
                        size: 13,
                        color: sel ? Colors.white : s.corTexto),
                    const SizedBox(width: 5),
                    Text(
                      '${s.label} ($count)',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: sel ? Colors.white : s.corTexto),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── CONTEÚDO PRINCIPAL
  Widget _buildConteudo() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: _C.verde));
    }

    if (_apolices.isEmpty) {
      return _buildEmptyState();
    }

    if (_filtradas.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off_outlined,
                size: 48, color: _C.textoSec),
            const SizedBox(height: 12),
            const Text('Nenhuma apólice encontrada',
                style: TextStyle(fontSize: 15, color: _C.textoSec)),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () {
                _busca.clear();
                setState(() {
                  _filtroStatus = null;
                  _filtroRamo = 'Todos';
                });
                _filtrar();
              },
              child: const Text('Limpar filtros'),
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
          _buildCabecalhoTabela(),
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

  // ── EMPTY STATE
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
              color: _C.verdeClaro,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.verified_outlined,
                size: 48, color: _C.verde),
          ),
          const SizedBox(height: 20),
          const Text(
            'Nenhuma apólice ainda',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: _C.primario),
          ),
          const SizedBox(height: 8),
          const Text(
            'Apólices são criadas automaticamente quando uma\n'
            'proposta é aprovada, ou você pode cadastrar manualmente.',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 13, color: _C.textoSec, height: 1.6),
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.description_outlined, size: 16),
                label: const Text('Ver propostas'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _C.primario,
                  side: const BorderSide(color: _C.borda),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => _abrirFormulario(context),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Cadastrar apólice'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _C.primario,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── CABEÇALHO DA TABELA
  Widget _buildCabecalhoTabela() {
    return Container(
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
          SizedBox(width: 40),
          Expanded(flex: 3, child: _ColH('APÓLICE / CLIENTE')),
          Expanded(flex: 2, child: _ColH('SEGURADORA / RAMO')),
          Expanded(flex: 2, child: _ColH('PRÊMIO / COMISSÃO')),
          Expanded(flex: 2, child: _ColH('VIGÊNCIA')),
          SizedBox(width: 80, child: _ColH('PARCELAS')),
          SizedBox(width: 100, child: _ColH('STATUS')),
          SizedBox(width: 44),
        ],
      ),
    );
  }

  // ── LINHA DA TABELA
  Widget _buildLinha(Apolice a) {
    final vencendo = a.diasParaVencer <= 60 && a.status == StatusApolice.ativa;
    final vencido  = a.diasParaVencer < 0;

    return InkWell(
      onTap: () => _abrirDetalhe(context, a),
      hoverColor: _C.fundo,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // Ícone de ramo
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: a.status.corClara,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(a.status.icone, size: 16, color: a.status.cor),
            ),
            const SizedBox(width: 10),

            // Apólice / Cliente
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(a.numeroApolice,
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _C.primario)),
                      if (a.pdfUrl != null) ...[
                        const SizedBox(width: 6),
                        const Tooltip(
                          message: 'PDF disponível',
                          child: Icon(Icons.picture_as_pdf_outlined,
                              size: 13, color: _C.vermelho),
                        ),
                      ],
                      if (vencendo) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: _C.amareloClaro,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            vencido
                                ? 'Vencida'
                                : 'Vence em ${a.diasParaVencer}d',
                            style: const TextStyle(
                                fontSize: 9,
                                color: _C.amareloTexto,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(a.clienteNome,
                      style: const TextStyle(
                          fontSize: 11, color: _C.textoSec)),
                ],
              ),
            ),

            // Seguradora / Ramo
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.seguradora,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _C.primario)),
                  Container(
                    margin: const EdgeInsets.only(top: 3),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: _C.azulClaro,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(a.ramo,
                        style: const TextStyle(
                            fontSize: 10,
                            color: _C.azulTexto,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),

            // Prêmio / Comissão
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_fReal(a.premioTotal),
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _C.primario)),
                  Text('Comissão: ${_fReal(a.valorComissao)}',
                      style: const TextStyle(
                          fontSize: 10, color: _C.verde)),
                ],
              ),
            ),

            // Vigência
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.dataInicio,
                      style: const TextStyle(
                          fontSize: 11, color: _C.primario)),
                  Text('até ${a.dataFim}',
                      style: TextStyle(
                          fontSize: 11,
                          color: vencendo ? _C.amarelo : _C.textoSec,
                          fontWeight: vencendo
                              ? FontWeight.w600
                              : FontWeight.normal)),
                ],
              ),
            ),

            // Parcelas
            SizedBox(
              width: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${a.totalParcelas} parcelas',
                      style: const TextStyle(
                          fontSize: 11, color: _C.primario)),
                  if (a.parcelasAtrasadas > 0)
                    Text('${a.parcelasAtrasadas} atrasada(s)',
                        style: const TextStyle(
                            fontSize: 10,
                            color: _C.vermelho,
                            fontWeight: FontWeight.w600))
                  else
                    const Text('Em dia',
                        style: TextStyle(
                            fontSize: 10, color: _C.verde)),
                ],
              ),
            ),

            // Status
            SizedBox(
              width: 100,
              child: _badge(a.status.label, a.status.cor,
                  a.status.corClara, a.status.corTexto),
            ),

            // Ações
            SizedBox(
              width: 44,
              child: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert,
                    size: 16, color: _C.textoSec),
                onSelected: (v) {
                  if (v == 'ver')    _abrirDetalhe(context, a);
                  if (v == 'pdf')    _verPdf(a);
                  if (v == 'endosso') {}
                  if (v == 'cancelar') _confirmarCancelamento(context, a);
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                      value: 'ver', child: Text('Ver detalhes')),
                  const PopupMenuItem(
                      value: 'pdf',
                      child: Text('Visualizar PDF')),
                  const PopupMenuItem(
                      value: 'endosso',
                      child: Text('Criar endosso')),
                  if (a.status == StatusApolice.ativa)
                    const PopupMenuItem(
                        value: 'cancelar',
                        child: Text('Cancelar apólice',
                            style: TextStyle(color: _C.vermelho))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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

  String _fReal(double v) => v == 0
      ? 'R\$ 0,00'
      : 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',').replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

  void _abrirFormulario(BuildContext ctx, {Apolice? apolice}) {
    showDialog(
      context: ctx,
      barrierDismissible: false,
      builder: (_) => FormularioApoliceDialog(apolice: apolice),
    ).then((_) => _carregar());
  }

  void _abrirDetalhe(BuildContext ctx, Apolice a) {
    showDialog(
      context: ctx,
      builder: (_) => DetalheApoliceDialog(apolice: a),
    );
  }

  void _verPdf(Apolice a) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Abrindo PDF da apólice...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmarCancelamento(BuildContext ctx, Apolice a) async {
    final motivo = TextEditingController();
    await showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_outlined, color: _C.vermelho),
            SizedBox(width: 8),
            Text('Cancelar apólice', style: TextStyle(fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Esta ação não pode ser desfeita. Informe o motivo do cancelamento.',
              style: TextStyle(fontSize: 13, color: _C.textoSec),
            ),
            const SizedBox(height: 14),
            const Text('Motivo*',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _C.primario)),
            const SizedBox(height: 6),
            TextField(
              controller: motivo,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Descreva o motivo...',
                filled: true,
                fillColor: _C.fundo,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _C.borda)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                        color: _C.vermelho, width: 1.5)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Voltar',
                style: TextStyle(color: _C.textoSec)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: _C.vermelho,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Confirmar cancelamento'),
          ),
        ],
      ),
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
// FORMULÁRIO DE NOVA APÓLICE
// ─────────────────────────────────────────────────────────────
class FormularioApoliceDialog extends StatefulWidget {
  final Apolice? apolice;
  const FormularioApoliceDialog({super.key, this.apolice});

  @override
  State<FormularioApoliceDialog> createState() =>
      _FormularioApoliceDialogState();
}

class _FormularioApoliceDialogState extends State<FormularioApoliceDialog> {
  final _formKey    = GlobalKey<FormState>();
  bool _loading     = false;
  bool _pdfAnexado  = false;

  final _numero     = TextEditingController();
  final _cliente    = TextEditingController();
  final _dataInicio = TextEditingController();
  final _dataFim    = TextEditingController();
  final _premioLiq  = TextEditingController();
  final _iof        = TextEditingController();
  final _premioTotal= TextEditingController();
  final _pctComissao= TextEditingController();
  final _valComissao= TextEditingController();
  final _obs        = TextEditingController();

  String _seguradora = 'Porto Seguro';
  String _ramo       = 'Auto';
  int    _parcelas   = 1;
  String _forma      = 'Boleto';

  @override
  void initState() {
    super.initState();
    _premioLiq.addListener(_calcular);
    _iof.addListener(_calcular);
    _pctComissao.addListener(_calcular);
  }

  void _calcular() {
    final liq = double.tryParse(_premioLiq.text.replaceAll(',', '.')) ?? 0;
    final iof = double.tryParse(_iof.text.replaceAll(',', '.')) ?? 0;
    final pct = double.tryParse(_pctComissao.text.replaceAll(',', '.')) ?? 0;
    _premioTotal.text = (liq + iof).toStringAsFixed(2);
    _valComissao.text = (liq * pct / 100).toStringAsFixed(2);
  }

  @override
  void dispose() {
    for (final c in [_numero, _cliente, _dataInicio, _dataFim,
      _premioLiq, _iof, _premioTotal, _pctComissao, _valComissao, _obs]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_pdfAnexado) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anexe o PDF da apólice antes de salvar.'),
          backgroundColor: _C.vermelho,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid == null) throw Exception('Usuário não autenticado');

      await Supabase.instance.client.from('apolices').insert({
        'corretor_id':          uid,
        'numero_apolice':       _numero.text.trim(),
        'cliente_id':           _cliente.text.trim(),
        'seguradora_nome':      _seguradora,
        'ramo_tipo':            _ramo,
        'status':               'ATIVA',
        'data_inicio_vigencia': _dataInicio.text.trim(),
        'data_fim_vigencia':    _dataFim.text.trim(),
        'premio_liquido':       double.tryParse(_premioLiq.text.replaceAll(',', '.')) ?? 0,
        'iof':                  double.tryParse(_iof.text.replaceAll(',', '.')) ?? 0,
        'premio_total':         double.tryParse(_premioTotal.text.replaceAll(',', '.')) ?? 0,
        'percentual_comissao':  double.tryParse(_pctComissao.text.replaceAll(',', '.')) ?? 0,
        'valor_comissao':       double.tryParse(_valComissao.text.replaceAll(',', '.')) ?? 0,
        'forma_pagamento':      _forma,
        'numero_parcelas':      _parcelas,
        'observacoes':          _obs.text.trim().isEmpty ? null : _obs.text.trim(),
      });

      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar apólice: $e'),
            backgroundColor: _C.vermelho,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 700,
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
                  const Icon(Icons.verified_outlined,
                      color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                  const Text('Nova apólice',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _C.verde.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('PDF obrigatório',
                        style: TextStyle(
                            fontSize: 11,
                            color: Colors.white70,
                            fontWeight: FontWeight.w500)),
                  ),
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
                      // Aviso importante
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _C.azulClaro,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: _C.azul.withValues(alpha: 0.3)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.info_outline,
                                color: _C.azul, size: 16),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Apólices são criadas automaticamente ao aprovar propostas. '
                                'Use este formulário para cadastros manuais.',
                                style: TextStyle(
                                    fontSize: 12, color: _C.azulTexto),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      _secao('Identificação'),
                      _linha([
                        _campo('Número da apólice*', _numero, obrig: true,
                            hint: 'Ex: APL-2025-00123'),
                        _campo('Cliente*', _cliente, obrig: true, flex: 2,
                            hint: 'Nome do segurado'),
                      ]),
                      _linha([
                        _drop('Seguradora*',
                            ['Porto Seguro', 'Bradesco Seg.', 'Allianz', 'Tokio Marine', 'HDI'],
                            _seguradora,
                            (v) => setState(() => _seguradora = v!)),
                        _drop('Ramo*',
                            ['Auto', 'Vida', 'Saúde', 'Residencial', 'Empresarial'],
                            _ramo,
                            (v) => setState(() => _ramo = v!)),
                      ]),

                      const SizedBox(height: 16),
                      _secao('Vigência'),
                      _linha([
                        _campo('Data início*', _dataInicio,
                            obrig: true, hint: 'DD/MM/AAAA'),
                        _campo('Data fim*', _dataFim,
                            obrig: true, hint: 'DD/MM/AAAA'),
                      ]),

                      const SizedBox(height: 16),
                      _secao('Composição financeira'),
                      _linha([
                        _campoNum('Prêmio líquido*', _premioLiq, obrig: true),
                        _campoNum('IOF', _iof),
                        _campoNumRO('Prêmio total', _premioTotal, _C.azul),
                      ]),
                      _linha([
                        _campoNum('% Comissão*', _pctComissao, obrig: true),
                        _campoNumRO('Valor comissão', _valComissao, _C.verde),
                        _dropParcelas(),
                      ]),
                      _linha([
                        _drop('Forma pagamento',
                            ['Boleto', 'Cartão', 'Débito', 'PIX'],
                            _forma,
                            (v) => setState(() => _forma = v!)),
                        const Expanded(child: SizedBox()),
                      ]),

                      const SizedBox(height: 16),
                      _secao('PDF da apólice*'),
                      _buildUploadPdf(),

                      const SizedBox(height: 16),
                      _secao('Observações'),
                      TextFormField(
                        controller: _obs,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 13),
                        decoration: _dec('Notas internas...'),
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
                  SizedBox(
                    height: 42,
                    child: ElevatedButton.icon(
                      onPressed: _loading ? null : _salvar,
                      icon: _loading
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.save_outlined, size: 16),
                      label: const Text('Salvar apólice',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _C.verde,
                        foregroundColor: Colors.white,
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

  Widget _buildUploadPdf() {
    return GestureDetector(
      onTap: () => setState(() => _pdfAnexado = !_pdfAnexado),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _pdfAnexado ? _C.verdeClaro : _C.fundo,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _pdfAnexado ? _C.verde : _C.borda,
            width: _pdfAnexado ? 1.5 : 1,
            style: _pdfAnexado ? BorderStyle.solid : BorderStyle.solid,
          ),
        ),
        child: _pdfAnexado
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_outline,
                      color: _C.verde, size: 20),
                  const SizedBox(width: 10),
                  const Text('apolice_documento.pdf',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _C.verdeTexto)),
                  const Spacer(),
                  TextButton(
                    onPressed: () => setState(() => _pdfAnexado = false),
                    child: const Text('Remover',
                        style: TextStyle(
                            fontSize: 12, color: _C.vermelho)),
                  ),
                ],
              )
            : const Column(
                children: [
                  Icon(Icons.cloud_upload_outlined,
                      size: 36, color: _C.textoSec),
                  SizedBox(height: 8),
                  Text('Clique para anexar o PDF da apólice',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _C.primario)),
                  SizedBox(height: 4),
                  Text('Somente arquivos PDF • Máx. 10MB',
                      style: TextStyle(
                          fontSize: 11, color: _C.textoSec)),
                ],
              ),
      ),
    );
  }

  // Helpers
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
      {bool obrig = false}) {
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _lbl(label),
        const SizedBox(height: 4),
        TextFormField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          style: const TextStyle(fontSize: 13),
          decoration: _dec('0,00'),
          validator: obrig
              ? (v) => (v == null || v.isEmpty) ? 'Obrigatório' : null
              : null,
        ),
      ]),
    );
  }

  Widget _campoNumRO(String label, TextEditingController ctrl, Color cor) {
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
        _lbl('Nº parcelas'),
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
// DETALHE DA APÓLICE
// ─────────────────────────────────────────────────────────────
class DetalheApoliceDialog extends StatefulWidget {
  final Apolice apolice;
  const DetalheApoliceDialog({super.key, required this.apolice});

  @override
  State<DetalheApoliceDialog> createState() => _DetalheApoliceDialogState();
}

class _DetalheApoliceDialogState extends State<DetalheApoliceDialog> {
  int _aba = 0;
  final _abas = ['Dados', 'Parcelas', 'Endossos', 'Sinistros', 'Documentos'];

  String _fReal(double v) => v == 0
      ? 'R\$ 0,00'
      : 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',').replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

  @override
  Widget build(BuildContext context) {
    final a = widget.apolice;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: 680,
        height: MediaQuery.of(context).size.height * 0.82,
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
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: a.status.cor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(a.status.icone,
                        color: a.status.cor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.numeroApolice,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700)),
                        Text(a.clienteNome,
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 13)),
                      ],
                    ),
                  ),
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: a.status.cor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: a.status.cor.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        Icon(a.status.icone,
                            size: 12, color: a.status.cor),
                        const SizedBox(width: 5),
                        Text(a.status.label,
                            style: TextStyle(
                                color: a.status.cor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.close, color: Colors.white70),
                  ),
                ],
              ),
            ),

            // Cards financeiros rápidos
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: _C.fundo,
                border: Border(bottom: BorderSide(color: _C.borda)),
              ),
              child: Row(
                children: [
                  _quickStat('Prêmio total', _fReal(a.premioTotal), _C.primario),
                  _divider(),
                  _quickStat('Comissão', _fReal(a.valorComissao), _C.verde),
                  _divider(),
                  _quickStat('Início', a.dataInicio, _C.textoSec),
                  _divider(),
                  _quickStat('Vencimento', a.dataFim,
                      a.diasParaVencer <= 60 ? _C.amarelo : _C.textoSec),
                  _divider(),
                  _quickStat('Parcelas', '${a.totalParcelas}x',
                      _C.primario),
                ],
              ),
            ),

            // Abas
            Container(
              color: _C.superficie,
              child: Row(
                children: _abas.asMap().entries.map((e) {
                  final sel = _aba == e.key;
                  return GestureDetector(
                    onTap: () => setState(() => _aba = e.key),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: sel ? _C.verde : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(e.value,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: sel
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: sel ? _C.verde : _C.textoSec)),
                    ),
                  );
                }).toList(),
              ),
            ),
            const Divider(height: 1, color: _C.borda),

            // Conteúdo
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _buildAbaConteudo(a),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickStat(String label, String valor, Color cor) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(valor,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: cor),
              textAlign: TextAlign.center),
          Text(label,
              style: const TextStyle(fontSize: 10, color: _C.textoSec),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _divider() => Container(
      width: 1, height: 28, color: _C.borda,
      margin: const EdgeInsets.symmetric(horizontal: 8));

  Widget _buildAbaConteudo(Apolice a) {
    return switch (_aba) {
      0 => _buildDados(a),
      1 => _buildParcelas(a),
      _ => _placeholder(_abas[_aba]),
    };
  }

  Widget _buildDados(Apolice a) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _grupo('Identificação', [
          _item('Número', a.numeroApolice),
          _item('Cliente', a.clienteNome),
          _item('Seguradora', a.seguradora),
          _item('Ramo', a.ramo),
        ]),
        _grupo('Financeiro', [
          _item('Prêmio líquido', _fReal(a.premioLiquido)),
          _item('Prêmio total', _fReal(a.premioTotal)),
          _item('% Comissão', '${a.percentualComissao.toStringAsFixed(0)}%'),
          _item('Valor comissão', _fReal(a.valorComissao)),
        ]),
        _grupo('Vigência', [
          _item('Início', a.dataInicio),
          _item('Fim', a.dataFim),
          _item('Dias para vencer', '${a.diasParaVencer} dias'),
        ]),
      ],
    );
  }

  Widget _buildParcelas(Apolice a) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _statParcela('Total', '${a.totalParcelas}', _C.primario, _C.fundo),
            const SizedBox(width: 8),
            _statParcela('Atrasadas', '${a.parcelasAtrasadas}',
                _C.vermelhoTexto, _C.vermelhoClaro),
            const SizedBox(width: 8),
            _statParcela('Em dia',
                '${a.totalParcelas - a.parcelasAtrasadas}',
                _C.verdeTexto, _C.verdeClaro),
          ],
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'Conecte ao Supabase para ver as parcelas em tempo real.',
            style: TextStyle(fontSize: 13, color: _C.textoSec),
          ),
        ),
      ],
    );
  }

  Widget _statParcela(String label, String valor, Color cor, Color corClara) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: corClara,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(valor,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: cor)),
            Text(label,
                style: TextStyle(fontSize: 11, color: cor)),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(String titulo) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Icon(Icons.construction_outlined,
                size: 40, color: _C.textoSec),
            const SizedBox(height: 12),
            Text(titulo,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _C.primario)),
            const SizedBox(height: 6),
            const Text(
              'Esta seção será conectada ao Supabase em breve.',
              style: TextStyle(fontSize: 13, color: _C.textoSec),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _grupo(String titulo, List<Widget> filhos) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo,
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: _C.textoSec,
                letterSpacing: 0.3)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
              border: Border.all(color: _C.borda, width: 0.5),
              borderRadius: BorderRadius.circular(8)),
          child: Column(children: filhos),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _item(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(label,
                style: const TextStyle(fontSize: 12, color: _C.textoSec)),
          ),
          Expanded(
            child: Text(valor,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _C.primario)),
          ),
        ],
      ),
    );
  }
}