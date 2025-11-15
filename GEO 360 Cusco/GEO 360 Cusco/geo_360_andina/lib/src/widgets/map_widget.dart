import 'package:flutter/material.dart';

/// Placeholder MapWidget used by tests or other parts of the app.
/// This keeps tests passing and can be replaced with the real map widget.
class MapWidget extends StatelessWidget {
  const MapWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Simple placeholder box. The real map is implemented in HomeScreen.
    return Container(
      height: 200,
      color: Colors.grey.shade300,
      child: const Center(child: Text('Map placeholder')),
    );
  }
}
