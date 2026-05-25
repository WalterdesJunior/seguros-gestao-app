import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/sync/sync_manager.dart';
import 'clientes_screen.dart';
import '../propostas/propostas_screen.dart';
import '../apolices/apolices_screen.dart';
import '../crm/crm_kanban_screen.dart';
import '../sinistros/sinistros_screen.dart';

// ─────────────────────────────────────────────────────────────
// PALETA DE CORES
// ─────────────────────────────────────────────────────────────
class _Cores {
  static const fundo = Color(0xFFF4F3EF);
  static const fundoEscuro = Color(0xFF0F1C2E);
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
  static const cinza = Color(0xFF6B7280);
  static const borda = Color(0xFFE5E7EB);
  static const textoPrimario = Color(0xFF0F1C2E);
  static const textoSecundario = Color(0xFF6B7280);
}

// ─────────────────────────────────────────────────────────────
// MODELOS DE DADOS
// ─────────────────────────────────────────────────────────────
class DashboardData {
  final double premioEmitido;
  final double comissaoBruta;
  final int apolicesAtivas;
  final int renovacoesPendentes;
  final int renovacoes90Dias;
  final int sinistrosAtivos;
  final int endossosMes;
  final int parcelasPagas;
  final int parcelasPendentes;
  final int parcelasAtrasadas;
  final List<ClienteABC> topClientes;
  final List<RamoData> producaoPorRamo;
  final List<SeguradoraData> concentracaoSeguradora;
  final List<SinistroAtivo> sinistros;
  final double lossRatio;
  final int leadsAtivos;
  final int propostasAbertas;
  final double taxaConversao;

  DashboardData({
    required this.premioEmitido,
    required this.comissaoBruta,
    required this.apolicesAtivas,
    required this.renovacoesPendentes,
    required this.renovacoes90Dias,
    required this.sinistrosAtivos,
    required this.endossosMes,
    required this.parcelasPagas,
    required this.parcelasPendentes,
    required this.parcelasAtrasadas,
    required this.topClientes,
    required this.producaoPorRamo,
    required this.concentracaoSeguradora,
    required this.sinistros,
    required this.lossRatio,
    required this.leadsAtivos,
    required this.propostasAbertas,
    required this.taxaConversao,
  });

  // Dados mock para visualização enquanto o banco não tem dados reais
  factory DashboardData.mock() => DashboardData(
        premioEmitido: 248750.00,
        comissaoBruta: 37312.50,
        apolicesAtivas: 143,
        renovacoesPendentes: 8,
        renovacoes90Dias: 31,
        sinistrosAtivos: 5,
        endossosMes: 12,
        parcelasPagas: 89,
        parcelasPendentes: 23,
        parcelasAtrasadas: 7,
        lossRatio: 42.3,
        leadsAtivos: 18,
        propostasAbertas: 9,
        taxaConversao: 64.5,
        topClientes: [
          ClienteABC('Construções Almeida Ltda', 38200, 'A'),
          ClienteABC('Maria Fernanda Souza', 24100, 'A'),
          ClienteABC('TechParts Indústria', 19800, 'A'),
          ClienteABC('João Carlos Pereira', 12400, 'B'),
          ClienteABC('Logística Norte S.A.', 9750, 'B'),
        ],
        producaoPorRamo: [
          RamoData('Auto', 42, _Cores.azul),
          RamoData('Vida', 18, _Cores.verde),
          RamoData('Saúde', 22, _Cores.amarelo),
          RamoData('RE', 11, _Cores.vermelho),
          RamoData('Outros', 7, _Cores.cinza),
        ],
        concentracaoSeguradora: [
          SeguradoraData('Porto Seguro', 31),
          SeguradoraData('Bradesco Seg.', 24),
          SeguradoraData('Allianz', 19),
          SeguradoraData('Tokio Marine', 15),
          SeguradoraData('Outros', 11),
        ],
        sinistros: [
          SinistroAtivo('SIN-2025-001', 'João Carlos Pereira', 'Colisão', 'VISTORIA'),
          SinistroAtivo('SIN-2025-002', 'Construções Almeida', 'Incêndio', 'EM_ANALISE'),
          SinistroAtivo('SIN-2025-003', 'Maria F. Souza', 'Roubo', 'AVISO'),
        ],
      );
}

class ClienteABC {
  final String nome;
  final double premio;
  final String curva;
  ClienteABC(this.nome, this.premio, this.curva);
}

class RamoData {
  final String nome;
  final int percentual;
  final Color cor;
  RamoData(this.nome, this.percentual, this.cor);
}

class SeguradoraData {
  final String nome;
  final int percentual;
  SeguradoraData(this.nome, this.percentual);
}

class SinistroAtivo {
  final String numero;
  final String cliente;
  final String tipo;
  final String status;
  SinistroAtivo(this.numero, this.cliente, this.tipo, this.status);
}

// ─────────────────────────────────────────────────────────────
// TELA PRINCIPAL DO DASHBOARD
// ─────────────────────────────────────────────────────────────
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _darkMode = false;
  int _menuSelecionado = 0;
  bool _loading = true;
  DashboardData? _data;
  String _periodo = 'Este mês';
  final List<String> _periodos = ['Esta semana', 'Este mês', 'Este trimestre', 'Este ano'];
  final List<String> _menuLabels = [
    'Dashboard', 'Clientes', 'Propostas', 'Apólices',
    'CRM', 'Sinistros', 'Financeiro', 'Relatórios',
  ];

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    setState(() => _loading = true);
    try {
      final db = await LocalDatabase.instance;
      final uid = Supabase.instance.client.auth.currentUser?.id ?? '';
      final hoje = DateTime.now();
      final hojeStr = hoje.toIso8601String().substring(0, 10);
      final em60 = hoje.add(const Duration(days: 60)).toIso8601String().substring(0, 10);
      final em90 = hoje.add(const Duration(days: 90)).toIso8601String().substring(0, 10);

      // Prêmio emitido + comissão (apólices ativas)
      final fin = await db.rawQuery(
        'SELECT COALESCE(SUM(premio_total),0) AS premio, COALESCE(SUM(valor_comissao),0) AS comissao '
        'FROM apolices WHERE corretor_id=? AND status=\'ATIVA\'',
        [uid],
      );
      final premioEmitido = (fin.first['premio'] as num).toDouble();
      final comissaoBruta = (fin.first['comissao'] as num).toDouble();

      // Apólices ativas
      final apolicesAtivas = (await db.rawQuery(
        'SELECT COUNT(*) AS cnt FROM apolices WHERE corretor_id=? AND status=\'ATIVA\'',
        [uid],
      )).first['cnt'] as int;

      // Renovações pendentes (60 dias) e preventivas (90 dias)
      final ren60 = (await db.rawQuery(
        'SELECT COUNT(*) AS cnt FROM apolices WHERE corretor_id=? AND status=\'ATIVA\' '
        'AND date(data_fim_vigencia) BETWEEN date(?) AND date(?)',
        [uid, hojeStr, em60],
      )).first['cnt'] as int;

      final ren90 = (await db.rawQuery(
        'SELECT COUNT(*) AS cnt FROM apolices WHERE corretor_id=? AND status=\'ATIVA\' '
        'AND date(data_fim_vigencia) BETWEEN date(?) AND date(?)',
        [uid, hojeStr, em90],
      )).first['cnt'] as int;

      // Parcelas
      final parcelas = await db.rawQuery(
        'SELECT '
        'SUM(CASE WHEN status=\'PAGA\' THEN 1 ELSE 0 END) AS pagas, '
        'SUM(CASE WHEN status=\'PENDENTE\' AND date(data_vencimento)>=date(?) THEN 1 ELSE 0 END) AS pendentes, '
        'SUM(CASE WHEN status!=\'PAGA\' AND date(data_vencimento)<date(?) THEN 1 ELSE 0 END) AS atrasadas '
        'FROM parcelas WHERE apolice_id IN (SELECT id FROM apolices WHERE corretor_id=?)',
        [hojeStr, hojeStr, uid],
      );
      final parcelasPagas = (parcelas.first['pagas'] as num? ?? 0).toInt();
      final parcelasPendentes = (parcelas.first['pendentes'] as num? ?? 0).toInt();
      final parcelasAtrasadas = (parcelas.first['atrasadas'] as num? ?? 0).toInt();

      // Propostas abertas
      final propostasAbertas = (await db.rawQuery(
        'SELECT COUNT(*) AS cnt FROM propostas WHERE corretor_id=? '
        'AND status NOT IN (\'APROVADA\',\'RECUSADA\',\'CANCELADA\')',
        [uid],
      )).first['cnt'] as int;

      // Leads ativos (CRM — cards que não foram fechados)
      final leadsAtivos = (await db.rawQuery(
        'SELECT COUNT(*) AS cnt FROM crm_cards WHERE corretor_id=? '
        'AND status NOT IN (\'GANHO\',\'PERDIDO\')',
        [uid],
      )).first['cnt'] as int;

      // Taxa de conversão
      final total = leadsAtivos + apolicesAtivas;
      final taxaConversao = total > 0 ? apolicesAtivas / total * 100.0 : 0.0;

      // Produção por ramo (% sobre prêmio total)
      final ramosRaw = await db.rawQuery(
        'SELECT COALESCE(ramo_tipo,\'Outros\') AS ramo, COALESCE(SUM(premio_total),0) AS total '
        'FROM apolices WHERE corretor_id=? AND status=\'ATIVA\' '
        'GROUP BY ramo ORDER BY total DESC LIMIT 5',
        [uid],
      );
      final totalRamos = ramosRaw.fold<double>(0, (s, r) => s + (r['total'] as num).toDouble());
      final cores = [_Cores.azul, _Cores.verde, _Cores.amarelo, _Cores.vermelho, _Cores.cinza];
      final producaoPorRamo = ramosRaw.asMap().entries.map((e) {
        final pct = totalRamos > 0 ? (e.value['total'] as num).toDouble() / totalRamos * 100 : 0.0;
        return RamoData(e.value['ramo'] as String, pct.round(), cores[e.key % cores.length]);
      }).toList();

      // Concentração por seguradora
      final segRaw = await db.rawQuery(
        'SELECT COALESCE(seguradora_nome,\'Outros\') AS seg, COALESCE(SUM(premio_total),0) AS total '
        'FROM apolices WHERE corretor_id=? AND status=\'ATIVA\' '
        'GROUP BY seg ORDER BY total DESC LIMIT 5',
        [uid],
      );
      final totalSeg = segRaw.fold<double>(0, (s, r) => s + (r['total'] as num).toDouble());
      final concentracaoSeguradora = segRaw.map((r) {
        final pct = totalSeg > 0 ? (r['total'] as num).toDouble() / totalSeg * 100 : 0.0;
        return SeguradoraData(r['seg'] as String, pct.round());
      }).toList();

      // Top clientes por prêmio com curva ABC
      final clientesRaw = await db.rawQuery(
        'SELECT c.nome_razao_social AS nome, COALESCE(SUM(a.premio_total),0) AS premio '
        'FROM clientes c JOIN apolices a ON a.cliente_id=c.id '
        'WHERE a.corretor_id=? AND a.status=\'ATIVA\' '
        'GROUP BY c.id ORDER BY premio DESC LIMIT 5',
        [uid],
      );
      final totalClientes = clientesRaw.fold<double>(0, (s, r) => s + (r['premio'] as num).toDouble());
      double acumulado = 0;
      final topClientes = clientesRaw.map((r) {
        final premio = (r['premio'] as num).toDouble();
        acumulado += totalClientes > 0 ? premio / totalClientes * 100 : 0;
        final curva = acumulado <= 50 ? 'A' : acumulado <= 80 ? 'B' : 'C';
        return ClienteABC(r['nome'] as String, premio, curva);
      }).toList();

      setState(() {
        _data = DashboardData(
          premioEmitido: premioEmitido,
          comissaoBruta: comissaoBruta,
          apolicesAtivas: apolicesAtivas,
          renovacoesPendentes: ren60,
          renovacoes90Dias: ren90,
          sinistrosAtivos: 0,
          endossosMes: 0,
          parcelasPagas: parcelasPagas,
          parcelasPendentes: parcelasPendentes,
          parcelasAtrasadas: parcelasAtrasadas,
          topClientes: topClientes,
          producaoPorRamo: producaoPorRamo,
          concentracaoSeguradora: concentracaoSeguradora,
          sinistros: [],
          lossRatio: 0,
          leadsAtivos: leadsAtivos,
          propostasAbertas: propostasAbertas,
          taxaConversao: taxaConversao,
        );
        _loading = false;
      });
    } catch (e) {
      debugPrint('[Dashboard] Erro ao carregar: $e');
      setState(() {
        _data = DashboardData(
          premioEmitido: 0, comissaoBruta: 0, apolicesAtivas: 0,
          renovacoesPendentes: 0, renovacoes90Dias: 0, sinistrosAtivos: 0,
          endossosMes: 0, parcelasPagas: 0, parcelasPendentes: 0,
          parcelasAtrasadas: 0, topClientes: [], producaoPorRamo: [],
          concentracaoSeguradora: [], sinistros: [], lossRatio: 0,
          leadsAtivos: 0, propostasAbertas: 0, taxaConversao: 0,
        );
        _loading = false;
      });
    }
  }

  Color get _bg => _darkMode ? const Color(0xFF0A1628) : _Cores.fundo;
  Color get _superficie => _darkMode ? const Color(0xFF0F1C2E) : Colors.white;
  Color get _textoPrimario => _darkMode ? Colors.white : _Cores.textoPrimario;
  Color get _textoSecundario => _darkMode ? const Color(0xFF8A9BB0) : _Cores.textoSecundario;
  Color get _borda => _darkMode ? const Color(0xFF1E3A5F) : _Cores.borda;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Row(
        children: [
          _buildMenuLateral(),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(child: _buildConteudo()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── MENU LATERAL
  Widget _buildMenuLateral() {
    final itens = [
      {'icon': Icons.dashboard_outlined, 'label': 'Dashboard'},
      {'icon': Icons.people_outline, 'label': 'Clientes'},
      {'icon': Icons.description_outlined, 'label': 'Propostas'},
      {'icon': Icons.verified_outlined, 'label': 'Apólices'},
      {'icon': Icons.view_kanban_outlined, 'label': 'CRM'},
      {'icon': Icons.warning_amber_outlined, 'label': 'Sinistros'},
      {'icon': Icons.account_balance_wallet_outlined, 'label': 'Financeiro'},
      {'icon': Icons.bar_chart_outlined, 'label': 'Relatórios'},
    ];

    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: _superficie,
        border: Border(right: BorderSide(color: _borda, width: 0.5)),
      ),
      child: Column(
        children: [
          // Logo
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: _Cores.fundoEscuro,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.shield_outlined,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                Text(
                  'CorretorPro',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _textoPrimario,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: _borda, height: 1),
          const SizedBox(height: 8),

          // Itens do menu
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: itens.length,
              itemBuilder: (_, i) {
                final ativo = _menuSelecionado == i;
                return GestureDetector(
                  onTap: () => setState(() => _menuSelecionado = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: ativo
                          ? _Cores.verdeClaro
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          itens[i]['icon'] as IconData,
                          size: 18,
                          color: ativo ? _Cores.verde : _textoSecundario,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          itens[i]['label'] as String,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: ativo
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: ativo ? _Cores.verdeTexto : _textoSecundario,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          Divider(color: _borda, height: 1),

          // Usuário logado
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: _Cores.verdeClaro,
                  child: Text(
                    _getIniciais(),
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _Cores.verdeTexto),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getNome(),
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _textoPrimario),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Corretor',
                        style: TextStyle(
                            fontSize: 10, color: _textoSecundario),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: _logout,
                  child: Icon(Icons.logout_outlined,
                      size: 16, color: _textoSecundario),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── TOPBAR
  Widget _buildTopBar() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: _superficie,
        border: Border(bottom: BorderSide(color: _borda, width: 0.5)),
      ),
      child: Row(
        children: [
          Text(
            _menuLabels[_menuSelecionado],
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _textoPrimario),
          ),
          const Spacer(),

          // Seletor de período
          Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: _borda),
              borderRadius: BorderRadius.circular(8),
              color: _bg,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _periodo,
                isDense: true,
                style: TextStyle(fontSize: 12, color: _textoPrimario),
                dropdownColor: _superficie,
                items: _periodos
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (v) {
                  setState(() => _periodo = v!);
                  _carregarDados();
                },
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Dark mode toggle
          GestureDetector(
            onTap: () => setState(() => _darkMode = !_darkMode),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                border: Border.all(color: _borda),
                borderRadius: BorderRadius.circular(8),
                color: _bg,
              ),
              child: Icon(
                _darkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                size: 16,
                color: _textoSecundario,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Notificações
          Stack(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  border: Border.all(color: _borda),
                  borderRadius: BorderRadius.circular(8),
                  color: _bg,
                ),
                child: Icon(Icons.notifications_outlined,
                    size: 16, color: _textoSecundario),
              ),
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: _Cores.vermelho,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── ROTEAMENTO DE CONTEÚDO
  Widget _buildConteudo() {
    switch (_menuSelecionado) {
      case 1:
        return const ClientesScreen(standalone: false);
      case 2:
        return const PropostasScreen(standalone: false);
      case 3:
        return const ApolicesScreen(standalone: false);
      case 4:
        return const CrmKanbanScreen(standalone: false);
      case 5:
        return const SinistrosScreen(standalone: false);
      default:
        if (_loading) {
          return const Center(child: CircularProgressIndicator(color: _Cores.verde));
        }
        return _buildDashboardConteudo();
    }
  }

  // ── CONTEÚDO PRINCIPAL DO DASHBOARD
  Widget _buildDashboardConteudo() {
    final d = _data!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── KPIs principais
          _buildSecao('Resumo financeiro — $_periodo'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildKPI('Prêmio emitido',
                  _formatReal(d.premioEmitido), Icons.trending_up_outlined,
                  _Cores.azul, _Cores.azulClaro, '+12% vs mês anterior')),
              const SizedBox(width: 12),
              Expanded(child: _buildKPI('Comissão bruta',
                  _formatReal(d.comissaoBruta), Icons.account_balance_wallet_outlined,
                  _Cores.verde, _Cores.verdeClaro, '15% sobre prêmio')),
              const SizedBox(width: 12),
              Expanded(child: _buildKPI('Apólices ativas',
                  '${d.apolicesAtivas}', Icons.verified_outlined,
                  _Cores.azul, _Cores.azulClaro, 'carteira atual')),
              const SizedBox(width: 12),
              Expanded(child: _buildKPI('Taxa de conversão',
                  '${d.taxaConversao.toStringAsFixed(1)}%', Icons.show_chart_outlined,
                  _Cores.verde, _Cores.verdeClaro, 'leads → apólices')),
            ],
          ),

          const SizedBox(height: 24),

          // ── Alertas operacionais
          _buildSecao('Alertas operacionais'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildAlerta(
                  'Renovações pendentes',
                  '${d.renovacoesPendentes}',
                  'Vencem em 60 dias',
                  Icons.update_outlined,
                  _Cores.amarelo, _Cores.amareloClaro, _Cores.amareloTexto)),
              const SizedBox(width: 12),
              Expanded(child: _buildAlerta(
                  'Renovações (90 dias)',
                  '${d.renovacoes90Dias}',
                  'Atenção preventiva',
                  Icons.calendar_today_outlined,
                  _Cores.azul, _Cores.azulClaro, _Cores.azulTexto)),
              const SizedBox(width: 12),
              Expanded(child: _buildAlerta(
                  'Parcelas atrasadas',
                  '${d.parcelasAtrasadas}',
                  'Cobrança urgente',
                  Icons.warning_amber_outlined,
                  _Cores.vermelho, _Cores.vermelhoClaro, _Cores.vermelhoTexto)),
              const SizedBox(width: 12),
              Expanded(child: _buildAlerta(
                  'Sinistros ativos',
                  '${d.sinistrosAtivos}',
                  'Em acompanhamento',
                  Icons.healing_outlined,
                  _Cores.amarelo, _Cores.amareloClaro, _Cores.amareloTexto)),
            ],
          ),

          const SizedBox(height: 24),

          // ── Linha 3: Ramos + Funil + Loss Ratio
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Produção por ramo
              Expanded(
                flex: 3,
                child: _buildCard(
                  titulo: 'Produção por ramo',
                  child: Column(
                    children: d.producaoPorRamo.map((r) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: r.cor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(r.nome,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: _textoPrimario)),
                                ),
                                Text('${r.percentual}%',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: _textoPrimario)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: r.percentual / 100,
                                backgroundColor: _borda,
                                valueColor: AlwaysStoppedAnimation(r.cor),
                                minHeight: 6,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Funil de vendas
              Expanded(
                flex: 2,
                child: _buildCard(
                  titulo: 'Funil de vendas',
                  child: Column(
                    children: [
                      _buildFunilItem('Leads ativos', d.leadsAtivos, 100, _Cores.cinza),
                      const SizedBox(height: 8),
                      _buildFunilItem('Propostas', d.propostasAbertas, d.leadsAtivos, _Cores.azul),
                      const SizedBox(height: 8),
                      _buildFunilItem('Convertidos', (d.taxaConversao / 100 * d.leadsAtivos).round(), d.leadsAtivos, _Cores.verde),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _Cores.verdeClaro,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.show_chart,
                                color: _Cores.verde, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              'Conversão: ${d.taxaConversao.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _Cores.verdeTexto),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Loss Ratio
              Expanded(
                flex: 2,
                child: _buildCard(
                  titulo: 'Loss Ratio (Sinistralidade)',
                  child: Column(
                    children: [
                      Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 100,
                              height: 100,
                              child: CircularProgressIndicator(
                                value: d.lossRatio / 100,
                                strokeWidth: 10,
                                backgroundColor: _borda,
                                valueColor: AlwaysStoppedAnimation(
                                  d.lossRatio < 40
                                      ? _Cores.verde
                                      : d.lossRatio < 70
                                          ? _Cores.amarelo
                                          : _Cores.vermelho,
                                ),
                              ),
                            ),
                            Column(
                              children: [
                                Text(
                                  '${d.lossRatio.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: _textoPrimario,
                                  ),
                                ),
                                Text('ratio',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: _textoSecundario)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildBadgeStatus(
                        d.lossRatio < 40
                            ? 'Carteira saudável'
                            : d.lossRatio < 70
                                ? 'Atenção necessária'
                                : 'Risco elevado',
                        d.lossRatio < 40
                            ? _Cores.verde
                            : d.lossRatio < 70
                                ? _Cores.amarelo
                                : _Cores.vermelho,
                        d.lossRatio < 40
                            ? _Cores.verdeClaro
                            : d.lossRatio < 70
                                ? _Cores.amareloClaro
                                : _Cores.vermelhoClaro,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Fórmula: Sinistros Pagos / Prêmio Líquido × 100',
                        style: TextStyle(
                            fontSize: 10, color: _textoSecundario),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ── Linha 4: Curva ABC + Concentração Seguradora
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Curva ABC
              Expanded(
                flex: 3,
                child: _buildCard(
                  titulo: 'Ranking de clientes — Curva ABC',
                  child: Column(
                    children: d.topClientes.asMap().entries.map((e) {
                      final i = e.key;
                      final c = e.value;
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: i < d.topClientes.length - 1
                                  ? _borda
                                  : Colors.transparent,
                              width: 0.5,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: _bg,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: _borda),
                              ),
                              child: Center(
                                child: Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _textoSecundario),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(c.nome,
                                  style: TextStyle(
                                      fontSize: 12, color: _textoPrimario)),
                            ),
                            _buildBadgeStatus(
                              c.curva,
                              c.curva == 'A' ? _Cores.verde : _Cores.amarelo,
                              c.curva == 'A'
                                  ? _Cores.verdeClaro
                                  : _Cores.amareloClaro,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _formatReal(c.premio),
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _textoPrimario),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Concentração por seguradora
              Expanded(
                flex: 2,
                child: _buildCard(
                  titulo: 'Concentração por seguradora',
                  child: Column(
                    children: d.concentracaoSeguradora.map((s) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.nome,
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: _textoPrimario)),
                                  const SizedBox(height: 3),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: s.percentual / 100,
                                      backgroundColor: _borda,
                                      valueColor: AlwaysStoppedAnimation(
                                        s.percentual > 30
                                            ? _Cores.amarelo
                                            : _Cores.azul,
                                      ),
                                      minHeight: 5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${s.percentual}%',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: s.percentual > 30
                                      ? _Cores.amarelo
                                      : _textoPrimario),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ── Linha 5: Parcelas + Sinistros ativos
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status de pagamentos
              Expanded(
                flex: 2,
                child: _buildCard(
                  titulo: 'Status de pagamentos',
                  child: Column(
                    children: [
                      _buildPagamentoItem('Pagas', d.parcelasPagas,
                          d.parcelasPagas + d.parcelasPendentes + d.parcelasAtrasadas,
                          _Cores.verde, _Cores.verdeClaro, _Cores.verdeTexto),
                      const SizedBox(height: 10),
                      _buildPagamentoItem('Pendentes', d.parcelasPendentes,
                          d.parcelasPagas + d.parcelasPendentes + d.parcelasAtrasadas,
                          _Cores.amarelo, _Cores.amareloClaro, _Cores.amareloTexto),
                      const SizedBox(height: 10),
                      _buildPagamentoItem('Atrasadas', d.parcelasAtrasadas,
                          d.parcelasPagas + d.parcelasPendentes + d.parcelasAtrasadas,
                          _Cores.vermelho, _Cores.vermelhoClaro, _Cores.vermelhoTexto),
                      const SizedBox(height: 12),
                      Text(
                        'Total: ${d.parcelasPagas + d.parcelasPendentes + d.parcelasAtrasadas} parcelas',
                        style: TextStyle(fontSize: 11, color: _textoSecundario),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Sinistros ativos
              Expanded(
                flex: 3,
                child: _buildCard(
                  titulo: 'Sinistros em andamento',
                  child: Column(
                    children: d.sinistros.map((s) {
                      final cor = s.status == 'AVISO'
                          ? _Cores.amarelo
                          : s.status == 'VISTORIA'
                              ? _Cores.azul
                              : _Cores.vermelho;
                      final corClara = s.status == 'AVISO'
                          ? _Cores.amareloClaro
                          : s.status == 'VISTORIA'
                              ? _Cores.azulClaro
                              : _Cores.vermelhoClaro;
                      final corTexto = s.status == 'AVISO'
                          ? _Cores.amareloTexto
                          : s.status == 'VISTORIA'
                              ? _Cores.azulTexto
                              : _Cores.vermelhoTexto;
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: _borda, width: 0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.numero,
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: _textoSecundario)),
                                  Text(s.cliente,
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: _textoPrimario)),
                                  Text(s.tipo,
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: _textoSecundario)),
                                ],
                              ),
                            ),
                            _buildBadgeStatus(
                                s.status.replaceAll('_', ' '),
                                cor, corClara,
                                textoColor: corTexto),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Endossos do mês
              Expanded(
                flex: 2,
                child: _buildCard(
                  titulo: 'Controle operacional',
                  child: Column(
                    children: [
                      _buildOperacionalItem(
                          'Endossos no mês',
                          '${_data!.endossosMes}',
                          Icons.file_copy_outlined,
                          _Cores.azul),
                      const SizedBox(height: 12),
                      _buildOperacionalItem(
                          'Leads no funil',
                          '${_data!.leadsAtivos}',
                          Icons.person_add_outlined,
                          _Cores.verde),
                      const SizedBox(height: 12),
                      _buildOperacionalItem(
                          'Propostas abertas',
                          '${_data!.propostasAbertas}',
                          Icons.description_outlined,
                          _Cores.amarelo),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ── WIDGETS DE SUPORTE

  Widget _buildSecao(String titulo) {
    return Text(
      titulo,
      style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: _textoSecundario,
          letterSpacing: 0.3),
    );
  }

  Widget _buildCard({required String titulo, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _superficie,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borda, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _textoSecundario)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildKPI(String label, String valor, IconData icon,
      Color cor, Color corClara, String sub) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _superficie,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borda, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    color: corClara, borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: cor, size: 16),
              ),
              const Spacer(),
              const Icon(Icons.arrow_upward_rounded,
                  color: _Cores.verde, size: 14),
            ],
          ),
          const SizedBox(height: 12),
          Text(valor,
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _textoPrimario)),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(fontSize: 11, color: _textoSecundario)),
          const SizedBox(height: 2),
          Text(sub,
              style: const TextStyle(fontSize: 10, color: _Cores.verde)),
        ],
      ),
    );
  }

  Widget _buildAlerta(String label, String valor, String sub,
      IconData icon, Color cor, Color corClara, Color corTexto) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: corClara,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cor.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: cor, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(valor,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: corTexto)),
                Text(label,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: corTexto)),
                Text(sub,
                    style: TextStyle(
                        fontSize: 10, color: corTexto.withValues(alpha: 0.7))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFunilItem(String label, int valor, int total, Color cor) {
    final pct = total > 0 ? valor / total : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
                child: Text(label,
                    style: TextStyle(fontSize: 11, color: _textoSecundario))),
            Text('$valor',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _textoPrimario)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: _borda,
            valueColor: AlwaysStoppedAnimation(cor),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildPagamentoItem(String label, int valor, int total,
      Color cor, Color corClara, Color corTexto) {
    final pct = total > 0 ? valor / total : 0.0;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
              color: corClara, borderRadius: BorderRadius.circular(6)),
          child: Text(label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: corTexto)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: _borda,
              valueColor: AlwaysStoppedAnimation(cor),
              minHeight: 6,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('$valor',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _textoPrimario)),
      ],
    );
  }

  Widget _buildOperacionalItem(
      String label, String valor, IconData icon, Color cor) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: cor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: cor, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label,
              style: TextStyle(fontSize: 12, color: _textoSecundario)),
        ),
        Text(valor,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _textoPrimario)),
      ],
    );
  }

  Widget _buildBadgeStatus(String texto, Color cor, Color corClara,
      {Color? textoColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: corClara, borderRadius: BorderRadius.circular(20)),
      child: Text(texto,
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: textoColor ?? cor)),
    );
  }

  // ── HELPERS
  String _formatReal(double valor) {
    return 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',').replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  String _getNome() {
    final user = Supabase.instance.client.auth.currentUser;
    return user?.userMetadata?['nome_completo'] ?? user?.email ?? 'Usuário';
  }

  String _getIniciais() {
    final nome = _getNome();
    final partes = nome.split(' ');
    if (partes.length >= 2) return '${partes[0][0]}${partes[1][0]}'.toUpperCase();
    return nome.substring(0, 2).toUpperCase();
  }

  Future<void> _logout() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) Navigator.of(context).pushReplacementNamed('/');
  }
}