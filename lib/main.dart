import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const CaminhadasApp());
}

class Caminhada {
  String id;
  String partida;
  String chegada;
  double distanciaEmKm;
  double pesoAtualKg;

  Caminhada({
    required this.id,
    required this.partida,
    required this.chegada,
    required this.distanciaEmKm,
    required this.pesoAtualKg,
  });

  double get caloriasGastas => 0.7 * pesoAtualKg * distanciaEmKm;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'partida': partida,
      'chegada': chegada,
      'distancia_em_km': distanciaEmKm,
      'peso_atual_kg': pesoAtualKg,
    };
  }

  factory Caminhada.fromMap(Map<String, dynamic> map) {
    return Caminhada(
      id: map['id'],
      partida: map['partida'],
      chegada: map['chegada'],
      distanciaEmKm: (map['distancia_em_km'] as num).toDouble(),
      pesoAtualKg: (map['peso_atual_kg'] as num).toDouble(),
    );
  }
}

class CaminhadasApp extends StatefulWidget {
  const CaminhadasApp({super.key});

  @override
  State<CaminhadasApp> createState() => _CaminhadasAppState();
}

class _CaminhadasAppState extends State<CaminhadasApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData lightTheme = ThemeData(
      brightness: Brightness.light,
      primarySwatch: Colors.amber,
      scaffoldBackgroundColor: Colors.amber.shade50,
      colorScheme: ColorScheme.light(
        primary: Colors.amber.shade700,
        secondary: Colors.amber.shade800,
        surface: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.amber.shade600,
        foregroundColor: Colors.black,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Colors.amber.shade700,
        foregroundColor: Colors.black,
      ),
    );

    final ThemeData darkTheme = ThemeData(
      brightness: Brightness.dark,
      primarySwatch: Colors.amber,
      scaffoldBackgroundColor: const Color(0xFF121212),
      colorScheme: ColorScheme.dark(
        primary: Colors.amber.shade500,
        secondary: Colors.amber.shade400,
        surface: const Color(0xFF1E1E1E),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.amber.shade800,
        foregroundColor: Colors.black,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Colors.amber.shade600,
        foregroundColor: Colors.black,
      ),
    );

    return MaterialApp(
      title: 'Caminhadas & Calorias',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _themeMode,
      home: SplashScreen(
        onToggleTheme: _toggleTheme,
        isDarkMode: _themeMode == ThemeMode.dark,
      ),
    );
  }
}

class SplashScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const SplashScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              CircleAvatar(
                radius: 60,
                backgroundColor: Colors.amber.shade600,
                child: const Icon(
                  Icons.directions_walk,
                  size: 70,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Caminhadas & Calorias',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode
                      ? Colors.amber.shade400
                      : Colors.amber.shade900,
                ),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: onToggleTheme,
                icon: Icon(
                  isDarkMode ? Icons.wb_sunny : Icons.nightlight_round,
                ),
                label: Text(isDarkMode ? 'Tema Claro' : 'Tema Escuro'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDarkMode
                      ? Colors.amber.shade300
                      : Colors.amber.shade900,
                  side: BorderSide(
                    color: isDarkMode
                        ? Colors.amber.shade400
                        : Colors.amber.shade800,
                  ),
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber.shade600,
                  foregroundColor: Colors.black,
                  minimumSize: const Size.fromHeight(50),
                ),
                child: const Text(
                  'Entrar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Caminhada> _caminhadas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dataString = prefs.getString('caminhadas_list');
    if (dataString != null) {
      final List<dynamic> jsonList = jsonDecode(dataString);
      setState(() {
        _caminhadas = jsonList.map((item) => Caminhada.fromMap(item)).toList();
      });
    }
    setState(() => _isLoading = false);
  }

  Future<void> _salvarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final String jsonList = jsonEncode(
      _caminhadas.map((e) => e.toMap()).toList(),
    );
    await prefs.setString('caminhadas_list', jsonList);
  }

  void _adicionarCaminhada(Caminhada item) {
    setState(() {
      _caminhadas.add(item);
    });
    _salvarDados();
  }

  void _editarCaminhada(int index, Caminhada item) {
    setState(() {
      _caminhadas[index] = item;
    });
    _salvarDados();
  }

  void _excluirCaminhada(int index) {
    setState(() {
      _caminhadas.removeAt(index);
    });
    _salvarDados();
  }

  void _abrirFormularioModal({Caminhada? itemExistente, int? index}) {
    final partidaCtrl = TextEditingController(
      text: itemExistente?.partida ?? '',
    );
    final chegadaCtrl = TextEditingController(
      text: itemExistente?.chegada ?? '',
    );
    final distanciaCtrl = TextEditingController(
      text: itemExistente?.distanciaEmKm.toString() ?? '',
    );
    final pesoCtrl = TextEditingController(
      text: itemExistente?.pesoAtualKg.toString() ?? '',
    );

    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            top: 20,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  itemExistente == null ? 'Nova Caminhada' : 'Editar Caminhada',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: partidaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Partida',
                    prefixIcon: Icon(
                      Icons.location_on_outlined,
                      color: Colors.amber,
                    ),
                  ),
                  validator: (v) => v == null || v.isEmpty
                      ? 'Informe o local de partida'
                      : null,
                ),
                TextFormField(
                  controller: chegadaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Chegada',
                    prefixIcon: Icon(Icons.flag_outlined, color: Colors.amber),
                  ),
                  validator: (v) => v == null || v.isEmpty
                      ? 'Informe o local de chegada'
                      : null,
                ),
                TextFormField(
                  controller: distanciaCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Distância (Km)',
                    prefixIcon: Icon(Icons.straighten, color: Colors.amber),
                  ),
                  validator: (v) {
                    if (v == null || double.tryParse(v) == null) {
                      return 'Informe uma distância válida';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: pesoCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Peso Atual (Kg)',
                    prefixIcon: Icon(
                      Icons.monitor_weight_outlined,
                      color: Colors.amber,
                    ),
                  ),
                  validator: (v) {
                    if (v == null || double.tryParse(v) == null) {
                      return 'Informe um peso válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade600,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      final novoItem = Caminhada(
                        id:
                            itemExistente?.id ??
                            DateTime.now().millisecondsSinceEpoch.toString(),
                        partida: partidaCtrl.text,
                        chegada: chegadaCtrl.text,
                        distanciaEmKm: double.parse(distanciaCtrl.text),
                        pesoAtualKg: double.parse(pesoCtrl.text),
                      );

                      if (itemExistente == null) {
                        _adicionarCaminhada(novoItem);
                      } else if (index != null) {
                        _editarCaminhada(index, novoItem);
                      }

                      Navigator.of(ctx).pop();
                    }
                  },
                  child: Text(itemExistente == null ? 'Salvar' : 'Atualizar'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Minhas Caminhadas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : _caminhadas.isEmpty
          ? const Center(
              child: Text(
                'Nenhuma caminhada registrada.\nClique no botão "+" para adicionar!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _caminhadas.length,
              itemBuilder: (ctx, index) {
                final item = _caminhadas[index];
                return Card(
                  color: Theme.of(context).cardColor,
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    onTap: () => _abrirFormularioModal(
                      itemExistente: item,
                      index: index,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: Colors.amber.shade300,
                      child: const Icon(
                        Icons.directions_run,
                        color: Colors.black,
                      ),
                    ),
                    title: Text(
                      '${item.partida} ➔ ${item.chegada}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        'Distância: ${item.distanciaEmKm} km | Peso: ${item.pesoAtualKg} kg\n'
                        'Gasto: ${item.caloriasGastas.toStringAsFixed(1)} kcal',
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.amber.shade200
                              : Colors.amber.shade900,
                        ),
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => _excluirCaminhada(index),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormularioModal(),
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }
}
