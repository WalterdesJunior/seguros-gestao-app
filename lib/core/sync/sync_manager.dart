// ============================================================
// SYNC MANAGER — MODO OFFLINE FIRST
// Arquitetura: SQLite local ↔ Supabase (PostgreSQL)
// Padrão: Command Queue + Conflict Resolution + Delta Sync
// ============================================================

import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

// ─────────────────────────────────────────────────────────────
// MODELOS DE SUPORTE
// ─────────────────────────────────────────────────────────────

enum SyncOperacao { insert, update, delete }

enum SyncStatus { pendente, sincronizando, sincronizado, erro }

class SyncCommand {
  final String id;
  final String tabela;
  final SyncOperacao operacao;
  final String registroId;
  final Map<String, dynamic> payload;
  final DateTime criadoEm;
  int tentativas;
  String? erroMensagem;

  SyncCommand({
    required this.id,
    required this.tabela,
    required this.operacao,
    required this.registroId,
    required this.payload,
    required this.criadoEm,
    this.tentativas = 0,
    this.erroMensagem,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'tabela': tabela,
    'operacao': operacao.name.toUpperCase(),
    'registro_id': registroId,
    'payload': jsonEncode(payload),
    'criado_em': criadoEm.toIso8601String(),
    'tentativas': tentativas,
    'erro_mensagem': erroMensagem,
    'processado': 0,
  };

  factory SyncCommand.fromMap(Map<String, dynamic> map) => SyncCommand(
    id: map['id'],
    tabela: map['tabela'],
    operacao: SyncOperacao.values.firstWhere(
      (e) => e.name.toUpperCase() == map['operacao'],
    ),
    registroId: map['registro_id'],
    payload: jsonDecode(map['payload'] as String),
    criadoEm: DateTime.parse(map['criado_em']),
    tentativas: map['tentativas'] ?? 0,
    erroMensagem: map['erro_mensagem'],
  );
}

// ─────────────────────────────────────────────────────────────
// BANCO LOCAL (SQLite)
// ─────────────────────────────────────────────────────────────

class LocalDatabase {
  static Database? _db;
  static const String _dbName = 'corretor_offline.db';
  static const int _version = 1;

  static Future<Database> get instance async {
    _db ??= await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final path = await getDatabasesPath();
    return openDatabase(
      '$path/$_dbName',
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      -- Espelho simplificado das tabelas principais (somente campos essenciais)

      CREATE TABLE IF NOT EXISTS clientes (
        id TEXT PRIMARY KEY,
        corretor_id TEXT NOT NULL,
        tipo_pessoa TEXT NOT NULL,
        nome_razao_social TEXT NOT NULL,
        cpf_cnpj TEXT NOT NULL,
        email TEXT,
        telefone_principal TEXT,
        status_sync TEXT DEFAULT 'PENDENTE',
        atualizado_em TEXT,
        criado_em TEXT
      );

      CREATE TABLE IF NOT EXISTS apolices (
        id TEXT PRIMARY KEY,
        numero_apolice TEXT,
        cliente_id TEXT NOT NULL,
        corretor_id TEXT NOT NULL,
        seguradora_nome TEXT,
        ramo_tipo TEXT,
        status TEXT,
        data_inicio_vigencia TEXT,
        data_fim_vigencia TEXT,
        premio_total REAL,
        valor_comissao REAL,
        status_sync TEXT DEFAULT 'PENDENTE',
        atualizado_em TEXT,
        criado_em TEXT
      );

      CREATE TABLE IF NOT EXISTS propostas (
        id TEXT PRIMARY KEY,
        numero_proposta TEXT,
        cliente_id TEXT NOT NULL,
        corretor_id TEXT NOT NULL,
        seguradora_nome TEXT,
        ramo_tipo TEXT,
        status TEXT DEFAULT 'rascunho',
        premio_liquido REAL DEFAULT 0,
        iof REAL DEFAULT 0,
        custo_apolice REAL DEFAULT 0,
        premio_total REAL DEFAULT 0,
        percentual_comissao REAL DEFAULT 0,
        valor_comissao REAL DEFAULT 0,
        num_parcelas INTEGER DEFAULT 1,
        forma_pagamento TEXT,
        data_inicio TEXT,
        data_fim TEXT,
        data_transmissao TEXT,
        motivo_recusa TEXT,
        observacoes TEXT,
        status_sync TEXT DEFAULT 'PENDENTE',
        atualizado_em TEXT,
        criado_em TEXT
      );

      CREATE TABLE IF NOT EXISTS crm_cards (
        id TEXT PRIMARY KEY,
        corretor_id TEXT NOT NULL,
        cliente_id TEXT,
        status TEXT NOT NULL,
        titulo TEXT NOT NULL,
        valor_estimado REAL,
        posicao_coluna INTEGER,
        status_sync TEXT DEFAULT 'PENDENTE',
        atualizado_em TEXT,
        criado_em TEXT
      );

      CREATE TABLE IF NOT EXISTS parcelas (
        id TEXT PRIMARY KEY,
        apolice_id TEXT NOT NULL,
        numero_parcela INTEGER,
        valor_parcela REAL,
        data_vencimento TEXT,
        status TEXT DEFAULT 'PENDENTE',
        status_sync TEXT DEFAULT 'SINCRONIZADO',
        atualizado_em TEXT
      );

      -- Fila de comandos aguardando sync
      CREATE TABLE IF NOT EXISTS sync_queue (
        id TEXT PRIMARY KEY,
        tabela TEXT NOT NULL,
        operacao TEXT NOT NULL,
        registro_id TEXT NOT NULL,
        payload TEXT NOT NULL,
        tentativas INTEGER DEFAULT 0,
        processado INTEGER DEFAULT 0,
        erro_mensagem TEXT,
        criado_em TEXT NOT NULL
      );

      -- Metadados de sincronização por tabela
      CREATE TABLE IF NOT EXISTS sync_metadata (
        tabela TEXT PRIMARY KEY,
        ultimo_sync TEXT,
        ultimo_cursor TEXT
      );

      CREATE INDEX idx_sync_queue_pendente ON sync_queue(processado) WHERE processado = 0;
      CREATE INDEX idx_clientes_corretor ON clientes(corretor_id);
      CREATE INDEX idx_apolices_vencimento ON apolices(data_fim_vigencia);
    ''');
  }

  static Future<void> _onUpgrade(Database db, int oldV, int newV) async {
    // Migrações futuras aqui — nunca dropar tabelas em produção
  }
}

// ─────────────────────────────────────────────────────────────
// SYNC MANAGER PRINCIPAL
// ─────────────────────────────────────────────────────────────

class SyncManager {
  static final SyncManager _instance = SyncManager._internal();
  factory SyncManager() => _instance;
  SyncManager._internal();

  final SupabaseClient _supabase = Supabase.instance.client;
  final Uuid _uuid = const Uuid();

  // Streams para UI
  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();
  final StreamController<int> _pendingCountController =
      StreamController<int>.broadcast();

  Stream<SyncStatus> get statusStream => _statusController.stream;
  Stream<int> get pendingCountStream => _pendingCountController.stream;

  Timer? _syncTimer;
  bool _isSyncing = false;
  bool _isOnline = false;

  // Tabelas sincronizáveis com prioridade
  static const List<String> _tabelasPrioridade = [
    'clientes',      // Prioridade 1: dados base
    'propostas',     // Prioridade 2: transações
    'apolices',      // Prioridade 3: contratos
    'crm_cards',     // Prioridade 4: CRM
    'parcelas',      // Prioridade 5: financeiro
  ];

  // ─────────────────────────────────────────────────────────
  // INICIALIZAÇÃO
  // ─────────────────────────────────────────────────────────

  Future<void> initialize() async {
    await LocalDatabase.instance; // garante criação do DB

    // Monitora conectividade
    Connectivity().onConnectivityChanged.listen((results) {
      final wasOnline = _isOnline;
      _isOnline = results.any((r) =>
        r == ConnectivityResult.mobile ||
        r == ConnectivityResult.wifi ||
        r == ConnectivityResult.ethernet
      );

      if (!wasOnline && _isOnline) {
        // Voltou online: sincroniza imediatamente
        syncAll(forcar: true);
      }
    });

    // Verifica conectividade inicial
    final result = await Connectivity().checkConnectivity();
    _isOnline = result.any((r) =>
      r == ConnectivityResult.mobile ||
      r == ConnectivityResult.wifi
    );

    // Timer de sync periódico (a cada 5 minutos quando online)
    _syncTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (_isOnline && !_isSyncing) syncAll();
    });

    // Sync inicial se online
    if (_isOnline) await syncAll();
  }

  void dispose() {
    _syncTimer?.cancel();
    _statusController.close();
    _pendingCountController.close();
  }

  // ─────────────────────────────────────────────────────────
  // OPERAÇÕES LOCAIS (escrita offline-first)
  // ─────────────────────────────────────────────────────────

  /// Insere ou atualiza localmente e enfileira para sync
  Future<String> salvarLocal({
    required String tabela,
    required Map<String, dynamic> dados,
    String? idExistente,
  }) async {
    final db = await LocalDatabase.instance;
    final id = idExistente ?? _uuid.v4();
    final now = DateTime.now().toIso8601String();
    final operacao = idExistente == null
        ? SyncOperacao.insert
        : SyncOperacao.update;

    final registro = {
      ...dados,
      'id': id,
      'atualizado_em': now,
      if (idExistente == null) 'criado_em': now,
      'status_sync': 'PENDENTE',
    };

    await db.transaction((txn) async {
      // 1. Salva localmente
      await txn.insert(
        tabela,
        registro,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // 2. Enfileira comando de sync
      await txn.insert('sync_queue', SyncCommand(
        id: _uuid.v4(),
        tabela: tabela,
        operacao: operacao,
        registroId: id,
        payload: registro,
        criadoEm: DateTime.now(),
      ).toMap());
    });

    // Atualiza contador de pendentes
    _emitPendingCount(db);

    // Tenta sync imediato se online
    if (_isOnline) unawaited(syncAll());

    return id;
  }

  /// Deleta localmente e enfileira
  Future<void> deletarLocal({
    required String tabela,
    required String id,
  }) async {
    final db = await LocalDatabase.instance;

    await db.transaction((txn) async {
      await txn.delete(tabela, where: 'id = ?', whereArgs: [id]);
      await txn.insert('sync_queue', SyncCommand(
        id: _uuid.v4(),
        tabela: tabela,
        operacao: SyncOperacao.delete,
        registroId: id,
        payload: {'id': id},
        criadoEm: DateTime.now(),
      ).toMap());
    });

    _emitPendingCount(db);
    if (_isOnline) unawaited(syncAll());
  }

  // ─────────────────────────────────────────────────────────
  // SYNC BIDIRECIONAL
  // ─────────────────────────────────────────────────────────

  Future<void> syncAll({bool forcar = false}) async {
    if (_isSyncing && !forcar) return;
    if (!_isOnline) return;

    _isSyncing = true;
    _statusController.add(SyncStatus.sincronizando);

    try {
      // FASE 1: Envia comandos pendentes (upload)
      await _processarFila();

      // FASE 2: Busca atualizações do servidor (download)
      for (final tabela in _tabelasPrioridade) {
        await _baixarAtualizacoes(tabela);
      }

      _statusController.add(SyncStatus.sincronizado);
    } catch (e) {
      _statusController.add(SyncStatus.erro);
      debugPrint('[SyncManager] Erro durante sync: $e');
    } finally {
      _isSyncing = false;
    }
  }

  // ─────────────────────────────────────────────────────────
  // FASE 1: UPLOAD (Fila → Supabase)
  // ─────────────────────────────────────────────────────────

  Future<void> _processarFila() async {
    final db = await LocalDatabase.instance;

    final registros = await db.query(
      'sync_queue',
      where: 'processado = 0',
      orderBy: 'criado_em ASC',
      limit: 50, // Processa em lotes
    );

    if (registros.isEmpty) return;

    final commandsPorTabela = <String, List<SyncCommand>>{};
    for (final r in registros) {
      final cmd = SyncCommand.fromMap(r);
      commandsPorTabela.putIfAbsent(cmd.tabela, () => []).add(cmd);
    }

    // Processa na ordem de prioridade
    for (final tabela in _tabelasPrioridade) {
      final cmds = commandsPorTabela[tabela] ?? [];
      for (final cmd in cmds) {
        await _executarComando(db, cmd);
      }
    }

    _emitPendingCount(db);
  }

  Future<void> _executarComando(Database db, SyncCommand cmd) async {
    const maxTentativas = 3;

    try {
      switch (cmd.operacao) {
        case SyncOperacao.insert:
          await _supabase.from(cmd.tabela).upsert(cmd.payload);
          break;

        case SyncOperacao.update:
          // Resolve conflito: servidor ganha se timestamp maior
          final serverData = await _supabase
              .from(cmd.tabela)
              .select('atualizado_em')
              .eq('id', cmd.registroId)
              .maybeSingle();

          if (serverData != null) {
            final serverTs = DateTime.tryParse(serverData['atualizado_em'] ?? '');
            final localTs = DateTime.tryParse(cmd.payload['atualizado_em'] ?? '');
            if (serverTs != null && localTs != null && serverTs.isAfter(localTs)) {
              // Servidor mais recente: descarta local e baixa
              await _baixarRegistro(cmd.tabela, cmd.registroId);
              await _marcarProcessado(db, cmd.id);
              return;
            }
          }
          await _supabase.from(cmd.tabela).update(cmd.payload).eq('id', cmd.registroId);
          break;

        case SyncOperacao.delete:
          await _supabase.from(cmd.tabela).delete().eq('id', cmd.registroId);
          break;
      }

      // Marca como processado
      await _marcarProcessado(db, cmd.id);

      // Atualiza status_sync no registro local
      await db.update(
        cmd.tabela,
        {'status_sync': 'SINCRONIZADO'},
        where: 'id = ?',
        whereArgs: [cmd.registroId],
      );

    } catch (e) {
      final novasTentativas = cmd.tentativas + 1;

      if (novasTentativas >= maxTentativas) {
        // Marca como falha permanente (não tenta mais)
        await db.update(
          'sync_queue',
          {
            'tentativas': novasTentativas,
            'erro_mensagem': e.toString(),
            'processado': -1, // -1 = erro permanente
          },
          where: 'id = ?',
          whereArgs: [cmd.id],
        );
      } else {
        await db.update(
          'sync_queue',
          {
            'tentativas': novasTentativas,
            'erro_mensagem': e.toString(),
          },
          where: 'id = ?',
          whereArgs: [cmd.id],
        );
      }
    }
  }

  // ─────────────────────────────────────────────────────────
  // FASE 2: DOWNLOAD (Supabase → SQLite)
  // ─────────────────────────────────────────────────────────

  Future<void> _baixarAtualizacoes(String tabela) async {
    final db = await LocalDatabase.instance;

    // Busca o cursor (último timestamp sincronizado)
    final meta = await db.query(
      'sync_metadata',
      where: 'tabela = ?',
      whereArgs: [tabela],
    );
    final ultimoSync = meta.isNotEmpty ? meta.first['ultimo_sync'] as String? : null;

    try {
      // RLS garante que só vem dados do corretor logado
      // Delta sync: só busca o que mudou desde o último sync
      final dados = ultimoSync != null
          ? await _supabase.from(tabela).select().gte('atualizado_em', ultimoSync).limit(200)
          : await _supabase.from(tabela).select().limit(200);

      if (dados.isEmpty) return;

      await db.transaction((txn) async {
        for (final item in dados) {
          final Map<String, dynamic> row = Map.from(item as Map);
          row['status_sync'] = 'SINCRONIZADO';

          await txn.insert(
            tabela,
            _fitarParaLocal(tabela, row),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      });

      // Atualiza cursor para o timestamp mais recente recebido
      final novoTs = DateTime.now().toIso8601String();
      await db.insert(
        'sync_metadata',
        {'tabela': tabela, 'ultimo_sync': novoTs},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

    } catch (e) {
      debugPrint('[SyncManager] Erro ao baixar $tabela: $e');
    }
  }

  Future<void> _baixarRegistro(String tabela, String id) async {
    final db = await LocalDatabase.instance;
    final dado = await _supabase.from(tabela).select().eq('id', id).maybeSingle();
    if (dado != null) {
      final row = Map<String, dynamic>.from(dado);
      row['status_sync'] = 'SINCRONIZADO';
      await db.insert(
        tabela,
        _fitarParaLocal(tabela, row),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // ─────────────────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────────────────

  /// Filtra campos do servidor para apenas o que existe no schema local
  Map<String, dynamic> _fitarParaLocal(String tabela, Map<String, dynamic> dados) {
    // Campos que existem em todas as tabelas locais
    const camposBase = {'id', 'atualizado_em', 'criado_em', 'status_sync'};
    final camposPorTabela = {
      'clientes': {
        'corretor_id', 'tipo_pessoa', 'nome_razao_social', 'cpf_cnpj',
        'email', 'telefone_principal',
      },
      'apolices': {
        'numero_apolice', 'cliente_id', 'corretor_id', 'status',
        'data_inicio_vigencia', 'data_fim_vigencia',
        'premio_total', 'valor_comissao',
      },
      'propostas': {
        'numero_proposta', 'cliente_id', 'corretor_id',
        'status', 'premio_total', 'valor_comissao',
      },
      'crm_cards': {
        'corretor_id', 'cliente_id', 'status', 'titulo',
        'valor_estimado', 'posicao_coluna',
      },
      'parcelas': {
        'apolice_id', 'numero_parcela', 'valor_parcela',
        'data_vencimento', 'status',
      },
    };

    final camposPermitidos = camposBase.union(camposPorTabela[tabela] ?? {});
    return Map.fromEntries(
      dados.entries.where((e) => camposPermitidos.contains(e.key)),
    );
  }

  Future<void> _marcarProcessado(Database db, String cmdId) async {
    await db.update(
      'sync_queue',
      {'processado': 1},
      where: 'id = ?',
      whereArgs: [cmdId],
    );
  }

  Future<void> _emitPendingCount(Database db) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM sync_queue WHERE processado = 0',
    );
    final count = result.first['cnt'] as int? ?? 0;
    _pendingCountController.add(count);
  }

  // ─────────────────────────────────────────────────────────
  // CONSULTAS OFFLINE (para a UI)
  // ─────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> consultarLocal(
    String tabela, {
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
    int? limit,
  }) async {
    final db = await LocalDatabase.instance;
    return db.query(
      tabela,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
      limit: limit,
    );
  }

  // Status atual
  bool get isOnline => _isOnline;
  bool get isSyncing => _isSyncing;
}

// ─────────────────────────────────────────────────────────────
// REPOSITÓRIO GENÉRICO (exemplo de uso com clientes)
// ─────────────────────────────────────────────────────────────

class ClienteRepository {
  final SyncManager _sync = SyncManager();

  Future<List<Map<String, dynamic>>> listar(String corretorId) {
    return _sync.consultarLocal(
      'clientes',
      where: 'corretor_id = ?',
      whereArgs: [corretorId],
      orderBy: 'nome_razao_social ASC',
    );
  }

  Future<String> salvar(Map<String, dynamic> dados, {String? id}) {
    return _sync.salvarLocal(
      tabela: 'clientes',
      dados: dados,
      idExistente: id,
    );
  }

  Future<void> deletar(String id) {
    return _sync.deletarLocal(tabela: 'clientes', id: id);
  }
}

// ─────────────────────────────────────────────────────────────
// WIDGET DE STATUS (para uso na AppBar)
// ─────────────────────────────────────────────────────────────
//
// Uso:
//   AppBar(actions: [SyncStatusWidget()])
//
// class SyncStatusWidget extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final sync = SyncManager();
//     return Row(
//       children: [
//         StreamBuilder<int>(
//           stream: sync.pendingCountStream,
//           builder: (ctx, snap) {
//             final n = snap.data ?? 0;
//             if (n == 0) return const SizedBox();
//             return Badge(label: Text('$n'), child: Icon(Icons.sync));
//           },
//         ),
//         StreamBuilder<SyncStatus>(
//           stream: sync.statusStream,
//           builder: (ctx, snap) {
//             return switch (snap.data) {
//               SyncStatus.sincronizando => const CircularProgressIndicator(),
//               SyncStatus.erro         => const Icon(Icons.cloud_off, color: Colors.red),
//               SyncStatus.sincronizado => const Icon(Icons.cloud_done, color: Colors.green),
//               _                       => const Icon(Icons.cloud_queue, color: Colors.amber),
//             };
//           },
//         ),
//       ],
//     );
//   }
// }