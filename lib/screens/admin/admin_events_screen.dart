import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/event.dart';
import '../../providers/events_provider.dart';
import '../../theme/app_theme.dart';

class AdminEventsScreen extends StatefulWidget {
  const AdminEventsScreen({super.key});

  @override
  State<AdminEventsScreen> createState() => _AdminEventsScreenState();
}

class _AdminEventsScreenState extends State<AdminEventsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EventsProvider>().loadEvents();
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final events = context.watch<EventsProvider>();
    final all = events.allEvents;
    final pending = events.pendingEvents;
    final approved = events.approvedEvents;
    final rejected = all.where((e) => e.status == 'rejected').toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Event Management',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppTheme.accent,
          indicatorWeight: 3,
          labelColor: AppTheme.accent,
          unselectedLabelColor: AppTheme.textSecondary,
          labelStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w600, fontSize: 12),
          unselectedLabelStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w500, fontSize: 12),
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (pending.isNotEmpty)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 5),
                      decoration: const BoxDecoration(
                        color: AppTheme.warning,
                        shape: BoxShape.circle,
                      ),
                    ),
                  Text('Pending (${pending.length})'),
                ],
              ),
            ),
            Tab(text: 'Approved (${approved.length})'),
            Tab(text: 'Rejected (${rejected.length})'),
          ],
        ),
      ),
      body: events.isLoading
          ? const Center(
              child: CircularProgressIndicator(
                  color: AppTheme.accent, strokeWidth: 2.5))
          : TabBarView(
              controller: _tabs,
              children: [
                _EventAdminList(
                  events: pending,
                  showActions: true,
                  emptyMessage: 'No pending events',
                  emptyIcon: Icons.hourglass_empty_rounded,
                ),
                _EventAdminList(
                  events: approved,
                  showActions: false,
                  emptyMessage: 'No approved events',
                  emptyIcon: Icons.check_circle_outline_rounded,
                ),
                _EventAdminList(
                  events: rejected,
                  showActions: false,
                  emptyMessage: 'No rejected events',
                  emptyIcon: Icons.cancel_outlined,
                ),
              ],
            ),
    );
  }
}

class _EventAdminList extends StatelessWidget {
  final List<Event> events;
  final bool showActions;
  final String emptyMessage;
  final IconData emptyIcon;

  const _EventAdminList({
    required this.events,
    required this.showActions,
    required this.emptyMessage,
    required this.emptyIcon,
  });

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.accentLight,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(emptyIcon,
                  color: AppTheme.accent, size: 40),
            ),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: context.read<EventsProvider>().refreshEvents,
      color: AppTheme.accent,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        itemCount: events.length,
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _AdminEventTile(event: events[i], showActions: showActions),
        ),
      ),
    );
  }
}

class _AdminEventTile extends StatelessWidget {
  final Event event;
  final bool showActions;
  const _AdminEventTile({required this.event, required this.showActions});

  @override
  Widget build(BuildContext context) {
    final catColor = AppTheme.categoryColor(event.category);
    final provider = context.read<EventsProvider>();

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 5,
                  height: 64,
                  decoration: BoxDecoration(
                    color: catColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: catColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              event.category,
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: catColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        event.title,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'By ${event.organizerName}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Details row
          Padding(
            padding: const EdgeInsets.fromLTRB(31, 0, 14, 12),
            child: Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                _DetailChip(
                  icon: Icons.calendar_today_rounded,
                  text: DateFormat('MMM d, yyyy').format(event.date),
                ),
                _DetailChip(
                  icon: Icons.location_on_rounded,
                  text: event.venue,
                ),
                _DetailChip(
                  icon: Icons.people_rounded,
                  text: '${event.rsvpCount} RSVPs',
                ),
              ],
            ),
          ),
          // Actions
          if (showActions) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmReject(context, provider),
                      icon: const Icon(Icons.close_rounded,
                          size: 16, color: AppTheme.error),
                      label: Text('Reject',
                          style: GoogleFonts.poppins(
                              color: AppTheme.error, fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                            color: AppTheme.error.withValues(alpha: 0.4)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await provider.approveEvent(event.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Event approved successfully',
                                style: GoogleFonts.poppins(fontSize: 13),
                              ),
                              backgroundColor: AppTheme.success,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.check_rounded,
                          size: 16, color: Colors.white),
                      label: Text(
                        'Approve',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.success,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _confirmReject(BuildContext context, EventsProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Reject Event',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text(
          'Reject "${event.title}"? The organizer will be notified.',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style:
                ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () async {
              Navigator.pop(context);
              await provider.rejectEvent(event.id);
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _DetailChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.poppins(
              fontSize: 12, color: AppTheme.textSecondary),
        ),
      ],
    );
  }
}
