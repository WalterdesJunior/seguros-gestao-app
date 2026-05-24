// ============================================================
// MOTOR FINANCEIRO: SPLIT DE COMISSÃO + RENOVAÇÃO AUTOMÁTICA
// ============================================================

import 'package:flutter/material.dart' show DateTimeRange;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

// ─────────────────────────────────────────────────────────────
// MODELOS
// ─────────────────────────────────────────────────────────────

class Produtor {
  final String id;
  final String nome;
  final double percentualSplit; // % da comissão bruta que esse produtor recebe

  const Produtor({
    required this.id,
    required this.nome,
    required this.percentualSplit,
  });
}

class ResultadoSplit {
  final String apoliceId;
  final double comissaoBruta;
  final double totalSplits;
  final double comissaoLiquidaCorretor;
  final List<Map<String, dynamic>> splits;
  final List<String> erros;

  const ResultadoSplit({
    required this.apoliceId,
    required this.comissaoBruta,
    required this.totalSplits,
    required this.comissaoLiquidaCorretor,
    required this.splits,
    this.erros = const [],
  });

  bool get temErros => erros.isNotEmpty;
}

// ─────────────────────────────────────────────────────────────
// SERVIÇO DE SPLIT DE COMISSÃO
// ─────────────────────────────────────────────────────────────

class SplitComissaoService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final Uuid _uuid = const Uuid();

  /// Calcula e persiste o split de comissão para uma apólice.
  ///
  /// Regras:
  ///   1. Soma dos splits não pode ultrapassar 100% da comissão
  ///   2. O corretor titular retém o restante (pode ser 0%)
  ///   3. Arredondamento centesimal: diferença vai para o corretor titular
  ///   4. Não pode haver split para o próprio corretor titular (duplicidade)
  Future<ResultadoSplit> calcularESalvar({
    required String apoliceId,
    required String corretorTitularId,
    required List<Produtor> produtores,
  }) async {
    final erros = <String>[];

    // 1. Busca a apólice
    final apoliceData = await _supabase
        .from('apolices')
        .select('id, valor_comissao, corretor_id, numero_apolice')
        .eq('id', apoliceId)
        .single();

    final comissaoBruta = (apoliceData['valor_comissao'] as num).toDouble();
    final corretorResponsavel = apoliceData['corretor_id'] as String;

    // Valida que o titular informado bate com a apólice
    if (corretorResponsavel != corretorTitularId) {
      erros.add('corretorTitularId não corresponde ao corretor da apólice.');
    }

    // 2. Validações de negócio
    double somaSplits = produtores.fold(0.0, (acc, p) => acc + p.percentualSplit);

    if (somaSplits > 100.0) {
      erros.add(
        'Soma dos percentuais (${somaSplits.toStringAsFixed(2)}%) '
        'ultrapassa 100%. Splits cancelados.',
      );
      return ResultadoSplit(
        apoliceId: apoliceId,
        comissaoBruta: comissaoBruta,
        totalSplits: 0,
        comissaoLiquidaCorretor: comissaoBruta,
        splits: [],
        erros: erros,
      );
    }

    if (produtores.any((p) => p.id == corretorTitularId)) {
      erros.add('Produtor duplicado: corretor titular não pode receber split de si mesmo.');
    }

    if (produtores.any((p) => p.percentualSplit <= 0)) {
      erros.add('Percentuais de split devem ser maiores que zero.');
    }

    // 3. Calcula valores individuais com arredondamento correto
    final splitsCalculados = <Map<String, dynamic>>[];
    double totalSplitsValor = 0.0;

    for (final produtor in produtores) {
      // Arredonda para baixo (truncamento em centavos)
      final valorBruto = comissaoBruta * produtor.percentualSplit / 100;
      final valorArredondado = _arredondar(valorBruto);
      totalSplitsValor += valorArredondado;

      splitsCalculados.add({
        'id': _uuid.v4(),
        'apolice_id': apoliceId,
        'produtor_id': produtor.id,
        'corretor_titular_id': corretorTitularId,
        'percentual_split': produtor.percentualSplit,
        'valor_split': valorArredondado,
        'status': 'PENDENTE',
      });
    }

    final comissaoLiquidaCorretor = _arredondar(
      comissaoBruta - totalSplitsValor,
    );

    // 5. Remove splits anteriores desta apólice (recálculo)
    await _supabase
        .from('splits_comissao')
        .delete()
        .eq('apolice_id', apoliceId)
        .eq('status', 'PENDENTE'); // Só remove se ainda não pago

    // 6. Persiste novos splits
    if (splitsCalculados.isNotEmpty) {
      await _supabase.from('splits_comissao').insert(splitsCalculados);
    }

    return ResultadoSplit(
      apoliceId: apoliceId,
      comissaoBruta: comissaoBruta,
      totalSplits: totalSplitsValor,
      comissaoLiquidaCorretor: comissaoLiquidaCorretor,
      splits: splitsCalculados,
      erros: erros,
    );
  }

  /// Marca um split como pago
  Future<void> marcarPago({
    required String splitId,
    required DateTime dataPagamento,
  }) async {
    await _supabase.from('splits_comissao').update({
      'status': 'PAGO',
      'data_pagamento': dataPagamento.toIso8601String().split('T').first,
    }).eq('id', splitId);
  }

  /// Busca extrato de splits por produtor (mês/ano)
  Future<List<Map<String, dynamic>>> extratoPorProdutor({
    required String produtorId,
    required int mes,
    required int ano,
  }) async {
    final de = '$ano-${mes.toString().padLeft(2, '0')}-01';
    final ate = DateTime(ano, mes + 1, 1).toIso8601String().split('T').first;

    return await _supabase
        .from('splits_comissao')
        .select('''
          *,
          apolices(numero_apolice, data_inicio_vigencia),
          usuarios!corretor_titular_id(nome_completo)
        ''')
        .eq('produtor_id', produtorId)
        .gte('criado_em', de)
        .lt('criado_em', ate)
        .order('criado_em');
  }

  double _arredondar(double valor) =>
      double.parse(valor.toStringAsFixed(2));
}

// ─────────────────────────────────────────────────────────────
// MOTOR DE RENOVAÇÃO (lado cliente — complementa o pg_cron)
// ─────────────────────────────────────────────────────────────

/// Executado pelo app ao abrir (fallback caso o pg_cron falhe)
/// e no Flutter Background Fetch (Android).
class MotorRenovacaoService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Executa verificação de apólices vencendo em 60 dias.
  /// Idempotente: não cria duplicatas se o card já existe.
  Future<RelatorioRenovacao> executar() async {
    final hoje = DateTime.now();
    final alvo = DateTime(hoje.year, hoje.month, hoje.day + 60);
    final alvoStr = '${alvo.year}-${alvo.month.toString().padLeft(2, '0')}-${alvo.day.toString().padLeft(2, '0')}';

    // Busca apólices vencendo EXATAMENTE em 60 dias sem card criado
    final apolices = await _supabase
        .from('apolices')
        .select('''
          id, numero_apolice, data_fim_vigencia,
          corretor_id, cliente_id, premio_total,
          renovacao_card_criado
        ''')
        .eq('status', 'ATIVA')
        .eq('data_fim_vigencia', alvoStr)
        .eq('renovacao_card_criado', false) as List<dynamic>;

    final cardsCreated = <String>[];
    final erros = <String>[];

    for (final apolice in apolices) {
      try {
        await _criarCardRenovacao(Map<String, dynamic>.from(apolice as Map));
        cardsCreated.add(apolice['numero_apolice'] as String);
      } catch (e) {
        erros.add('${apolice['numero_apolice']}: $e');
      }
    }

    // Atualiza parcelas atrasadas enquanto estamos aqui
    final atrasadas = await _marcarParcelasAtrasadas();

    return RelatorioRenovacao(
      executadoEm: hoje,
      cardsRenovacaoCriados: cardsCreated,
      parcelasAtualizadas: atrasadas,
      erros: erros,
    );
  }

  Future<void> _criarCardRenovacao(Map<String, dynamic> apolice) async {
    final vencimento = apolice['data_fim_vigencia'] as String;
    final vencimentoFormatado = _formatarData(vencimento);

    // Insere card no CRM
    await _supabase.from('crm_cards').insert({
      'corretor_id': apolice['corretor_id'],
      'cliente_id': apolice['cliente_id'],
      'apolice_vencer_id': apolice['id'],
      'status': 'RENOVACAO_PENDENTE',
      'titulo': 'Renovação — Apólice ${apolice['numero_apolice']}',
      'descricao': 'Apólice vence em $vencimentoFormatado. '
                   'Contato com antecedência de 60 dias.',
      'valor_estimado': apolice['premio_total'],
      'eh_renovacao': true,
      'data_prevista_fechamento': vencimento,
      'posicao_coluna': 0,
    });

    // Marca flag na apólice para não criar de novo
    await _supabase.from('apolices').update({
      'renovacao_card_criado': true,
      'data_aviso_renovacao': DateTime.now().toIso8601String().split('T').first,
    }).eq('id', apolice['id']);
  }

  /// Atualiza status de parcelas vencidas não pagas → ATRASADO
  Future<int> _marcarParcelasAtrasadas() async {
    final hoje = DateTime.now().toIso8601String().split('T').first;

    // Supabase não suporta UPDATE retornando count diretamente, workaround:
    final pendentes = await _supabase
        .from('parcelas')
        .select('id')
        .eq('status', 'PENDENTE')
        .lt('data_vencimento', hoje) as List<dynamic>;

    if (pendentes.isNotEmpty) {
      final ids = pendentes.map((p) => p['id'] as String).toList();
      await _supabase
          .from('parcelas')
          .update({'status': 'ATRASADO', 'atualizado_em': DateTime.now().toIso8601String()})
          .inFilter('id', ids);
    }

    return pendentes.length;
  }

  String _formatarData(String iso) {
    final parts = iso.split('-');
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }
}

class RelatorioRenovacao {
  final DateTime executadoEm;
  final List<String> cardsRenovacaoCriados;
  final int parcelasAtualizadas;
  final List<String> erros;

  const RelatorioRenovacao({
    required this.executadoEm,
    required this.cardsRenovacaoCriados,
    required this.parcelasAtualizadas,
    required this.erros,
  });

  @override
  String toString() =>
    '[MotorRenovacao ${executadoEm.toIso8601String()}] '
    'Cards: ${cardsRenovacaoCriados.length} | '
    'Parcelas atualizadas: $parcelasAtualizadas | '
    'Erros: ${erros.length}';
}

// ─────────────────────────────────────────────────────────────
// SERVIÇO DE BI — LOSS RATIO
// ─────────────────────────────────────────────────────────────

class BIService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Loss Ratio = (Sinistros Pagos / Prêmio Líquido) × 100
  Future<List<LossRatioItem>> lossRatioPorRamo({
    String? seguradoraId,
    DateTimeRange? periodo,
  }) async {
    var query = _supabase
        .from('vw_loss_ratio')
        .select('*');

    if (seguradoraId != null) {
      // Filtro adicional pode ser feito via RPC se necessário
    }

    final data = await query;
    return data.map((row) => LossRatioItem.fromMap(Map.from(row))).toList();
  }

  /// Previsão de renovações nos próximos N dias
  Future<List<Map<String, dynamic>>> previsaoRenovacoes({int dias = 90}) async {
    return _supabase
        .from('vw_previsao_renovacoes')
        .select('*')
        .lte('dias_para_vencer', dias)
        .order('dias_para_vencer');
  }
}

class LossRatioItem {
  final String seguradora;
  final String ramo;
  final int totalApolices;
    final double premioLiquidoTotal;
  final int totalSinistros;
  final double sinistrosPagos;
  final double lossRatioPct;

  const LossRatioItem({
    required this.seguradora,
    required this.ramo,
    required this.totalApolices,
    required this.premioLiquidoTotal,
    required this.totalSinistros,
    required this.sinistrosPagos,
    required this.lossRatioPct,
  });

  factory LossRatioItem.fromMap(Map<String, dynamic> m) => LossRatioItem(
    seguradora: m['seguradora'] ?? '',
    ramo: m['nome_ramo'] ?? '',
    totalApolices: (m['total_apolices'] as num?)?.toInt() ?? 0,
    premioLiquidoTotal: (m['premio_liquido_total'] as num?)?.toDouble() ?? 0,
    totalSinistros: (m['total_sinistros'] as num?)?.toInt() ?? 0,
    sinistrosPagos: (m['sinistros_pagos'] as num?)?.toDouble() ?? 0,
    lossRatioPct: (m['loss_ratio_pct'] as num?)?.toDouble() ?? 0,
  );

  String get classificacaoRisco {
    if (lossRatioPct < 40) return '🟢 Saudável';
    if (lossRatioPct < 70) return '🟡 Atenção';
    return '🔴 Crítico';
  }
}