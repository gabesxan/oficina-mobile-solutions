import 'package:material_ui/material_ui.dart';
import 'package:cerradovivo/models/cidade.dart';
import 'package:cerradovivo/models/clima.dart';
import 'package:cerradovivo/services/clima_service.dart';
import 'package:cerradovivo/data/cidades_data.dart';

class ClimaPage extends StatefulWidget {
  const ClimaPage({super.key});

  @override
  State<ClimaPage> createState() => _ClimaPageState();
}

class _ClimaPageState extends State<ClimaPage> {
  final _service = ClimaService();
  Cidade _cidade = cidadesCerrado.first;
  late Future<Clima> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.buscar(_cidade.lat, _cidade.lon);
  }

  void _atualizar() => setState(() {
    _future = _service.buscar(_cidade.lat, _cidade.lon);
  });

  // Faixas de umidade relativa usadas pela Defesa Civil no período seco
  (String, Color) _nivel(int umidade) {
    if (umidade < 12) return ('Estado de emergência! Fique em locais úmidos', Colors.deepPurple);
    if (umidade < 20) return ('Estado de alerta: evite exercícios ao ar livre', Colors.deepOrange);
    if (umidade < 30) return ('Estado de atenção: beba bastante água', Colors.amber);
    return ('Ar em condições normais', Colors.teal);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Umidade no Cerrado'),
        actions: [
          IconButton(
            tooltip: 'Recarregar',
            onPressed: _atualizar,
            icon: const Icon(Icons.sync),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<Cidade>(
              initialValue: _cidade,
              decoration: const InputDecoration(
                labelText: 'Cidade',
                prefixIcon: Icon(Icons.location_city),
                border: OutlineInputBorder(),
              ),
              items: cidadesCerrado
                  .map((c) => DropdownMenuItem(value: c, child: Text(c.nome)))
                  .toList(),
              onChanged: (nova) {
                if (nova == null) return;
                _cidade = nova;
                _atualizar();
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<Clima>(
              future: _future,
              builder: (context, snap) {
                // Carregando
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                // Erro
                if (snap.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off, size: 56, color: Colors.grey),
                        const SizedBox(height: 8),
                        const Text('Ops! Não conseguimos buscar o clima agora.'),
                        const SizedBox(height: 8),
                        FilledButton.tonal(
                          onPressed: _atualizar,
                          child: const Text('Tentar de novo'),
                        ),
                      ],
                    ),
                  );
                }
                // Sucesso
                final clima = snap.data!;
                final (mensagem, cor) = _nivel(clima.umidade);
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.opacity, size: 72, color: cor),
                      Text(
                        '${clima.umidade}%',
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge
                            ?.copyWith(color: cor, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Umidade do ar · ${clima.temperatura.toStringAsFixed(1)} °C',
                      ),
                      const SizedBox(height: 16),
                      Chip(
                        avatar: Icon(Icons.info_outline, color: cor, size: 18),
                        label: Text(mensagem),
                        backgroundColor: cor.withValues(alpha: 0.12),
                        side: BorderSide(color: cor),
                      ),
                      const SizedBox(height: 8),
                      Text('Medição em ${_cidade.nome}'),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
