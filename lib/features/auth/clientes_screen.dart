import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/sync/sync_manager.dart';

// ─────────────────────────────────────────────────────────────
// PALETA
// ─────────────────────────────────────────────────────────────
class _C {
  static const fundo = Color(0xFFF4F3EF);
  static const superficie = Colors.white;
  static const primario = Color(0xFF0F1C2E);
  static const verde = Color(0xFF1D9E75);
  static const verdeClaro = Color(0xFFE1F5EE);
  static const verdeTexto = Color(0xFF0F6E56);
  static const amarelo = Color(0xFFEF9F27);
  static const amareloClaro = Color(0xFFFAEEDA);
  static const amareloTexto = Color(0xFF854F0B);
  static const vermelho = Color(0xFFE24B4A);
  static const vermelhoClaro = Color(0xFFFCEBEB);
  static const vermelhoTexto = Color(0xFFA32D2D);
  static const azul = Color(0xFF378ADD);
  static const azulClaro = Color(0xFFE6F1FB);
  static const azulTexto = Color(0xFF185FA5);
  static const borda = Color(0xFFE5E7EB);
  static const textoSec = Color(0xFF6B7280);
}

// ─────────────────────────────────────────────────────────────
// MODELO
// ─────────────────────────────────────────────────────────────
class Cliente {
  final String id;
  final String tipoPessoa;
  final String nomeRazaoSocial;
  final String apelidoFantasia;
  final String cpfCnpj;
  final String email;
  final String telefonePrincipal;
  final String scoreAbc;
  final String cidade;
  final String estado;
  final String? rg;
  final String? orgaoEmissor;
  final String? dataNascimento;
  final String? sexo;
  final String? estadoCivil;
  final String? profissao;
  final String? cnhNumero;
  final String? cnhCategoria;
  final String? cnhValidade;
  final String? inscricaoEstadual;
  final String? inscricaoMunicipal;
  final String? cnae;
  final String? dataFundacao;
  final String? cep;
  final String? logradouro;
  final String? numero;
  final String? bairro;
  final String? observacoes;
  final String criadoEm;
  // Status derivados (simulados)
  final String statusApolice; // 'ATIVA', 'RENOVACAO', 'ATRASADA', 'SEM'

  Cliente({
    required this.id,
    required this.tipoPessoa,
    required this.nomeRazaoSocial,
    required this.apelidoFantasia,
    required this.cpfCnpj,
    required this.email,
    required this.telefonePrincipal,
    required this.scoreAbc,
    required this.cidade,
    required this.estado,
    required this.criadoEm,
    required this.statusApolice,
    this.rg,
    this.orgaoEmissor,
    this.dataNascimento,
    this.sexo,
    this.estadoCivil,
    this.profissao,
    this.cnhNumero,
    this.cnhCategoria,
    this.cnhValidade,
    this.inscricaoEstadual,
    this.inscricaoMunicipal,
    this.cnae,
    this.dataFundacao,
    this.cep,
    this.logradouro,
    this.numero,
    this.bairro,
    this.observacoes,
  });

  factory Cliente.fromMap(Map<String, dynamic> m) => Cliente(
        id: m['id'] as String? ?? '',
        tipoPessoa: m['tipo_pessoa'] as String? ?? 'PF',
        nomeRazaoSocial: m['nome_razao_social'] as String? ?? '',
        apelidoFantasia: m['apelido_fantasia'] as String? ?? '',
        cpfCnpj: m['cpf_cnpj'] as String? ?? '',
        email: m['email'] as String? ?? '',
        telefonePrincipal: m['telefone_principal'] as String? ?? '',
        scoreAbc: m['score_abc'] as String? ?? 'C',
        cidade: m['cidade'] as String? ?? '',
        estado: m['estado'] as String? ?? '',
        criadoEm: m['criado_em'] as String? ?? '',
        statusApolice: m['status_apolice'] as String? ?? 'SEM',
        rg: m['rg'] as String?,
        orgaoEmissor: m['orgao_emissor'] as String?,
        dataNascimento: m['data_nascimento'] as String?,
        sexo: m['sexo'] as String?,
        estadoCivil: m['estado_civil'] as String?,
        profissao: m['profissao'] as String?,
        cnhNumero: m['cnh_numero'] as String?,
        cnhCategoria: m['cnh_categoria'] as String?,
        cnhValidade: m['cnh_validade'] as String?,
        inscricaoEstadual: m['inscricao_estadual'] as String?,
        inscricaoMunicipal: m['inscricao_municipal'] as String?,
        cnae: m['cnae'] as String?,
        dataFundacao: m['data_fundacao'] as String?,
        cep: m['cep'] as String?,
        logradouro: m['logradouro'] as String?,
        numero: m['numero'] as String?,
        bairro: m['bairro'] as String?,
        observacoes: m['observacoes'] as String?,
      );
}

// ─────────────────────────────────────────────────────────────
// TELA PRINCIPAL
// ─────────────────────────────────────────────────────────────
class ClientesScreen extends StatefulWidget {
  final bool standalone;
  const ClientesScreen({super.key, this.standalone = true});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  final _busca = TextEditingController();
  bool _loading = false;
  List<Cliente> _clientes = [];
  List<Cliente> _filtrados = [];
  String _filtroTipo = 'Todos';
  String _filtroAbc = 'Todos';
  String _filtroStatus = 'Todos';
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
        SELECT c.*,
          COALESCE(MAX(CASE
            WHEN a.status = 'ATIVA'     THEN 'ATIVA'
            WHEN a.status = 'RENOVACAO' THEN 'RENOVACAO'
            WHEN a.status = 'ATRASADA'  THEN 'ATRASADA'
            ELSE NULL END), 'SEM') AS status_apolice,
          COALESCE(SUM(CASE WHEN a.status = 'ATIVA' THEN a.premio_total ELSE 0 END), 0) AS premio_total
        FROM clientes c
        LEFT JOIN apolices a ON a.cliente_id = c.id
        WHERE c.corretor_id = ?
        GROUP BY c.id
        ORDER BY c.nome_razao_social ASC
      ''', [uid]);

      // Curva ABC por prêmio acumulado
      final totalPremio = rows.fold<double>(
          0, (s, r) => s + (r['premio_total'] as num? ?? 0).toDouble());
      final sorted = [...rows]
        ..sort((a, b) => (b['premio_total'] as num? ?? 0)
            .compareTo(a['premio_total'] as num? ?? 0));
      double acum = 0;
      final abcMap = <String, String>{};
      for (final r in sorted) {
        final pct = totalPremio > 0
            ? (r['premio_total'] as num? ?? 0).toDouble() / totalPremio * 100
            : 0.0;
        acum += pct;
        abcMap[r['id'] as String] = acum <= 50 ? 'A' : acum <= 80 ? 'B' : 'C';
      }

      final lista = rows.map((r) => Cliente.fromMap({
            ...r,
            'score_abc': abcMap[r['id'] as String] ?? 'C',
          })).toList();

      setState(() {
        _clientes = lista;
        _loading = false;
      });
      _filtrar();
    } catch (e) {
      debugPrint('[Clientes] Erro ao carregar: $e');
      setState(() => _loading = false);
    }
  }

  void _filtrar() {
    var lista = _clientes.where((c) {
      final q = _busca.text.toLowerCase();
      final buscaOk = q.isEmpty ||
          c.nomeRazaoSocial.toLowerCase().contains(q) ||
          c.cpfCnpj.contains(q) ||
          c.email.toLowerCase().contains(q) ||
          c.cidade.toLowerCase().contains(q);
      final tipoOk = _filtroTipo == 'Todos' || c.tipoPessoa == _filtroTipo;
      final abcOk = _filtroAbc == 'Todos' || c.scoreAbc == _filtroAbc;
      final statusOk = _filtroStatus == 'Todos' || c.statusApolice == _filtroStatus;
      return buscaOk && tipoOk && abcOk && statusOk;
    }).toList();
    setState(() {
      _filtrados = lista;
      _pagina = 0;
    });
  }

  List<Cliente> get _paginados {
    final inicio = _pagina * _porPagina;
    final fim = (inicio + _porPagina).clamp(0, _filtrados.length);
    return _filtrados.sublist(inicio, fim);
  }

  int get _totalPaginas => (_filtrados.length / _porPagina).ceil();

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildFiltros(),
          const SizedBox(height: 16),
          Expanded(child: _buildTabela()),
          const SizedBox(height: 12),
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
        backgroundColor: _C.verde,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_outlined, size: 18),
        label: const Text('Novo cliente',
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
            const Text('Clientes',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _C.primario)),
            Text('${_filtrados.length} registros encontrados',
                style: const TextStyle(fontSize: 13, color: _C.textoSec)),
          ],
        ),
        const Spacer(),
        _buildAbcChip('A', _clientes.where((c) => c.scoreAbc == 'A').length),
        const SizedBox(width: 8),
        _buildAbcChip('B', _clientes.where((c) => c.scoreAbc == 'B').length),
        const SizedBox(width: 8),
        _buildAbcChip('C', _clientes.where((c) => c.scoreAbc == 'C').length),
        if (!widget.standalone) ...[
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: () => _abrirFormulario(context),
            icon: const Icon(Icons.person_add_outlined, size: 16),
            label: const Text('Novo cliente',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _C.verde,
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

  Widget _buildAbcChip(String curva, int total) {
    final cor = curva == 'A' ? _C.verde : curva == 'B' ? _C.amarelo : _C.textoSec;
    final corClara = curva == 'A' ? _C.verdeClaro : curva == 'B' ? _C.amareloClaro : const Color(0xFFF3F4F6);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: corClara,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text('Curva $curva: $total',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cor)),
    );
  }

  // ── FILTROS
  Widget _buildFiltros() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _C.superficie,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _C.borda, width: 0.5),
      ),
      child: Row(
        children: [
          // Busca
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 38,
              child: TextField(
                controller: _busca,
                decoration: InputDecoration(
                  hintText: 'Buscar por nome, CPF/CNPJ, e-mail ou cidade...',
                  hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFD1D5DB)),
                  prefixIcon: const Icon(Icons.search, size: 18, color: _C.textoSec),
                  filled: true,
                  fillColor: _C.fundo,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _C.borda),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _C.borda),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _C.verde, width: 1.5),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _buildDropFiltro('Tipo', ['Todos', 'PF', 'PJ'], _filtroTipo,
              (v) => setState(() { _filtroTipo = v!; _filtrar(); })),
          const SizedBox(width: 10),
          _buildDropFiltro('Curva ABC', ['Todos', 'A', 'B', 'C'], _filtroAbc,
              (v) => setState(() { _filtroAbc = v!; _filtrar(); })),
          const SizedBox(width: 10),
          _buildDropFiltro('Status', ['Todos', 'ATIVA', 'RENOVACAO', 'ATRASADA', 'SEM'],
              _filtroStatus,
              (v) => setState(() { _filtroStatus = v!; _filtrar(); })),
          const SizedBox(width: 10),
          // Limpar filtros
          if (_filtroTipo != 'Todos' || _filtroAbc != 'Todos' ||
              _filtroStatus != 'Todos' || _busca.text.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                _busca.clear();
                setState(() {
                  _filtroTipo = 'Todos';
                  _filtroAbc = 'Todos';
                  _filtroStatus = 'Todos';
                });
                _filtrar();
              },
              icon: const Icon(Icons.clear, size: 14),
              label: const Text('Limpar', style: TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(foregroundColor: _C.textoSec),
            ),
        ],
      ),
    );
  }

  Widget _buildDropFiltro(String label, List<String> opcoes, String valor,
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
          hint: Text(label, style: const TextStyle(fontSize: 12, color: _C.textoSec)),
          items: opcoes.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
          onChanged: onChange,
        ),
      ),
    );
  }

  // ── TABELA
  Widget _buildTabela() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: _C.verde));
    }
    if (_filtrados.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline, size: 48, color: _C.textoSec),
            const SizedBox(height: 12),
            const Text('Nenhum cliente encontrado',
                style: TextStyle(fontSize: 15, color: _C.textoSec)),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => _abrirFormulario(context),
              child: const Text('Cadastrar novo cliente'),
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
          // Cabeçalho da tabela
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
                SizedBox(width: 36),
                Expanded(flex: 3, child: _ColHeader('CLIENTE')),
                Expanded(flex: 2, child: _ColHeader('CPF / CNPJ')),
                Expanded(flex: 2, child: _ColHeader('CONTATO')),
                Expanded(flex: 2, child: _ColHeader('CIDADE / UF')),
                SizedBox(width: 70, child: _ColHeader('CURVA')),
                SizedBox(width: 110, child: _ColHeader('STATUS')),
                SizedBox(width: 40),
              ],
            ),
          ),
          const Divider(height: 1, color: _C.borda),
          // Linhas
          Expanded(
            child: ListView.separated(
              itemCount: _paginados.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: _C.borda),
              itemBuilder: (_, i) => _buildLinha(_paginados[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinha(Cliente c) {
    final statusInfo = _statusInfo(c.statusApolice);

    return InkWell(
      onTap: () => _abrirDetalhe(context, c),
      hoverColor: _C.fundo,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: c.tipoPessoa == 'PF' ? _C.azulClaro : _C.verdeClaro,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                c.tipoPessoa == 'PF'
                    ? Icons.person_outline
                    : Icons.business_outlined,
                size: 16,
                color: c.tipoPessoa == 'PF' ? _C.azul : _C.verde,
              ),
            ),
            const SizedBox(width: 10),

            // Nome
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.nomeRazaoSocial,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _C.primario),
                      overflow: TextOverflow.ellipsis),
                  if (c.apelidoFantasia.isNotEmpty)
                    Text(c.apelidoFantasia,
                        style: const TextStyle(
                            fontSize: 11, color: _C.textoSec)),
                ],
              ),
            ),

            // CPF/CNPJ
            Expanded(
              flex: 2,
              child: Text(c.cpfCnpj,
                  style: const TextStyle(fontSize: 12, color: _C.textoSec)),
            ),

            // Contato
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.email,
                      style: const TextStyle(fontSize: 11, color: _C.textoSec),
                      overflow: TextOverflow.ellipsis),
                  Text(c.telefonePrincipal,
                      style: const TextStyle(fontSize: 11, color: _C.textoSec)),
                ],
              ),
            ),

            // Cidade
            Expanded(
              flex: 2,
              child: Text('${c.cidade} / ${c.estado}',
                  style: const TextStyle(fontSize: 12, color: _C.textoSec)),
            ),

            // Curva ABC
            SizedBox(
              width: 70,
              child: _badge(
                'Curva ${c.scoreAbc}',
                c.scoreAbc == 'A'
                    ? _C.verde
                    : c.scoreAbc == 'B'
                        ? _C.amarelo
                        : _C.textoSec,
                c.scoreAbc == 'A'
                    ? _C.verdeClaro
                    : c.scoreAbc == 'B'
                        ? _C.amareloClaro
                        : const Color(0xFFF3F4F6),
              ),
            ),

            // Status apólice
            SizedBox(
              width: 110,
              child: _badge(
                  statusInfo.$1, statusInfo.$2, statusInfo.$3),
            ),

            // Ações
            SizedBox(
              width: 40,
              child: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert,
                    size: 16, color: _C.textoSec),
                onSelected: (v) {
                  if (v == 'ver') _abrirDetalhe(context, c);
                  if (v == 'editar') _abrirFormulario(context, cliente: c);
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'ver', child: Text('Ver detalhes')),
                  const PopupMenuItem(value: 'editar', child: Text('Editar')),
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
          '${((_pagina + 1) * _porPagina).clamp(0, _filtrados.length)} '
          'de ${_filtrados.length}',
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
                            color:
                                ativo ? Colors.white : _C.textoSec)),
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
  (String, Color, Color) _statusInfo(String s) => switch (s) {
        'ATIVA' => ('Ativa', _C.verde, _C.verdeClaro),
        'RENOVACAO' => ('Renovação', _C.amarelo, _C.amareloClaro),
        'ATRASADA' => ('Atrasada', _C.vermelho, _C.vermelhoClaro),
        _ => ('Sem apólice', _C.textoSec, const Color(0xFFF3F4F6)),
      };

  Widget _badge(String texto, Color cor, Color corClara) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: corClara, borderRadius: BorderRadius.circular(20)),
      child: Text(texto,
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: cor)),
    );
  }

  void _abrirFormulario(BuildContext ctx, {Cliente? cliente}) {
    showDialog(
      context: ctx,
      barrierDismissible: false,
      builder: (_) => FormularioClienteDialog(cliente: cliente),
    ).then((_) => _carregar());
  }

  void _abrirDetalhe(BuildContext ctx, Cliente c) {
    showDialog(
      context: ctx,
      builder: (_) => DetalheClienteDialog(cliente: c),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// CABEÇALHO DE COLUNA
// ─────────────────────────────────────────────────────────────
class _ColHeader extends StatelessWidget {
  final String texto;
  const _ColHeader(this.texto);

  @override
  Widget build(BuildContext context) {
    return Text(texto,
        style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: _C.textoSec,
            letterSpacing: 0.5));
  }
}

// ─────────────────────────────────────────────────────────────
// FORMULÁRIO DE CADASTRO / EDIÇÃO
// ─────────────────────────────────────────────────────────────
class FormularioClienteDialog extends StatefulWidget {
  final Cliente? cliente;
  const FormularioClienteDialog({super.key, this.cliente});

  @override
  State<FormularioClienteDialog> createState() =>
      _FormularioClienteDialogState();
}

class _FormularioClienteDialogState extends State<FormularioClienteDialog> {
  final _formKey = GlobalKey<FormState>();
  String _tipo = 'PF';
  bool _loading = false;

  final _nome = TextEditingController();
  final _fantasia = TextEditingController();
  final _cpfCnpj = TextEditingController();
  final _email = TextEditingController();
  final _telefone = TextEditingController();
  final _cep = TextEditingController();
  final _logradouro = TextEditingController();
  final _numero = TextEditingController();
  final _bairro = TextEditingController();
  final _cidade = TextEditingController();
  final _obs = TextEditingController();
  // PF
  final _rg = TextEditingController();
  final _orgaoEmissor = TextEditingController();
  final _nascimento = TextEditingController();
  final _profissao = TextEditingController();
  final _cnhNum = TextEditingController();
  final _cnhCat = TextEditingController();
  final _cnhVal = TextEditingController();
  String _sexo = 'M';
  String _estadoCivil = 'Solteiro(a)';
  String _uf = 'SP';
  // PJ
  final _ie = TextEditingController();
  final _im = TextEditingController();
  final _cnae = TextEditingController();
  final _fundacao = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.cliente != null) {
      final c = widget.cliente!;
      _tipo = c.tipoPessoa;
      _nome.text = c.nomeRazaoSocial;
      _fantasia.text = c.apelidoFantasia;
      _cpfCnpj.text = c.cpfCnpj;
      _email.text = c.email;
      _telefone.text = c.telefonePrincipal;
      _uf = c.estado;
      _cidade.text = c.cidade;
      _cep.text = c.cep ?? '';
      _logradouro.text = c.logradouro ?? '';
      _numero.text = c.numero ?? '';
      _bairro.text = c.bairro ?? '';
      _obs.text = c.observacoes ?? '';
    }
  }

  @override
  void dispose() {
    for (final c in [_nome, _fantasia, _cpfCnpj, _email, _telefone, _cep,
      _logradouro, _numero, _bairro, _cidade, _obs, _rg, _orgaoEmissor,
      _nascimento, _profissao, _cnhNum, _cnhCat, _cnhVal, _ie, _im, _cnae,
      _fundacao]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id ?? '';
      await SyncManager().salvarLocal(
        tabela: 'clientes',
        dados: {
          'corretor_id': uid,
          'tipo_pessoa': _tipo,
          'nome_razao_social': _nome.text.trim(),
          'cpf_cnpj': _cpfCnpj.text.trim(),
          'email': _email.text.trim(),
          'telefone_principal': _telefone.text.trim(),
        },
        idExistente: widget.cliente?.id,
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
    final isEdicao = widget.cliente != null;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 680,
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85),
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
                  const Icon(Icons.person_add_outlined,
                      color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    isEdicao ? 'Editar cliente' : 'Novo cliente',
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white),
                  ),
                  const Spacer(),
                  // Toggle PF/PJ
                  if (!isEdicao)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: ['PF', 'PJ'].map((t) {
                          final sel = _tipo == t;
                          return GestureDetector(
                            onTap: () => setState(() => _tipo = t),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: sel
                                    ? _C.verde
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(t,
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: sel
                                          ? Colors.white
                                          : Colors.white70)),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.close,
                        color: Colors.white70, size: 20),
                  ),
                ],
              ),
            ),

            // Formulário
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _secao('Dados principais'),
                      _grid([
                        _campo(_tipo == 'PF' ? 'Nome completo*' : 'Razão social*',
                            _nome, obrigatorio: true, flex: 2),
                        _campo(_tipo == 'PF' ? 'CPF*' : 'CNPJ*',
                            _cpfCnpj, obrigatorio: true),
                      ]),
                      if (_tipo == 'PJ')
                        _grid([_campo('Nome fantasia', _fantasia, flex: 2)]),
                      _grid([
                        _campo('E-mail*', _email, obrigatorio: true),
                        _campo('Telefone*', _telefone, obrigatorio: true),
                      ]),

                      const SizedBox(height: 20),
                      _secao(_tipo == 'PF'
                          ? 'Dados pessoais (PF)'
                          : 'Dados empresariais (PJ)'),

                      if (_tipo == 'PF') ...[
                        _grid([
                          _campo('RG', _rg),
                          _campo('Órgão emissor', _orgaoEmissor),
                          _campo('Data de nascimento', _nascimento,
                              hint: 'DD/MM/AAAA'),
                        ]),
                        _grid([
                          _dropCampo('Sexo', ['M', 'F', 'Outro'], _sexo,
                              (v) => setState(() => _sexo = v!)),
                          _dropCampo(
                              'Estado civil',
                              ['Solteiro(a)', 'Casado(a)', 'Divorciado(a)', 'Viúvo(a)'],
                              _estadoCivil,
                              (v) => setState(() => _estadoCivil = v!)),
                          _campo('Profissão', _profissao),
                        ]),

                        const SizedBox(height: 20),
                        _secao('CNH'),
                        _grid([
                          _campo('Número CNH', _cnhNum),
                          _campo('Categoria', _cnhCat, hint: 'A, B, AB...'),
                          _campo('Validade', _cnhVal, hint: 'DD/MM/AAAA'),
                        ]),
                      ],

                      if (_tipo == 'PJ') ...[
                        _grid([
                          _campo('Inscrição estadual', _ie),
                          _campo('Inscrição municipal', _im),
                        ]),
                        _grid([
                          _campo('CNAE principal', _cnae, hint: '00.00-0/00'),
                          _campo('Data de fundação', _fundacao,
                              hint: 'DD/MM/AAAA'),
                        ]),
                      ],

                      const SizedBox(height: 20),
                      _secao('Endereço'),
                      _grid([
                        _campo('CEP', _cep, hint: '00000-000'),
                        _campo('Logradouro', _logradouro, flex: 2),
                        _campo('Número', _numero),
                      ]),
                      _grid([
                        _campo('Bairro', _bairro),
                        _campo('Cidade', _cidade),
                        _dropCampo('UF', _ufs, _uf,
                            (v) => setState(() => _uf = v!)),
                      ]),

                      const SizedBox(height: 20),
                      _secao('Observações'),
                      TextFormField(
                        controller: _obs,
                        maxLines: 3,
                        decoration: _dec('Notas internas sobre o cliente...'),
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
                border: Border(top: BorderSide(color: _C.borda)),
              ),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar',
                        style: TextStyle(color: _C.textoSec)),
                  ),
                  const Spacer(),
                  SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _salvar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _C.verde,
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
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : Text(isEdicao ? 'Salvar alterações' : 'Cadastrar cliente',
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

  Widget _secao(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(t,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _C.textoSec,
                letterSpacing: 0.3)),
      );

  Widget _grid(List<Widget> filhos) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: filhos.expand((w) sync* {
            yield w;
            if (w != filhos.last) yield const SizedBox(width: 10);
          }).toList(),
        ),
      );

  Widget _campo(String label, TextEditingController ctrl,
      {bool obrigatorio = false, int flex = 1, String? hint}) {
    return Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _C.primario)),
          const SizedBox(height: 4),
          TextFormField(
            controller: ctrl,
            style: const TextStyle(fontSize: 13),
            decoration: _dec(hint ?? ''),
            validator: obrigatorio
                ? (v) => (v == null || v.isEmpty) ? 'Obrigatório' : null
                : null,
          ),
        ],
      ),
    );
  }

  Widget _dropCampo(String label, List<String> opcoes, String valor,
      void Function(String?) onChange) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _C.primario)),
          const SizedBox(height: 4),
          DropdownButtonFormField<String>(
            value: valor,
            decoration: _dec(''),
            style: const TextStyle(fontSize: 13, color: _C.primario),
            items: opcoes
                .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                .toList(),
            onChanged: onChange,
          ),
        ],
      ),
    );
  }

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: Color(0xFFD1D5DB)),
        filled: true,
        fillColor: _C.fundo,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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

  static const _ufs = [
    'AC','AL','AP','AM','BA','CE','DF','ES','GO','MA','MT','MS',
    'MG','PA','PB','PR','PE','PI','RJ','RN','RS','RO','RR','SC',
    'SP','SE','TO'
  ];
}

// ─────────────────────────────────────────────────────────────
// DETALHE 360° DO CLIENTE
// ─────────────────────────────────────────────────────────────
class DetalheClienteDialog extends StatefulWidget {
  final Cliente cliente;
  const DetalheClienteDialog({super.key, required this.cliente});

  @override
  State<DetalheClienteDialog> createState() => _DetalheClienteDialogState();
}

class _DetalheClienteDialogState extends State<DetalheClienteDialog> {
  int _aba = 0;
  final _abas = ['Dados', 'Apólices', 'Sinistros', 'Financeiro', 'Endossos'];

  @override
  Widget build(BuildContext context) {
    final c = widget.cliente;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 700,
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: _C.primario,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: _C.verde,
                    child: Text(
                      c.nomeRazaoSocial.substring(0, 2).toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.nomeRazaoSocial,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700)),
                        Row(
                          children: [
                            Text(c.cpfCnpj,
                                style: const TextStyle(
                                    color: Colors.white60, fontSize: 12)),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(c.tipoPessoa,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600)),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: c.scoreAbc == 'A'
                                    ? _C.verde.withOpacity(0.3)
                                    : _C.amarelo.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text('Curva ${c.scoreAbc}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.close, color: Colors.white70),
                  ),
                ],
              ),
            ),

            // Abas
            Container(
              color: _C.fundo,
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
                      child: Text(
                        e.value,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                          color: sel ? _C.verde : _C.textoSec,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const Divider(height: 1, color: _C.borda),

            // Conteúdo das abas
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _buildAba(c),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAba(Cliente c) {
    switch (_aba) {
      case 0:
        return _buildDados(c);
      case 1:
        return _buildPlaceholder(Icons.verified_outlined, 'Apólices', 'Nenhuma apólice cadastrada ainda.');
      case 2:
        return _buildPlaceholder(Icons.warning_amber_outlined, 'Sinistros', 'Nenhum sinistro registrado.');
      case 3:
        return _buildPlaceholder(Icons.account_balance_wallet_outlined, 'Financeiro', 'Sem movimentações financeiras.');
      case 4:
        return _buildPlaceholder(Icons.file_copy_outlined, 'Endossos', 'Nenhum endosso realizado.');
      default:
        return const SizedBox();
    }
  }

  Widget _buildDados(Cliente c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _grupo('Contato', [
          _item('E-mail', c.email),
          _item('Telefone', c.telefonePrincipal),
          _item('Cidade/UF', '${c.cidade} / ${c.estado}'),
          if (c.cep != null) _item('CEP', c.cep!),
          if (c.logradouro != null)
            _item('Endereço', '${c.logradouro}, ${c.numero} — ${c.bairro}'),
        ]),
        if (c.tipoPessoa == 'PF') ...[
          _grupo('Dados pessoais', [
            if (c.rg != null) _item('RG', '${c.rg} / ${c.orgaoEmissor ?? ''}'),
            if (c.dataNascimento != null)
              _item('Nascimento', c.dataNascimento!),
            if (c.profissao != null) _item('Profissão', c.profissao!),
          ]),
          if (c.cnhNumero != null)
            _grupo('CNH', [
              _item('Número', c.cnhNumero!),
              _item('Categoria', c.cnhCategoria ?? ''),
              _item('Validade', c.cnhValidade ?? ''),
            ]),
        ],
        if (c.tipoPessoa == 'PJ')
          _grupo('Dados empresariais', [
            if (c.cnae != null) _item('CNAE', c.cnae!),
            if (c.inscricaoEstadual != null)
              _item('IE', c.inscricaoEstadual!),
            if (c.dataFundacao != null)
              _item('Fundação', c.dataFundacao!),
          ]),
        if (c.observacoes != null)
          _grupo('Observações', [_item('', c.observacoes!)]),
        _item('Cadastrado em', c.criadoEm),
      ],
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
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(children: filhos),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _item(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          if (label.isNotEmpty) ...[
            SizedBox(
              width: 120,
              child: Text(label,
                  style: const TextStyle(fontSize: 12, color: _C.textoSec)),
            ),
          ],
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

  Widget _buildPlaceholder(IconData icon, String titulo, String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(icon, size: 40, color: _C.textoSec),
            const SizedBox(height: 12),
            Text(titulo,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _C.primario)),
            const SizedBox(height: 6),
            Text(msg,
                style: const TextStyle(fontSize: 13, color: _C.textoSec)),
          ],
        ),
      ),
    );
  }
}