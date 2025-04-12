import 'package:flutter/material.dart';
import '../../pages/medication/current_medication_page.dart';

class ViewMoreButton extends StatelessWidget {
  final int elderlyId;

  const ViewMoreButton({super.key, required this.elderlyId});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: IconButton(
        tooltip: 'View all medications',
        icon: const Icon(Icons.expand_more),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => CurrentMedicationPage(elderlyId: elderlyId),
          );
        },
      ),
    );
  }
}
