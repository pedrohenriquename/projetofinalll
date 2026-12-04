// Integrantes do Grupo:
// 1. Pedro Henrique - RA: 2025103003
// 2.Lucas Pereira - RA: 2025117247
// 3. Joao Victor - RA: 2025118184


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MascaraInputFormatter extends TextInputFormatter {
  final String mascara;
  final String? mascaraAlternativa;
  final bool telefone;

  MascaraInputFormatter(
    this.mascara, {
    this.mascaraAlternativa,
    this.telefone = false,
  });

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final numeros = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    final mascaraAtual = telefone && numeros.length > 10
        ? (mascaraAlternativa ?? mascara)
        : mascara;

    final limite = '#'.allMatches(mascaraAtual).length;
    final dados = numeros.length > limite
        ? numeros.substring(0, limite)
        : numeros;

    final resultado = StringBuffer();
    var indice = 0;

    for (var i = 0; i < mascaraAtual.length; i++) {
      final caractere = mascaraAtual[i];

      if (caractere == '#') {
        if (indice >= dados.length) break;
        resultado.write(dados[indice]);
        indice++;
      } else {
        if (indice >= dados.length) break;
        resultado.write(caractere);
      }
    }

    final texto = resultado.toString();

    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}

void main() {
  runApp(const PontoPro());
}

class PontoPro extends StatelessWidget {
  const PontoPro({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PONTO FMU',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFDC2626),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F6FA),
      ),
      home: const LoginPage(),
    );
  }
}

class Funcionario {
  String nome, cpf, nascimento, telefone, email;
  String cargo, departamento, admissao, senha;
  bool ativo;

  Funcionario({
    required this.nome,
    required this.cpf,
    required this.nascimento,
    required this.telefone,
    required this.email,
    required this.cargo,
    required this.departamento,
    required this.admissao,
    required this.senha,
    this.ativo = true,
  });
}

class Registro {
  final String tipo;
  final DateTime horario;

  Registro(this.tipo, this.horario);
}

class Dados {
  static final List<Funcionario> funcionarios = [
    Funcionario(
      nome: 'Pedro Henrique',
      cpf: '12345678910',
      nascimento: '',
      telefone: '',
      email: '',
      cargo: 'Funcionário',
      departamento: 'Administrativo',
      admissao: '',
      senha: '1234',
    ),
  ];

  static final Map<String, List<Registro>> registros = {};

  static List<Registro> doFuncionario(String cpf) {
    return registros.putIfAbsent(cpf, () => []);
  }
}

const etapas = [
  'Entrada',
  'Saída para almoço',
  'Retorno do almoço',
  'Saída',
];

String formatarData(DateTime data) {
  String d(int n) => n.toString().padLeft(2, '0');
  return '${d(data.day)}/${d(data.month)}/${data.year}';
}

String formatarHora(DateTime data) {
  String d(int n) => n.toString().padLeft(2, '0');
  return '${d(data.hour)}:${d(data.minute)}:${d(data.second)}';
}

String limparCpf(String cpf) {
  return cpf.replaceAll(RegExp(r'[^0-9]'), '');
}

// LOGIN

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final cpf = TextEditingController();
  final senha = TextEditingController();

  void entrar() {
    final documento = limparCpf(cpf.text);

    Funcionario? funcionario;

    for (final f in Dados.funcionarios) {
      if (f.cpf == documento) {
        funcionario = f;
        break;
      }
    }

    if (funcionario != null &&
        funcionario.senha == senha.text &&
        funcionario.ativo) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomePage(funcionario: funcionario!),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CPF ou senha incorretos.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    cpf.dispose();
    senha.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.06),
                  blurRadius: 25,
                ),
              ],
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 38,
                  backgroundColor: Color(0xFFE8F0FF),
                  child: Icon(
                    Icons.access_time_filled,
                    size: 42,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'PONTO FMU',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const Text(
                  'Sistema de controle de jornada',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 35),
                TextField(
                  controller: cpf,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    MascaraInputFormatter('###.###.###-##'),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'CPF',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: senha,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Senha',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: entrar,
                    child: const Text('ACESSAR SISTEMA'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// SISTEMA PRINCIPAL

class HomePage extends StatefulWidget {
  final Funcionario funcionario;

  const HomePage({super.key, required this.funcionario});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int pagina = 0;
  bool verificando = false;
  bool localConfirmado = false;

  final endereco = 'Av. da Liberdade, 749';

  List<Registro> get registros =>
      Dados.doFuncionario(widget.funcionario.cpf);

  int get proximo {
    final hoje = DateTime.now();

    return registros.where((r) =>
      r.horario.year == hoje.year &&
      r.horario.month == hoje.month &&
      r.horario.day == hoje.day
    ).length;
  }

  String get proximoPonto {
    if (proximo >= 4) return 'Jornada concluída';
    return etapas[proximo];
  }

  void iniciarVerificacao() async {
    if (proximo >= 4) return;

    setState(() {
      verificando = true;
      localConfirmado = false;
    });

    await Future.delayed(const Duration(seconds: 4));

    if (!mounted) return;

    setState(() {
      verificando = false;
      localConfirmado = true;
    });
  }

  void confirmarPonto() {
    if (!localConfirmado || proximo >= 4) return;

    setState(() {
      registros.add(
        Registro(
          etapas[proximo],
          DateTime.now(),
        ),
      );

      localConfirmado = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ponto registrado com sucesso!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget estatistica(
    String titulo,
    String valor,
    IconData icone,
    Color cor,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: cor, size: 27),
          const SizedBox(height: 14),
          Text(
            valor,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            titulo,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget titulo(String texto, String subtitulo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          texto,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitulo,
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }  Widget dashboard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titulo('Dashboard', 'Resumo do controle de jornada.'),
        const SizedBox(height: 25),
        LayoutBuilder(
          builder: (context, constraints) {
            return GridView.count(
              crossAxisCount: constraints.maxWidth > 650 ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                estatistica(
                  'Funcionários',
                  '${Dados.funcionarios.where((f) => f.ativo).length}',
                  Icons.people,
                  Colors.red,
                ),
                estatistica(
                  'Pontos hoje',
                  '$proximo/4',
                  Icons.fingerprint,
                  Colors.green,
                ),
                estatistica(
                  'Pendentes',
                  '${4 - proximo}',
                  Icons.schedule,
                  Colors.orange,
                ),
                estatistica(
                  'Status',
                  proximo == 4 ? 'Finalizado' : 'Ativo',
                  Icons.check_circle,
                  Colors.purple,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 25),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: const Color(0xFFB91C1C),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'FUNCIONÁRIO CONECTADO',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              Text(
                widget.funcionario.nome,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                widget.funcionario.cargo,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 15),
              const Text(
                'Próximo registro:',
                style: TextStyle(color: Colors.white70),
              ),
              Text(
                proximoPonto,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        titulo('Últimos registros', 'Atividades recentes.'),
        const SizedBox(height: 12),
        if (registros.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Nenhum registro realizado.'),
            ),
          ),
        ...registros.reversed.take(5).map(
          (r) => Card(
            child: ListTile(
              leading: const Icon(
                Icons.check_circle,
                color: Colors.green,
              ),
              title: Text(r.tipo),
              subtitle: Text(formatarData(r.horario)),
              trailing: Text(formatarHora(r.horario)),
            ),
          ),
        ),
      ],
    );
  }

  Widget painelPonto() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titulo('Bater ponto', 'Registro de jornada de trabalho.'),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.access_time_filled,
                size: 50,
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              Text(
                formatarHora(DateTime.now()),
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                formatarData(DateTime.now()),
                style: const TextStyle(color: Colors.grey),
              ),
              const Divider(height: 35),
              const Text(
                'PRÓXIMO REGISTRO',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Text(
                proximoPonto,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              if (proximo < 4 && !localConfirmado)
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: verificando
                        ? null
                        : iniciarVerificacao,
                    icon: const Icon(Icons.location_on),
                    label: Text(
                      verificando
                          ? 'Verificando endereço...'
                          : 'BATER PONTO',
                    ),
                  ),
                ),
              if (verificando) ...[
                const SizedBox(height: 25),
                const CircularProgressIndicator(),
                const SizedBox(height: 15),
                const Text(
                  'Verificando localização...',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Aguarde enquanto confirmamos o endereço.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
              if (localConfirmado) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        size: 55,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'LOCALIZAÇÃO CONFIRMADA!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Endereço autorizado:',
                        style: TextStyle(color: Colors.grey),
                      ),
                      Text(
                        endereco,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: confirmarPonto,
                          icon: const Icon(Icons.check),
                          label: const Text(
                            'CONFIRMAR E REGISTRAR PONTO',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (proximo >= 4)
                const Padding(
                  padding: EdgeInsets.all(15),
                  child: Text(
                    'Jornada concluída! Todos os registros foram realizados.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        titulo('Etapas da jornada', 'Acompanhamento dos registros.'),
        const SizedBox(height: 12),
        ...List.generate(4, (i) {
          final feito = proximo > i;

          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    feito ? Colors.green.shade100 : Colors.grey.shade200,
                child: Icon(
                  feito ? Icons.check : Icons.schedule,
                  color: feito ? Colors.green : Colors.grey,
                ),
              ),
              title: Text(etapas[i]),
              trailing: Text(
                feito
                    ? formatarHora(registros[i].horario)
                    : 'Pendente',
              ),
            ),
          );
        }),
      ],
    );
  }

  // CADASTRO DE FUNCIONÁRIOS

  Widget painelFuncionarios() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titulo('Funcionários', 'Gerencie os colaboradores.'),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: cadastrarFuncionario,
            icon: const Icon(Icons.person_add),
            label: const Text('ADICIONAR FUNCIONÁRIO'),
          ),
        ),
        const SizedBox(height: 20),
        ...Dados.funcionarios.map((f) {
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(15),
              leading: CircleAvatar(
                child: Text(
                  f.nome.isEmpty ? '?' : f.nome[0].toUpperCase(),
                ),
              ),
              title: Text(
                f.nome,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${f.cpf}\n${f.cargo} • ${f.departamento}',
              ),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(
                onSelected: (acao) {
                  setState(() {
                    if (acao == 'status') {
                      f.ativo = !f.ativo;
                    } else if (acao == 'editar') {
                      editarFuncionario(f);
                    }
                  });
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'editar',
                    child: Text('Editar'),
                  ),
                  PopupMenuItem(
                    value: 'status',
                    child: Text(
                      f.ativo ? 'Desativar' : 'Ativar',
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }  void cadastrarFuncionario() {
    final nome = TextEditingController();
    final cpf = TextEditingController();
    final nascimento = TextEditingController();
    final telefone = TextEditingController();
    final email = TextEditingController();
    final cargo = TextEditingController();
    final departamento = TextEditingController();
    final admissao = TextEditingController();
    final senha = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Novo funcionário'),
        content: SizedBox(
          width: 450,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                campo(nome, 'Nome completo'),
                campo(
                  cpf,
                  'CPF',
                  tipoTeclado: TextInputType.number,
                  formatadores: [
                    MascaraInputFormatter('###.###.###-##'),
                  ],
                ),
                campo(
                  nascimento,
                  'Data de nascimento',
                  tipoTeclado: TextInputType.number,
                  formatadores: [
                    MascaraInputFormatter('##/##/####'),
                  ],
                ),
                campo(
                  telefone,
                  'Telefone',
                  tipoTeclado: TextInputType.phone,
                  formatadores: [
                    MascaraInputFormatter(
                      '(##) ####-####',
                      mascaraAlternativa: '(##) #####-####',
                      telefone: true,
                    ),
                  ],
                ),
                campo(email, 'E-mail'),
                campo(cargo, 'Cargo'),
                campo(departamento, 'Departamento'),
                campo(
                  admissao,
                  'Data de admissão',
                  tipoTeclado: TextInputType.number,
                  formatadores: [
                    MascaraInputFormatter('##/##/####'),
                  ],
                ),
                campo(senha, 'Senha de acesso', oculto: true),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final documento = limparCpf(cpf.text);

              if (nome.text.trim().isEmpty ||
                  documento.length != 11 ||
                  cargo.text.trim().isEmpty ||
                  senha.text.isEmpty ||
                  Dados.funcionarios.any((f) => f.cpf == documento)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Preencha nome, CPF válido, cargo e senha. Verifique se o CPF já existe.',
                    ),
                  ),
                );
                return;
              }

              setState(() {
                Dados.funcionarios.add(
                  Funcionario(
                    nome: nome.text.trim(),
                    cpf: documento,
                    nascimento: nascimento.text,
                    telefone: telefone.text,
                    email: email.text,
                    cargo: cargo.text,
                    departamento: departamento.text,
                    admissao: admissao.text,
                    senha: senha.text,
                  ),
                );
              });

              Navigator.pop(dialogContext);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Funcionário cadastrado com sucesso!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Cadastrar'),
          ),
        ],
      ),
    );
  }

  Widget campo(
    TextEditingController controller,
    String label, {
    bool oculto = false,
    List<TextInputFormatter>? formatadores,
    TextInputType? tipoTeclado,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        obscureText: oculto,
        keyboardType: tipoTeclado,
        inputFormatters: formatadores,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  void editarFuncionario(Funcionario f) {
    final nome = TextEditingController(text: f.nome);
    final cargo = TextEditingController(text: f.cargo);
    final departamento = TextEditingController(text: f.departamento);
    final telefone = TextEditingController(text: f.telefone);
    final email = TextEditingController(text: f.email);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar funcionário'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              campo(nome, 'Nome'),
              campo(cargo, 'Cargo'),
              campo(departamento, 'Departamento'),
              campo(
                telefone,
                'Telefone',
                tipoTeclado: TextInputType.phone,
                formatadores: [
                  MascaraInputFormatter(
                    '(##) ####-####',
                    mascaraAlternativa: '(##) #####-####',
                    telefone: true,
                  ),
                ],
              ),
              campo(email, 'E-mail'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                f.nome = nome.text;
                f.cargo = cargo.text;
                f.departamento = departamento.text;
                f.telefone = telefone.text;
                f.email = email.text;
              });
              Navigator.pop(ctx);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  Widget painelHistorico() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titulo('Histórico', 'Todos os registros do funcionário.'),
        const SizedBox(height: 20),

        if (registros.isEmpty)
          const Card(
            child: ListTile(
              title: Text('Nenhum registro encontrado.'),
            ),
          ),

        ...registros.reversed.map(
          (r) => Card(
            child: ListTile(
              leading: const Icon(
                Icons.event_available,
                color: Colors.red,
              ),
              title: Text(r.tipo),
              subtitle: Text(formatarData(r.horario)),
              trailing: Text(
                formatarHora(r.horario),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget painelRelatorios() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titulo('Relatórios', 'Resumo dos registros.'),
        const SizedBox(height: 20),
        estatistica(
          'Total de registros',
          '${registros.length}',
          Icons.fact_check,
          Colors.red,
        ),
        const SizedBox(height: 15),
        ...List.generate(4, (i) {
          final feito = proximo > i;

          return Card(
            child: ListTile(
              leading: Icon(
                feito ? Icons.check_circle : Icons.pending,
                color: feito ? Colors.green : Colors.orange,
              ),
              title: Text(etapas[i]),
              trailing: Text(
                feito ? formatarHora(registros[i].horario) : 'Pendente',
              ),
            ),
          );
        }),
        const SizedBox(height: 15),
        const Text(
          'Relatório demonstrativo. Cálculo de horas extras ainda não implementado.',
          style: TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  Widget painelConfiguracoes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        titulo('Configurações', 'Informações da conta.'),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(widget.funcionario.nome),
                subtitle: Text(widget.funcionario.cpf),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.work),
                title: Text(widget.funcionario.cargo),
                subtitle: Text(widget.funcionario.departamento),
              ),
              const Divider(),
              const ListTile(
                leading: Icon(Icons.location_on),
                title: Text('Endereço de referência'),
                subtitle: Text('Av. da Liberdade, 749'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginPage(),
                ),
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Sair do sistema'),
          ),
        ),
      ],
    );
  }

  final nomes = [
    'Dashboard',
    'Bater ponto',
    'Funcionários',
    'Histórico',
    'Relatórios',
    'Configurações',
  ];

  final icones = [
    Icons.dashboard_outlined,
    Icons.fingerprint,
    Icons.people_outline,
    Icons.calendar_month,
    Icons.bar_chart,
    Icons.settings_outlined,
  ];

  Widget conteudo() {
    switch (pagina) {
      case 0:
        return dashboard();
      case 1:
        return painelPonto();
      case 2:
        return painelFuncionarios();
      case 3:
        return painelHistorico();
      case 4:
        return painelRelatorios();
      default:
        return painelConfiguracoes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= 800;

        return Scaffold(
          body: Row(
            children: [
              if (desktop)
                NavigationRail(
                  backgroundColor: const Color(0xFFB91C1C),
                  selectedIndex: pagina,
                  onDestinationSelected: (i) {
                    setState(() {
                      pagina = i;
                      localConfirmado = false;
                    });
                  },
                  labelType: NavigationRailLabelType.all,
                  selectedIconTheme: const IconThemeData(
                    color: Colors.white,
                  ),
                  unselectedIconTheme: const IconThemeData(
                    color: Colors.white70,
                  ),
                  selectedLabelTextStyle: const TextStyle(
                    color: Colors.white,
                  ),
                  unselectedLabelTextStyle: const TextStyle(
                    color: Colors.white70,
                  ),
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 25),
                    child: Column(
                      children: [
                        Icon(
                          Icons.access_time_filled,
                          color: Colors.white,
                          size: 35,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'PONTO FMU',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  destinations: List.generate(
                    nomes.length,
                    (i) => NavigationRailDestination(
                      icon: Icon(icones[i]),
                      label: Text(nomes[i]),
                    ),
                  ),
                ),

              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 75,
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      color: Colors.white,
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              nomes[pagina],
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.account_circle,
                            color: Colors.red,
                            size: 30,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              widget.funcionario.nome,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(25),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 1100,
                            ),
                            child: conteudo(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          bottomNavigationBar: desktop
              ? null
              : NavigationBar(
                  selectedIndex: pagina,
                  onDestinationSelected: (i) {
                    setState(() {
                      pagina = i;
                      localConfirmado = false;
                    });
                  },
                  destinations: List.generate(
                    nomes.length,
                    (i) => NavigationDestination(
                      icon: Icon(icones[i]),
                      label: nomes[i],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
