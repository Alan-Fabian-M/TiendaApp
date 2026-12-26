import 'package:material_ui/material_ui.dart';

void main() => runApp(const MiTienda());

class MiTienda extends StatelessWidget {
  const MiTienda({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Mi Tienda',
      home: Scaffold(body: Center(child: Text('Mi Tienda'))),
    );
  }
}
