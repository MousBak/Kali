import 'package:flutter/material.dart';
import 'package:kali_app/core/constants/app_dimensions.dart';
import 'package:kali_app/widgets/kali_card.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _tabs = ["Breakfast", "Lunch", "Dinner", "Snack"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navLog),
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
          isScrollable: true,
          labelStyle: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((mealType) => _MealLogView(mealType: mealType)).toList(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add food flow
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _MealLogView extends StatelessWidget {
  final String mealType;

  const _MealLogView({required this.mealType});

  @override
  Widget build(BuildContext context) {
    // Mock data based on meal type
    final foods = List.generate(3, (index) => "Food Item ${index + 1} for $mealType");

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.m),
      itemCount: foods.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s),
      itemBuilder: (context, index) {
        return KaliCard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(child: Text(foods[index][0])),
            title: Text(foods[index]),
            subtitle: const Text("150 kcal • 10g P • 20g C • 5g F"),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () {},
            ),
          ),
        );
      },
    );
  }
}
