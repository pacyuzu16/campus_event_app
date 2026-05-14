import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/event.dart';
import '../../providers/auth_provider.dart';
import '../../providers/events_provider.dart';
import '../../theme/app_theme.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EventsProvider>().loadEvents();
      context.read<EventsProvider>().loadUsers();
    });
  }

  // ── RSVP 7-day trend (simulated) ─────────────────────────────
  static const List<double> _rsvpTrend = [42, 78, 115, 163, 201, 253, 310];
  static const List<String> _trendDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  // ── Activity feed (mock) ──────────────────────────────────────
  static final List<Map<String, dynamic>> _activities = [
    {'icon': Icons.check_circle_rounded, 'color': AppTheme.success,
      'text': 'Annual Tech Symposium was approved', 'time': '2 min ago'},
    {'icon': Icons.person_add_rounded, 'color': AppTheme.catTech,
      'text': 'New user Niyonzima Claire registered', 'time': '18 min ago'},
    {'icon': Icons.pending_rounded, 'color': AppTheme.warning,
      'text': 'Basketball Championship pending review', 'time': '45 min ago'},
    {'icon': Icons.how_to_reg_rounded, 'color': AppTheme.catSocial,
      'text': '12 new RSVPs for End of Semester Night', 'time': '1 hr ago'},
    {'icon': Icons.event_rounded, 'color': AppTheme.accent,
      'text': 'Community Clean-Up submitted for review', 'time': '2 hr ago'},
    {'icon': Icons.block_rounded, 'color': AppTheme.error,
      'text': 'User Habimana Eric account suspended', 'time': '3 hr ago'},
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final ev = context.watch<EventsProvider>();

    final topEvents = [...ev.approvedEvents]
      ..sort((a, b) => b.rsvpCount.compareTo(a.rsvpCount));
    final top5 = topEvents.take(5).toList();
    final maxRsvp = top5.isEmpty ? 1 : top5.first.rsvpCount;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Admin Dashboard',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, size: 22),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => _showProfileSheet(context, auth),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    auth.currentUser?.initials ?? 'A',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ev.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accent, strokeWidth: 2.5))
          : RefreshIndicator(
              onRefresh: ev.refreshEvents,
              color: AppTheme.accent,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Gradient hero header ─────────────────────
                    _HeroHeader(auth: auth, ev: ev),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // ── Stats grid ───────────────────────────
                          _sectionTitle('Platform Overview'),
                          const SizedBox(height: 12),
                          _StatsGrid(ev: ev),

                          // ── Pending alert ────────────────────────
                          if (ev.pendingEvents.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            _PendingAlert(count: ev.pendingEvents.length,
                                onTap: () => context.go('/admin/events')),
                          ],

                          // ── RSVP Trend ───────────────────────────
                          const SizedBox(height: 28),
                          _sectionTitle('RSVP Trend — Last 7 Days'),
                          const SizedBox(height: 12),
                          const _RsvpTrendCard(trend: _rsvpTrend, days: _trendDays),

                          // ── Events by Category ───────────────────
                          const SizedBox(height: 28),
                          _sectionTitle('Events by Category'),
                          const SizedBox(height: 12),
                          _CategoryBarCard(stats: ev.categoryStats),

                          // ── Dual donuts ──────────────────────────
                          const SizedBox(height: 28),
                          _sectionTitle('Platform Distribution'),
                          const SizedBox(height: 12),
                          _DualDonutRow(ev: ev),

                          // ── Top Events ───────────────────────────
                          const SizedBox(height: 28),
                          _sectionTitle('Top Events by RSVPs'),
                          const SizedBox(height: 12),
                          _TopEventsCard(events: top5, maxRsvp: maxRsvp),

                          // ── Recent Activity ──────────────────────
                          const SizedBox(height: 28),
                          _sectionTitle('Recent Activity'),
                          const SizedBox(height: 12),
                          _ActivityFeed(activities: _activities),

                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title,
        style: GoogleFonts.poppins(
          fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary));
  }

  // ── Profile / Change-password sheet ──────────────────────────
  void _showProfileSheet(BuildContext context, AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ProfileSheet(auth: auth),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// HERO HEADER
// ─────────────────────────────────────────────────────────────────
class _HeroHeader extends StatelessWidget {
  final AuthProvider auth;
  final EventsProvider ev;
  const _HeroHeader({required this.auth, required this.ev});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_greeting()},',
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            auth.currentUser?.name ?? 'Admin',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Text(
              'Platform Administrator',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Quick metrics row
          Row(
            children: [
              _HeaderMetric(
                label: 'Total Events',
                value: '${ev.allEvents.length}',
                icon: Icons.event_rounded,
              ),
              const SizedBox(width: 12),
              _HeaderMetric(
                label: 'Total RSVPs',
                value: '${ev.totalRsvps}',
                icon: Icons.how_to_reg_rounded,
              ),
              const SizedBox(width: 12),
              _HeaderMetric(
                label: 'Users',
                value: '${ev.users.length}',
                icon: Icons.people_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _HeaderMetric({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white.withValues(alpha: 0.8), size: 18),
            const SizedBox(height: 6),
            Text(value,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                )),
            Text(label,
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                )),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// STATS GRID
// ─────────────────────────────────────────────────────────────────
class _StatsGrid extends StatelessWidget {
  final EventsProvider ev;
  const _StatsGrid({required this.ev});

  @override
  Widget build(BuildContext context) {
    final items = [
      _StatItem('Live Events', '${ev.approvedEvents.length}',
          Icons.event_available_rounded, AppTheme.success),
      _StatItem('Pending', '${ev.pendingEvents.length}',
          Icons.schedule_rounded, AppTheme.warning),
      _StatItem('Organizers',
          '${ev.users.where((u) => u.role.name == 'organizer').length}',
          Icons.edit_calendar_rounded, AppTheme.catSocial),
      _StatItem('Students',
          '${ev.users.where((u) => u.role.name == 'student').length}',
          Icons.school_rounded, AppTheme.catAcademic),
      _StatItem('Active Users', '${ev.totalActiveUsers}',
          Icons.verified_user_rounded, AppTheme.catTech),
      _StatItem('Suspended',
          '${ev.users.where((u) => u.status.name == 'suspended').length}',
          Icons.block_rounded, AppTheme.error),
    ];

    return GridView.count(
      crossAxisCount: 3,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 0.95,
      children: items.map((item) => _StatTile(item: item)).toList(),
    );
  }
}

class _StatItem {
  final String label, value;
  final IconData icon;
  final Color color;
  _StatItem(this.label, this.value, this.icon, this.color);
}

class _StatTile extends StatelessWidget {
  final _StatItem item;
  const _StatTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(item.icon, color: item.color, size: 17),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.value,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.5,
                  )),
              Text(item.label,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// PENDING ALERT
// ─────────────────────────────────────────────────────────────────
class _PendingAlert extends StatelessWidget {
  final int count;
  final VoidCallback onTap;
  const _PendingAlert({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
            AppTheme.warning.withValues(alpha: 0.15),
            AppTheme.warning.withValues(alpha: 0.05),
          ]),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.warning.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.warning.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.pending_actions_rounded,
                  color: AppTheme.warning, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count event${count > 1 ? 's' : ''} awaiting your approval',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppTheme.warning),
                  ),
                  Text('Tap to review now',
                      style: GoogleFonts.poppins(
                          fontSize: 11, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppTheme.warning),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// RSVP TREND LINE CHART
// ─────────────────────────────────────────────────────────────────
class _RsvpTrendCard extends StatelessWidget {
  final List<double> trend;
  final List<String> days;
  const _RsvpTrendCard({required this.trend, required this.days});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total RSVPs',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600, fontSize: 13,
                      color: AppTheme.textSecondary)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.trending_up_rounded,
                        color: AppTheme.success, size: 14),
                    const SizedBox(width: 4),
                    Text('+${((trend.last - trend.first) / trend.first * 100).toStringAsFixed(0)}% this week',
                        style: GoogleFonts.poppins(
                            color: AppTheme.success,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            trend.last.toInt().toString(),
            style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
                letterSpacing: -0.5),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => const FlLine(
                    color: Color(0xFFEEF0F5), strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (v, _) {
                        final i = v.toInt();
                        if (i < 0 || i >= days.length) return const Text('');
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(days[i],
                              style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w500)),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      getTitlesWidget: (v, _) => Text(
                        v.toInt().toString(),
                        style: GoogleFonts.poppins(
                            fontSize: 10, color: AppTheme.textSecondary),
                      ),
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: 6,
                minY: 0,
                maxY: (trend.last * 1.2).ceilToDouble(),
                lineBarsData: [
                  LineChartBarData(
                    spots: trend
                        .asMap()
                        .entries
                        .map((e) => FlSpot(e.key.toDouble(), e.value))
                        .toList(),
                    isCurved: true,
                    curveSmoothness: 0.4,
                    color: AppTheme.accent,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, __, ___, ____) =>
                          FlDotCirclePainter(
                        radius: 4,
                        color: AppTheme.accent,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppTheme.accent.withValues(alpha: 0.2),
                          AppTheme.accent.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// CATEGORY BAR CHART
// ─────────────────────────────────────────────────────────────────
class _CategoryBarCard extends StatelessWidget {
  final Map<String, int> stats;
  const _CategoryBarCard({required this.stats});

  BarChartGroupData _bar(int x, int count, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: count.toDouble(),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [color.withValues(alpha: 0.6), color],
          ),
          width: 28,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          backDrawRodData: BackgroundBarChartRodData(
            show: true, toY: 10,
            color: color.withValues(alpha: 0.07),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cats = ['Academic', 'Sports', 'Social', 'Tech'];
    final colors = [
      AppTheme.catAcademic, AppTheme.catSports,
      AppTheme.catSocial, AppTheme.catTech,
    ];
    final maxY = (stats.values.isEmpty ? 5
        : stats.values.reduce((a, b) => a > b ? a : b) + 2).toDouble();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                      rod.toY.toInt().toString(),
                      GoogleFonts.poppins(
                          color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) {
                        final abbr = ['Acad.', 'Sports', 'Social', 'Tech'];
                        final i = v.toInt();
                        if (i < 0 || i >= abbr.length) return const Text('');
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(abbr[i],
                              style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: colors[i],
                                  fontWeight: FontWeight.w600)),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (v, _) {
                        if (v == v.floorToDouble()) {
                          return Text(v.toInt().toString(),
                              style: GoogleFonts.poppins(
                                  fontSize: 10, color: AppTheme.textSecondary));
                        }
                        return const Text('');
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true, drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => const FlLine(
                      color: Color(0xFFEEF0F5), strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                barGroups: [
                  _bar(0, stats['Academic'] ?? 0, AppTheme.catAcademic),
                  _bar(1, stats['Sports'] ?? 0, AppTheme.catSports),
                  _bar(2, stats['Social'] ?? 0, AppTheme.catSocial),
                  _bar(3, stats['Tech'] ?? 0, AppTheme.catTech),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(cats.length, (i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 10, height: 10,
                  decoration: BoxDecoration(
                    color: colors[i], shape: BoxShape.circle),
                ),
                const SizedBox(width: 5),
                Text(cats[i],
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: AppTheme.textSecondary)),
              ]),
            )),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// DUAL DONUT ROW
// ─────────────────────────────────────────────────────────────────
class _DualDonutRow extends StatelessWidget {
  final EventsProvider ev;
  const _DualDonutRow({required this.ev});

  @override
  Widget build(BuildContext context) {
    final approved = ev.approvedEvents.length;
    final pending = ev.pendingEvents.length;
    final rejected = ev.allEvents.where((e) => e.status == 'rejected').length;

    final students = ev.users.where((u) => u.role.name == 'student').length;
    final organizers = ev.users.where((u) => u.role.name == 'organizer').length;
    final admins = ev.users.where((u) => u.role.name == 'admin').length;

    return Row(
      children: [
        Expanded(
          child: _DonutCard(
            title: 'Event Status',
            sections: [
              _DonutSection('Live', approved, AppTheme.success),
              _DonutSection('Pending', pending, AppTheme.warning),
              if (rejected > 0) _DonutSection('Rejected', rejected, AppTheme.error),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _DonutCard(
            title: 'User Roles',
            sections: [
              _DonutSection('Students', students, AppTheme.catAcademic),
              _DonutSection('Organizers', organizers, AppTheme.catSocial),
              _DonutSection('Admins', admins, AppTheme.catTech),
            ],
          ),
        ),
      ],
    );
  }
}

class _DonutSection {
  final String label;
  final int count;
  final Color color;
  _DonutSection(this.label, this.count, this.color);
}

class _DonutCard extends StatelessWidget {
  final String title;
  final List<_DonutSection> sections;
  const _DonutCard({required this.title, required this.sections});

  @override
  Widget build(BuildContext context) {
    final total = sections.fold(0, (s, e) => s + e.count);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: AppTheme.textSecondary)),
          const SizedBox(height: 12),
          SizedBox(
            height: 110,
            child: total == 0
                ? const Center(child: Text('No data'))
                : PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 28,
                      sections: sections.map((s) => PieChartSectionData(
                        value: s.count.toDouble(),
                        color: s.color,
                        title: s.count > 0 ? '${(s.count / total * 100).round()}%' : '',
                        titleStyle: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        radius: 35,
                      )).toList(),
                    ),
                  ),
          ),
          const SizedBox(height: 10),
          ...sections.map((s) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              Container(
                width: 8, height: 8,
                decoration: BoxDecoration(
                  color: s.color, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 6),
              Text(s.label,
                  style: GoogleFonts.poppins(
                      fontSize: 10, color: AppTheme.textSecondary)),
              const Spacer(),
              Text('${s.count}',
                  style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary)),
            ]),
          )),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// TOP EVENTS
// ─────────────────────────────────────────────────────────────────
class _TopEventsCard extends StatelessWidget {
  final List<Event> events;
  final int maxRsvp;
  const _TopEventsCard({required this.events, required this.maxRsvp});

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Center(
          child: Text('No events yet',
              style: GoogleFonts.poppins(color: AppTheme.textSecondary)),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: events.asMap().entries.map((entry) {
          final i = entry.key;
          final event = entry.value;
          final ratio = maxRsvp > 0 ? event.rsvpCount / maxRsvp : 0.0;
          final catColor = AppTheme.categoryColor(event.category);
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                // Rank
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: i == 0
                        ? AppTheme.warning.withValues(alpha: 0.15)
                        : const Color(0xFFF0F2F8),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Center(
                    child: Text('${i + 1}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: i == 0 ? AppTheme.warning : AppTheme.textSecondary,
                        )),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(event.title,
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                        const SizedBox(width: 8),
                        Text('${event.rsvpCount}',
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: catColor)),
                      ]),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 6,
                          backgroundColor: catColor.withValues(alpha: 0.12),
                          valueColor: AlwaysStoppedAnimation<Color>(catColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// ACTIVITY FEED
// ─────────────────────────────────────────────────────────────────
class _ActivityFeed extends StatelessWidget {
  final List<Map<String, dynamic>> activities;
  const _ActivityFeed({required this.activities});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: activities.asMap().entries.map((entry) {
          final i = entry.key;
          final a = entry.value;
          final color = a['color'] as Color;
          final isLast = i == activities.length - 1;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(a['icon'] as IconData, color: color, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a['text'] as String,
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.textPrimary),
                              maxLines: 2),
                          const SizedBox(height: 2),
                          Text(a['time'] as String,
                              style: GoogleFonts.poppins(
                                  fontSize: 10, color: AppTheme.textHint)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                const Divider(height: 1, indent: 62),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// PROFILE / CHANGE PASSWORD SHEET
// ─────────────────────────────────────────────────────────────────
class _ProfileSheet extends StatefulWidget {
  final AuthProvider auth;
  const _ProfileSheet({required this.auth});

  @override
  State<_ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends State<_ProfileSheet> {
  bool _showChangePass = false;
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure1 = true, _obscure2 = true, _obscure3 = true;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitPassword(BuildContext ctx) async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(ctx);
    final navigator = Navigator.of(ctx);
    final ok = await widget.auth.changePassword(
      _currentCtrl.text,
      _newCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Password changed successfully',
              style: GoogleFonts.poppins()),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(widget.auth.error ?? 'Failed to change password',
              style: GoogleFonts.poppins()),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 36, height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(2)),
              ),

              // Avatar + info
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: Text(
                    widget.auth.currentUser?.initials ?? 'A',
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 22),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(widget.auth.currentUser?.name ?? '',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                      color: AppTheme.textPrimary)),
              const SizedBox(height: 2),
              Text(widget.auth.currentUser?.email ?? '',
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: AppTheme.textSecondary)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Platform Administrator',
                    style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppTheme.accent,
                        fontWeight: FontWeight.w600)),
              ),

              const SizedBox(height: 20),
              const Divider(indent: 20, endIndent: 20),

              // Toggle change password
              if (!_showChangePass) ...[
                _SheetAction(
                  icon: Icons.lock_outline_rounded,
                  label: 'Change Password',
                  color: AppTheme.accent,
                  onTap: () => setState(() => _showChangePass = true),
                ),
                _SheetAction(
                  icon: Icons.logout_rounded,
                  label: 'Sign Out',
                  color: AppTheme.error,
                  onTap: () async {
                    Navigator.pop(context);
                    await widget.auth.logout();
                    if (context.mounted) context.go('/login');
                  },
                ),
              ] else ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Change Password',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppTheme.textPrimary)),
                        const SizedBox(height: 14),
                        _PassField(
                          ctrl: _currentCtrl,
                          label: 'Current Password',
                          obscure: _obscure1,
                          onToggle: () => setState(() => _obscure1 = !_obscure1),
                          validator: (v) => (v == null || v.isEmpty)
                              ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        _PassField(
                          ctrl: _newCtrl,
                          label: 'New Password',
                          obscure: _obscure2,
                          onToggle: () => setState(() => _obscure2 = !_obscure2),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Required';
                            if (v.length < 6) return 'Min 6 characters';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        _PassField(
                          ctrl: _confirmCtrl,
                          label: 'Confirm New Password',
                          obscure: _obscure3,
                          onToggle: () => setState(() => _obscure3 = !_obscure3),
                          validator: (v) => v != _newCtrl.text
                              ? 'Passwords do not match' : null,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    setState(() => _showChangePass = false),
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Consumer<AuthProvider>(
                                builder: (ctx, auth, _) => ElevatedButton(
                                  onPressed: auth.isLoading
                                      ? null
                                      : () => _submitPassword(ctx),
                                  child: auth.isLoading
                                      ? const SizedBox(
                                          width: 18, height: 18,
                                          child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2))
                                      : const Text('Save'),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _SheetAction(
      {required this.icon, required this.label,
       required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(label,
          style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: color,
              fontSize: 14)),
      trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color),
      onTap: onTap,
    );
  }
}

class _PassField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final bool obscure;
  final VoidCallback onToggle;
  final String? Function(String?)? validator;
  const _PassField({
    required this.ctrl, required this.label, required this.obscure,
    required this.onToggle, this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      obscureText: obscure,
      style: GoogleFonts.poppins(fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
        suffixIcon: IconButton(
          icon: Icon(obscure
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined, size: 18),
          onPressed: onToggle,
        ),
      ),
      validator: validator,
    );
  }
}
