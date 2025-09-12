import 'package:flutter/material.dart';
import '../catalog/category_icon_catalog.dart';

class IconPickerSheet extends StatelessWidget {
  const IconPickerSheet({super.key, required this.initialId});
  final int? initialId;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Expanded(child: Text('アイコンを選択', style: TextStyle(fontWeight: FontWeight.bold))),
                IconButton(onPressed: () => Navigator.pop(context, null), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: GridView.builder(
                shrinkWrap: true,
                itemCount: CategoryIconCatalog.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6, mainAxisSpacing: 8, crossAxisSpacing: 8),
                itemBuilder: (context, i) {
                  final (name, iconData) = CategoryIconCatalog.byIndex(i);
                  final selected = i == initialId;
                  return InkWell(
                    onTap: () => Navigator.pop(context, i),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(iconData),
                            const SizedBox(height: 4),
                            Text(name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
