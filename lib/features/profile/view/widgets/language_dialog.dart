import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/cubit/locale_cubit.dart';

class LanguageDialog extends StatelessWidget {
  const LanguageDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final localeCubit = context.read<LocaleCubit>();
    
    return BlocBuilder<LocaleCubit, LocaleState>(
      builder: (context, state) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.tr('select_language'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const CircleAvatar(
                    child: Text('ع'),
                  ),
                  title: Text(context.tr('arabic')),
                  trailing: state.isArabic ? const Icon(Icons.check, color: Colors.green) : null,
                  onTap: () {
                    localeCubit.setLanguage(true);
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    child: Text('En'),
                  ),
                  title: Text(context.tr('english')),
                  trailing: !state.isArabic ? const Icon(Icons.check, color: Colors.green) : null,
                  onTap: () {
                    localeCubit.setLanguage(false);
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}