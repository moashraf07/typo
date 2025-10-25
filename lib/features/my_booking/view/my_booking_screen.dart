import 'package:flutter/material.dart';
import 'package:real_state_app/core/extensions/context_extensions.dart';
import 'package:real_state_app/features/my_booking/view/widgets/booking_list.dart';

class MyBookingScreen extends StatelessWidget {
  const MyBookingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
          elevation: Theme.of(context).appBarTheme.elevation,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Theme.of(context).iconTheme.color),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            context.tr('projects'),
            style: TextStyle(
              color: Theme.of(context).textTheme.titleLarge?.color,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          bottom: TabBar(
            indicatorColor: Theme.of(context).colorScheme.primary,
            labelColor: Theme.of(context).colorScheme.primary,
            unselectedLabelColor: Theme.of(context).textTheme.bodyMedium?.color,
            tabs: [
              Tab(text: context.tr('unavailable')),
              Tab(text: context.tr('reserved')),
              Tab(text: context.tr('available')),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            BookingList(status: 'unavailable'),
            BookingList(status: 'reserved'),
            BookingList(status: 'available'),
          ],
        ),
      ),
    );
  }
}


