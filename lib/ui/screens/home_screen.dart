import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/event_provider.dart';
import '../../core/utils/date_utils.dart';
import '../widgets/event_card.dart';
import '../widgets/filter_chip_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventProvider>();
    final events = provider.filtered;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Events'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          const FilterChipBar(),
          const SizedBox(height: 12),
          Expanded(
            child: events.isEmpty
                ? _EmptyState(filter: provider.filter)
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 100),
                    itemCount: events.length,
                    itemBuilder: (ctx, i) {
                      final event = events[i];
                      final showHeader =
                          i == 0 ||
                          AppDateUtils.relativeDay(events[i - 1].dateTime) !=
                              AppDateUtils.relativeDay(event.dateTime);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (showHeader)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                              child: Text(
                                AppDateUtils.relativeDay(event.dateTime),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF636366),
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          EventCard(
                            event: event,
                            onEdit: () => Navigator.pushNamed(
                              context,
                              '/edit',
                              arguments: event,
                            ),
                            onDelete: () => provider.deleteEvent(event.id!),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/create'),
        icon: const Icon(Icons.add),
        label: const Text('New Event'),
        elevation: 0,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String filter;
  const _EmptyState({required this.filter});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.event_outlined, size: 64, color: Color(0xFF3A3A3C)),
          const SizedBox(height: 16),
          Text(
            filter == 'all' ? 'No events yet' : 'No ${filter} events',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF636366),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap + to create your first event',
            style: TextStyle(fontSize: 14, color: Color(0xFF48484A)),
          ),
        ],
      ),
    );
  }
}
