import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();

  bool _loading = false;
  bool _senhaVisivel = false;
  bool _confirmarSenhaVisivel = false;
  bool _aceitouTermos = false;
  String? _erro;
  int _etapa = 0;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _nomeController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }

  double get _forcaSenha {
    final s = _senhaController.text;
    if (s.isEmpty) return 0;
    double forca = 0;
    if (s.length >= 6) forca += 0.25;
    if (s.length >= 10) forca += 0.25;
    if (s.contains(RegExp(r'[A-Z]'))) forca += 0.25;
    if (s.contains(RegExp(r'[0-9!@#\$%^&*]'))) forca += 0.25;
    return forca;
  }

  Color get _corForca {
    final f = _forcaSenha;
    if (f <= 0.25) return const Color(0xFFE24B4A);
    if (f <= 0.5) return const Color(0xFFEF9F27);
    if (f <= 0.75) return const Color(0xFF378ADD);
    return const Color(0xFF1D9E75);
  }

  String get _textoForca {
    final f = _forcaSenha;
    if (f <= 0.25) return 'Fraca';
    if (f <= 0.5) return 'Razoável';
    if (f <= 0.75) return 'Boa';
    return 'Forte';
  }

  Future<void> _cadastrar() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_aceitouTermos) {
      setState(() => _erro = 'Aceite os termos para continuar.');
      return;
    }

    setState(() {
      _loading = true;
      _erro = null;
    });

    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _senhaController.text,
        data: {'nome_completo': _nomeController.text.trim()},
      );

      if (response.user != null) {
        setState(() => _etapa = 1);
        _animController.reset();
        _animController.forward();
      }
    } on AuthException catch (e) {
      setState(() => _erro = _traduzirErro(e.message));
    } catch (e) {
      setState(() => _erro = 'Erro inesperado. Tente novamente.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _traduzirErro(String msg) {
    if (msg.contains('already registered')) return 'Este e-mail já está cadastrado.';
    if (msg.contains('Password should be')) return 'A senha deve ter no mínimo 6 caracteres.';
    if (msg.contains('invalid email')) return 'E-mail inválido.';
    return 'Erro ao criar conta. Tente novamente.';
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F3EF),
      body: Row(
        children: [
          if (isWide) _buildPainelEsquerdo(),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: _etapa == 0 ? _buildFormulario() : _buildSucesso(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPainelEsquerdo() {
    return Container(
      width: 480,
      decoration: const BoxDecoration(color: Color(0xFF0F1C2E)),
      padding: const EdgeInsets.all(48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF1D9E75),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.shield_outlined, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              const Text(
                'CorretorPro',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Spacer(),
          const Text(
            'Comece agora\nsem complicação.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w700,
              height: 1.2,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Crie sua conta em menos de 1 minuto e tenha controle total da sua corretora.',
            style: TextStyle(color: Color(0xFF8A9BB0), fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 40),
          _buildBeneficio(Icons.check_circle_outline, 'Gratuito para começar',
              'Sem cartão de crédito necessário.'),
          const SizedBox(height: 20),
          _buildBeneficio(
              Icons.sync_outlined, 'Funciona offline', 'Seus dados sempre disponíveis.'),
          const SizedBox(height: 20),
          _buildBeneficio(Icons.security_outlined, 'Segurança LGPD',
              'Dados criptografados e protegidos.'),
          const Spacer(),
          const Text(
            '© 2025 CorretorPro • LGPD Compliance',
            style: TextStyle(color: Color(0xFF4A5568), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildBeneficio(IconData icon, String titulo, String sub) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0x261D9E75),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF1D9E75), size: 18),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo,
                style: const TextStyle(
                    color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
            Text(sub,
                style: const TextStyle(color: Color(0xFF8A9BB0), fontSize: 12)),
          ],
        ),
      ],
    );
  }

  Widget _buildFormulario() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (MediaQuery.of(context).size.width <= 800) ...[
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F1C2E),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.shield_outlined, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                const Text('CorretorPro',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F1C2E))),
              ],
            ),
            const SizedBox(height: 32),
          ],

          const Text(
            'Criar sua conta',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F1C2E),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Preencha os dados abaixo para começar.',
            style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
          ),

          const SizedBox(height: 32),

          _buildLabel('Nome completo'),
          const SizedBox(height: 6),
          TextFormField(
            controller: _nomeController,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration(hint: 'João da Silva', icon: Icons.person_outline_rounded),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Informe seu nome';
              if (v.trim().split(' ').length < 2) return 'Informe nome e sobrenome';
              return null;
            },
          ),

          const SizedBox(height: 18),

          _buildLabel('E-mail'),
          const SizedBox(height: 6),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _inputDecoration(
                hint: 'corretor@empresa.com.br', icon: Icons.mail_outline_rounded),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Informe o e-mail';
              if (!v.contains('@') || !v.contains('.')) return 'E-mail inválido';
              return null;
            },
          ),

          const SizedBox(height: 18),

          _buildLabel('Senha'),
          const SizedBox(height: 6),
          TextFormField(
            controller: _senhaController,
            obscureText: !_senhaVisivel,
            onChanged: (_) => setState(() {}),
            decoration: _inputDecoration(
              hint: 'Mínimo 6 caracteres',
              icon: Icons.lock_outline_rounded,
              sufixo: IconButton(
                icon: Icon(
                  _senhaVisivel ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: const Color(0xFF9CA3AF),
                  size: 20,
                ),
                onPressed: () => setState(() => _senhaVisivel = !_senhaVisivel),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Informe a senha';
              if (v.length < 6) return 'Mínimo 6 caracteres';
              return null;
            },
          ),

          if (_senhaController.text.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _forcaSenha,
                      backgroundColor: const Color(0xFFE5E7EB),
                      valueColor: AlwaysStoppedAnimation(_corForca),
                      minHeight: 4,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _textoForca,
                  style: TextStyle(
                      fontSize: 11, color: _corForca, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],

          const SizedBox(height: 18),

          _buildLabel('Confirmar senha'),
          const SizedBox(height: 6),
          TextFormField(
            controller: _confirmarSenhaController,
            obscureText: !_confirmarSenhaVisivel,
            decoration: _inputDecoration(
              hint: 'Repita a senha',
              icon: Icons.lock_outline_rounded,
              sufixo: IconButton(
                icon: Icon(
                  _confirmarSenhaVisivel
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: const Color(0xFF9CA3AF),
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _confirmarSenhaVisivel = !_confirmarSenhaVisivel),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Confirme a senha';
              if (v != _senhaController.text) return 'As senhas não coincidem';
              return null;
            },
          ),

          const SizedBox(height: 20),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: Checkbox(
                  value: _aceitouTermos,
                  onChanged: (v) => setState(() => _aceitouTermos = v ?? false),
                  activeColor: const Color(0xFF1D9E75),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  side: const BorderSide(color: Color(0xFFD1D5DB)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                    children: [
                      TextSpan(text: 'Li e aceito os '),
                      TextSpan(
                        text: 'Termos de Uso',
                        style: TextStyle(
                            color: Color(0xFF1D9E75), fontWeight: FontWeight.w600),
                      ),
                      TextSpan(text: ' e a '),
                      TextSpan(
                        text: 'Política de Privacidade',
                        style: TextStyle(
                            color: Color(0xFF1D9E75), fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          if (_erro != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFCEBEB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFF09595)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Color(0xFFE24B4A), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_erro!,
                        style: const TextStyle(color: Color(0xFFA32D2D), fontSize: 13)),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _loading ? null : _cadastrar,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D9E75),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF6B7280),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: _loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Criar conta',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Já tem uma conta? ',
                  style: TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const Text(
                  'Entrar',
                  style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF1D9E75),
                      fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSucesso() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: const BoxDecoration(
            color: Color(0x1A1D9E75),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_circle_outline,
              color: Color(0xFF1D9E75), size: 44),
        ),
        const SizedBox(height: 24),
        const Text(
          'Conta criada!',
          style: TextStyle(
              fontSize: 28, fontWeight: FontWeight.w700, color: Color(0xFF0F1C2E)),
        ),
        const SizedBox(height: 12),
        const Text(
          'Enviamos um e-mail de confirmação.\nVerifique sua caixa de entrada para ativar sua conta.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: Color(0xFF6B7280), height: 1.6),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F1C2E),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Ir para o login',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String texto) {
    return Text(
      texto,
      style: const TextStyle(
          fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? sufixo,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFD1D5DB), fontSize: 14),
      prefixIcon: Icon(icon, color: const Color(0xFF9CA3AF), size: 20),
      suffixIcon: sufixo,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF1D9E75), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE24B4A)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE24B4A), width: 1.5),
      ),
    );
  }
}
