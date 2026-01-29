import 'package:flutter/material.dart';

void main() {
  runApp(const DecimalBinarioApp());
}

/* ================= APP ================= */

class DecimalBinarioApp extends StatefulWidget {
  const DecimalBinarioApp({super.key});

  @override
  State<DecimalBinarioApp> createState() => _DecimalBinarioAppState();
}

class _DecimalBinarioAppState extends State<DecimalBinarioApp> {
  bool isDarkMode = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDarkMode ? darkTheme : lightTheme,
      home: HomeScreen(
        isDarkMode: isDarkMode,
        onThemeChanged: () {
          setState(() {
            isDarkMode = !isDarkMode;
          });
        },
      ),
    );
  }
}

/* ================= THEMES ================= */

final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: Colors.black,
  primaryColor: Colors.red,
  colorScheme: const ColorScheme.dark(
    primary: Colors.red,
    secondary: Colors.redAccent,
  ),
);

final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: Colors.white,
  primaryColor: Colors.red,
  colorScheme: const ColorScheme.light(
    primary: Colors.red,
    secondary: Colors.black,
  ),
);

/* ================= HOME ================= */

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeChanged;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController userController = TextEditingController();
  final TextEditingController decimalController = TextEditingController();

  bool usuarioConfirmado = false;
  bool showKeyboard = true;
  String binaryResult = "";

  /* ============ LOGICA ============ */

  void confirmarUsuario() {
    if (userController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Ingrese el usuario")));
      return;
    }

    setState(() {
      usuarioConfirmado = true;
    });
  }

  void convertToBinary() {
    if (decimalController.text.isEmpty) {
      setState(() => binaryResult = "Ingrese un número válido");
      return;
    }

    int? decimal = int.tryParse(decimalController.text);

    if (decimal == null) {
      setState(() => binaryResult = "Solo números enteros");
      return;
    }

    setState(() {
      binaryResult = decimal.toRadixString(2);
    });
  }

  void addNumber(String number) {
    setState(() {
      decimalController.text += number;
    });
  }

  void clear() {
    setState(() {
      decimalController.clear();
      binaryResult = "";
    });
  }

  /* ============ UI ============ */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sistema de Conversión Numérica"),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onThemeChanged,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /* ===== USUARIO ===== */
            if (!usuarioConfirmado) ...[
              TextField(
                controller: userController,
                decoration: const InputDecoration(
                  labelText: "Usuario",
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: confirmarUsuario,
                child: const Text("Continuar"),
              ),
            ] else ...[
              Text(
                "Usuario: ${userController.text}",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],

            const SizedBox(height: 25),

            /* ===== CONVERSION ===== */
            if (usuarioConfirmado) ...[
              TextField(
                controller: decimalController,
                keyboardType: TextInputType.none,
                showCursor: false,
                enableInteractiveSelection: false,
                decoration: const InputDecoration(
                  labelText: "Número Decimal",
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),

              const SizedBox(height: 15),

              ElevatedButton(
                onPressed: convertToBinary,
                child: const Text("Convertir"),
              ),

              const SizedBox(height: 20),

              Text(
                "Resultado Binario",
                style: Theme.of(context).textTheme.titleMedium,
              ),

              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  binaryResult,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SwitchListTile(
                title: const Text("Mostrar teclado numérico"),
                value: showKeyboard,
                onChanged: (value) {
                  setState(() {
                    showKeyboard = value;
                  });
                },
              ),

              if (showKeyboard) numericKeyboard(),
            ],
          ],
        ),
      ),
    );
  }

  /* ================= TECLADO NUMERICO ================= */

  Widget numericKeyboard() {
    return Column(
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List.generate(10, (index) {
            return ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(70, 50)),
              onPressed: () => addNumber(index.toString()),
              child: Text(
                index.toString(),
                style: const TextStyle(fontSize: 18),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          onPressed: clear,
          icon: const Icon(Icons.delete),
          label: const Text("Limpiar"),
        ),
      ],
    );
  }
}
