import 'package:flutter/material.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/routes.dart';

class SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onMapViewPressed;

  const SearchBar({
    super.key,
    required this.controller,
    required this.onMapViewPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: controller,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  Routes.searchResultsScreen,
                  arguments: controller.text,
                ).then((_) {
                  controller.clear();
                });
              },
              readOnly: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, size: 30),
                hintText: context.tr('search_projects'),
                hintStyle: const TextStyle(color: Colors.grey),
                suffixIcon: IconButton(
                  onPressed: onMapViewPressed,
                  icon: const Icon(Icons.map_outlined, size: 24),
                ),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: Theme.of(context).dividerColor,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}