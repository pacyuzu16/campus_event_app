import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/events_provider.dart';
import '../../theme/app_theme.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _searchCtrl = TextEditingController();
  String _search = '';
  UserRole? _filterRole;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EventsProvider>().loadUsers();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<UserModel> _filtered(List<UserModel> users) {
    var list = users;
    if (_filterRole != null) {
      list = list.where((u) => u.role == _filterRole).toList();
    }
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list
          .where((u) =>
              u.name.toLowerCase().contains(q) ||
              u.email.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventsProvider>();
    final filtered = _filtered(provider.users);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'User Management',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${filtered.length} users',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppTheme.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & filter
          Container(
            color: AppTheme.surface,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Search by name or email...',
                    prefixIcon: const Icon(Icons.search_rounded,
                        size: 20, color: AppTheme.textHint),
                    suffixIcon: _search.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _search = '');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                // Role filter chips
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _RoleChip(
                        label: 'All',
                        isSelected: _filterRole == null,
                        onTap: () => setState(() => _filterRole = null),
                        color: AppTheme.accent,
                      ),
                      const SizedBox(width: 8),
                      _RoleChip(
                        label: 'Students',
                        isSelected: _filterRole == UserRole.student,
                        onTap: () => setState(() => _filterRole =
                            _filterRole == UserRole.student
                                ? null
                                : UserRole.student),
                        color: AppTheme.catAcademic,
                      ),
                      const SizedBox(width: 8),
                      _RoleChip(
                        label: 'Organizers',
                        isSelected: _filterRole == UserRole.organizer,
                        onTap: () => setState(() => _filterRole =
                            _filterRole == UserRole.organizer
                                ? null
                                : UserRole.organizer),
                        color: AppTheme.catSocial,
                      ),
                      const SizedBox(width: 8),
                      _RoleChip(
                        label: 'Admins',
                        isSelected: _filterRole == UserRole.admin,
                        onTap: () => setState(() => _filterRole =
                            _filterRole == UserRole.admin
                                ? null
                                : UserRole.admin),
                        color: AppTheme.catTech,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // List
          Expanded(
            child: provider.isUsersLoading
                ? const Center(
                    child: CircularProgressIndicator(
                        color: AppTheme.accent, strokeWidth: 2.5))
                : filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: AppTheme.accentLight,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(Icons.people_outline,
                                  color: AppTheme.accent, size: 36),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No users found',
                              style: GoogleFonts.poppins(
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                        itemCount: filtered.length,
                        itemBuilder: (context, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _UserTile(
                            user: filtered[i],
                            provider: provider,
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final UserModel user;
  final EventsProvider provider;
  const _UserTile({required this.user, required this.provider});

  Color get _roleColor {
    switch (user.role) {
      case UserRole.student:
        return AppTheme.catAcademic;
      case UserRole.organizer:
        return AppTheme.catSocial;
      case UserRole.admin:
        return AppTheme.catTech;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSuspended = user.status == UserStatus.suspended;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppTheme.cardShadow,
        border: isSuspended
            ? Border.all(color: AppTheme.error.withValues(alpha: 0.2))
            : null,
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _roleColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Center(
              child: Text(
                user.initials,
                style: GoogleFonts.poppins(
                  color: _roleColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        user.name,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppTheme.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isSuspended)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Suspended',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: AppTheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: _roleColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    user.displayRole,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: _roleColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Actions menu
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded,
                color: AppTheme.textSecondary, size: 20),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            onSelected: (action) =>
                _handleAction(context, action, provider),
            itemBuilder: (_) => [
              if (!isSuspended)
                PopupMenuItem(
                  value: 'suspend',
                  child: Row(
                    children: [
                      const Icon(Icons.block_rounded,
                          size: 18, color: AppTheme.warning),
                      const SizedBox(width: 10),
                      Text('Suspend User',
                          style: GoogleFonts.poppins(fontSize: 13)),
                    ],
                  ),
                )
              else
                PopupMenuItem(
                  value: 'reinstate',
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline,
                          size: 18, color: AppTheme.success),
                      const SizedBox(width: 10),
                      Text('Reinstate User',
                          style: GoogleFonts.poppins(fontSize: 13)),
                    ],
                  ),
                ),
              PopupMenuItem(
                value: 'remove',
                child: Row(
                  children: [
                    const Icon(Icons.delete_outline,
                        size: 18, color: AppTheme.error),
                    const SizedBox(width: 10),
                    Text('Remove User',
                        style: GoogleFonts.poppins(
                            fontSize: 13, color: AppTheme.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleAction(
      BuildContext context, String action, EventsProvider provider) {
    if (action == 'suspend') {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18)),
          title: Text('Suspend User',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          content: Text('Suspend ${user.name}?',
              style: GoogleFonts.poppins(fontSize: 14)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.warning),
              onPressed: () async {
                Navigator.pop(context);
                await provider.suspendUser(user.id);
              },
              child: const Text('Suspend'),
            ),
          ],
        ),
      );
    } else if (action == 'reinstate') {
      provider.reinstateUser(user.id);
    } else if (action == 'remove') {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18)),
          title: Text('Remove User',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          content: Text(
            'Permanently remove ${user.name}? This action cannot be undone.',
            style: GoogleFonts.poppins(fontSize: 14),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
              onPressed: () async {
                Navigator.pop(context);
                await provider.removeUser(user.id);
              },
              child: const Text('Remove'),
            ),
          ],
        ),
      );
    }
  }
}

class _RoleChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;
  const _RoleChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            color: isSelected ? Colors.white : color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
