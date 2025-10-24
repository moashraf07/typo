import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/category_cubit.dart';
import 'category_item.dart';

class CategoryGridview extends StatefulWidget {
  const CategoryGridview({super.key});

  @override
  State<CategoryGridview> createState() => _CategoryGridviewState();
}

class _CategoryGridviewState extends State<CategoryGridview> {
  @override
  void initState() {
    super.initState();
    context.read<CategoryCubit>().loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryCubit, CategoryState>(
      builder: (context, state) {
        if (state is CategoryLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (state is CategoryError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<CategoryCubit>().loadCategories();
                  },
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        }
        
        if (state is CategoryLoaded) {
          if (state.categories.isEmpty) {
            return const Center(
              child: Text('لا توجد فئات متاحة'),
            );
          }
          
          return Padding(
            padding: const EdgeInsets.all(7.0),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.8,
              ),
              itemCount: state.categories.length,
              itemBuilder: (context, index) {
                final category = state.categories[index];
                return CategoryItem(
                  category: category,
                );
              },
            ),
          );
        }
        
        return const SizedBox();
      },
    );
  }
}
