// custom_questions.dart
import 'package:flutter/material.dart';

class CustomTextInputCard extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? Function(String?)? validator;

  const CustomTextInputCard({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.validator,
  });

  @override
  State<CustomTextInputCard> createState() => _CustomTextInputCardState();
}

class _CustomTextInputCardState extends State<CustomTextInputCard> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.normal,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        FocusScope(
          child: Focus(
            onFocusChange: (hasFocus) {
              setState(() => _isFocused = hasFocus);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _isFocused ? Colors.blue : Colors.grey,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextFormField(
                controller: widget.controller,
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.normal,
                ),
                decoration: InputDecoration.collapsed(
                  hintText: widget.hint != null ? 'ex. ${widget.hint}' : null,
                  hintStyle: const TextStyle(color: Colors.grey),
                ),
                validator: widget.validator,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class MealTimingSelector extends StatelessWidget {
  final String selectedOption;
  final ValueChanged<String> onChanged;

  const MealTimingSelector({
    Key? key,
    required this.selectedOption,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final options = ['Before', 'During', 'After'];
    final originalValues = {
      'Before': 'Before_Meal',
      'During': 'During_Meal',
      'After': 'After_Meal',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Meal Timing',
          style: TextStyle(fontWeight: FontWeight.normal, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Row(
          children: options.map((label) {
            final value = originalValues[label]!;
            final isSelected = selectedOption == value;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: () => onChanged(value),
                  child: Container(
                    height: 45,
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.blue : Colors.transparent,
                      border: Border.all(
                        color: isSelected ? Colors.blue : Colors.grey,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        label,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black54,
                          fontWeight: FontWeight.normal,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => onChanged("None"),
          child: Container(
            width: double.infinity,
            height: 45,
            decoration: BoxDecoration(
              color:
                  selectedOption == "None" ? Colors.blue : Colors.transparent,
              border: Border.all(
                color: selectedOption == "None" ? Colors.blue : Colors.grey,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                "None",
                style: TextStyle(
                  fontWeight: FontWeight.normal,
                  color: Colors.black54,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class CustomDaySelector extends StatelessWidget {
  final List<String> options;
  final List<String> selectedValues;
  final void Function(String, bool) onSelectionChanged;

  const CustomDaySelector({
    super.key,
    required this.options,
    required this.selectedValues,
    required this.onSelectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: options.map((label) {
        final isSelected = selectedValues.contains(label);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => onSelectionChanged(label, !isSelected),
              child: Container(
                height: 45,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? Colors.blue : Colors.grey,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black54,
                      fontWeight: FontWeight.normal,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
