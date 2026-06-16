import 'package:flutter/material.dart';
import '../service/service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers para capturar o texto dos inputs
  final _usuarioCtrl = TextEditingController();
  final _senhaCtrl = TextEditingController();
  
  // Estados de controle da tela
  bool _isLogin = true; 
  bool _loading = false;
  bool _ocultarSenha = true; // Controla o "olhinho" da senha

  @override
  void dispose() {
    _usuarioCtrl.dispose();
    _senhaCtrl.dispose();
    super.dispose();
  }

  // Lógica principal de autenticação
  Future<void> _processarAutenticacao() async {
    // 1. Valida os validadores do Form
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    final dbHelper = DatabaseHelper();
    
    // Remove espaços em branco acidentais nas pontas do texto
    final usuarioDigitado = _usuarioCtrl.text.trim();
    final senhaDigitada = _senhaCtrl.text.trim();

    try {
      if (_isLogin) {
        // --- FLUXO DE LOGIN ---
        final sucessoLogin = await dbHelper.loginUsuario(usuarioDigitado, senhaDigitada);
        
        if (sucessoLogin) {
          _irParaHome();
        } else {
          _exibirAlerta('Usuário ou senha incorretos.', Colors.redAccent);
        }
      } else {
        // --- FLUXO DE CADASTRO ---
        final usuarioJaExiste = await dbHelper.usuarioExiste(usuarioDigitado);
        
        if (usuarioJaExiste) {
          _exibirAlerta('Este nome de usuário já está sendo usado.', Colors.amber[900]!);
        } else {
          await dbHelper.inserirUsuario(usuarioDigitado, senhaDigitada);
          _exibirAlerta('Conta criada com sucesso!', Colors.green);
          _irParaHome();
        }
      }
    } catch (e) {
      //preferi print 
      // Log de erro protegido para o desenvolvedor no console
      debugPrint('====================================================');
      print('⚠️ ERRO CRÍTICO NO BANCO DE DADOS SQFLITE: $e');
      debugPrint('====================================================');
      _exibirAlerta('Erro interno ao conectar com o banco de dados.', Colors.redAccent);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Encapsula a navegação segura
  void _irParaHome() {
    if (mounted) {
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  // SnackBar customizada para feedbacks
  void _exibirAlerta(String mensagem, Color corFundo) {
    ScaffoldMessenger.of(context).clearSnackBars(); // Limpa alertas anteriores para não empilhar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          mensagem, 
          style: const TextStyle(fontWeight: FontWeight.w500),
        ), 
        backgroundColor: corFundo,
        behavior: SnackBarBehavior.floating, // Deixa a barra flutuante (mais moderna)
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 16.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Ícone animado implicitamente pela troca de estado
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      _isLogin ? Icons.lock_person_rounded : Icons.person_add_alt_1_rounded,
                      key: ValueKey<bool>(_isLogin),
                      size: 95,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isLogin ? 'Coleções Nerd' : 'Criar Nova Conta',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isLogin ? 'Faça login para gerenciar seus itens' : 'Preencha os dados abaixo para começar',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 36),
                  
                  // Campo de Input: Usuário
                  TextFormField(
                    controller: _usuarioCtrl,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next, // Pula para o input de senha ao clicar em "Avançar"
                    decoration: InputDecoration(
                      labelText: 'Usuário',
                      hintText: 'Digite seu nickname',
                      prefixIcon: const Icon(Icons.person_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'O campo usuário é obrigatório';
                      }
                      if (value.trim().length < 3) {
                        return 'O usuário deve ter pelo menos 3 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  
                  // Campo de Input: Senha
                  TextFormField(
                    controller: _senhaCtrl,
                    obscureText: _ocultarSenha,
                    textInputAction: TextInputAction.done, // Executa a ação ao finalizar o teclado
                    onFieldSubmitted: (_) => _processarAutenticacao(), // Envia o form se clicar no "Ok" do teclado
                    decoration: InputDecoration(
                      labelText: 'Senha',
                      hintText: 'Digite sua senha',
                      prefixIcon: const Icon(Icons.lock_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(_ocultarSenha ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                        onPressed: () => setState(() => _ocultarSenha = !_ocultarSenha),
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'O campo senha é obrigatório';
                      }
                      if (value.trim().length < 4) {
                        return 'A senha deve conter ao menos 4 dígitos';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),
                  
                  // Botão de Ação Principal (Entrar / Cadastrar)
                  FilledButton(
                    onPressed: _loading ? null : _processarAutenticacao,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _loading 
                        ? const SizedBox(
                            height: 22, 
                            width: 22, 
                            child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                          ) 
                        : Text(
                            _isLogin ? 'Entrar' : 'Cadastrar e Entrar',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Link para Alternar entre Login e Cadastro
                  TextButton(
                    onPressed: _loading ? null : () {
                      setState(() {
                        _isLogin = !_isLogin;
                        _usuarioCtrl.clear();
                        _senhaCtrl.clear();
                      });
                    },
                    child: Text(
                      _isLogin 
                          ? 'Não tem uma conta? Cadastre-se aqui' 
                          : 'Já possui uma conta? Faça Login',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}