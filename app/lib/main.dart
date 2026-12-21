import 'package:flutter/widgets.dart';

void main() => runApp(const PatenteItalianoApp());

class PatenteItalianoApp extends StatelessWidget {
  const PatenteItalianoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xffffffff),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: Text('Patente Italiano')),
      ),
    );
  }
}
