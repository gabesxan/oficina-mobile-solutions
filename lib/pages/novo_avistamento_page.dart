import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:cerradovivo/data/especies_data.dart';
import 'package:cerradovivo/models/avistamento.dart';
import 'package:cerradovivo/models/especie.dart';
import 'package:cerradovivo/providers/avistamento_provider.dart';

class NovoAvistamentoPage extends StatefulWidget {
  const NovoAvistamentoPage({super.key});

  @override
  State<NovoAvistamentoPage> createState() => _NovoAvistamentoPageState();
}

class _NovoAvistamentoPageState extends State<NovoAvistamentoPage> {
  final _formkey = GlobalKey<FormState>();
  final _localController = TextEditingController();
  Especie? _especie;
  int _quantidade = 1;
  DateTime _data = DateTime.now();

  @override
  void dispose() {
    _localController.dispose();
    super.dispose();
  }

  void salvar() {
    if (!_formkey.currentState!.validate()) return;

    context.read<AvistamentoProvider>().adicionar(
      Avistamento(
        especie: _especie!,
        local: _localController.text,
        quantidade: _quantidade,
        data: _data,
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Avistamento registrado com sucesso!')),
    );
    Navigator.pop(context);
  }

  Future<void> _escolherData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
      helpText: 'Quando você viu a espécie?',
    );
    if (escolhida != null) {
      final agora = DateTime.now();
      setState(() => _data = DateTime(
            escolhida.year, escolhida.month, escolhida.day,
            agora.hour, agora.minute));
    }
  }

  String get _dataTexto {
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${dois(_data.day)}/${dois(_data.month)}/${_data.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo Avistamento')),
      body: Form(
        key: _formkey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<Especie>(
              initialValue: _especie,
              decoration: const InputDecoration(
                labelText: 'Espécie',
                border: OutlineInputBorder(),
              ),
              items: especiesCerrado
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.nome)))
                  .toList(),
              onChanged: (value) => setState(() => _especie = value),
              validator: (value) =>
                  value == null ? 'Selecione uma espécie' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _localController,
              decoration: const InputDecoration(
                labelText: 'Local',
                hintText: 'Ex.: Parque Nacional da Chapada dos Veadeiros',
                border: OutlineInputBorder(),
              ),

              validator: (value) => value == null || value.trim().length < 3
                  ? 'Informe o local (mínimo de 3 caracteres)'
                  : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Quantidade'),
                IconButton(
                  tooltip: 'Diminuir',
                  onPressed: _quantidade > 1
                      ? () => setState(() => _quantidade--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Text(
                  '$_quantidade',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  tooltip: 'Aumentar',
                  onPressed: () => setState(() => _quantidade++),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _escolherData,
              icon: const Icon(Icons.calendar_month),
              label: Text('Data do avistamento: $_dataTexto'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: salvar,
              icon: const Icon(Icons.save),
              label: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
