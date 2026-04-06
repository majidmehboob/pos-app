import 'package:flutter/material.dart';
import '../core/utils/icon_utils.dart';

class IconPicker extends StatefulWidget {
  final String? initialIcon;
  const IconPicker({super.key, this.initialIcon});

  @override
  State<IconPicker> createState() => _IconPickerState();
}

class _IconPickerState extends State<IconPicker> {
  final _searchCtrl = TextEditingController();
  List<String> _filteredIcons = IconUtils.icons.keys.toList();

  void _onSearch(String query) {
    setState(() {
      _filteredIcons = IconUtils.search(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('Pick an Icon', style: TextStyle(fontWeight: FontWeight.bold)),
      content: SizedBox(
        width: 400,
        height: 500,
        child: Column(
          children: [
            TextField(
              controller: _searchCtrl,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: 'Search icons...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                filled: true,
                fillColor: theme.colorScheme.onSurface.withOpacity(0.05),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: _filteredIcons.length,
                itemBuilder: (context, index) {
                  final name = _filteredIcons[index];
                  final icon = IconUtils.getIcon(name);
                  final isSelected = widget.initialIcon == name;

                  return InkWell(
                    onTap: () => Navigator.pop(context, name),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? theme.colorScheme.primary.withOpacity(0.1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isSelected ? theme.colorScheme.primary.withOpacity(0.3) : Colors.transparent),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, size: 24, color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.6)),
                          const SizedBox(height: 4),
                          Text(name, style: TextStyle(fontSize: 8, color: theme.colorScheme.onSurface.withOpacity(0.4)), overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
      ],
    );
  }
}
