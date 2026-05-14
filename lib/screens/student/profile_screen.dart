import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';

// ─────────────────────────────────────────────────────────────────
// PROFILE SCREEN (main tab)
// ─────────────────────────────────────────────────────────────────
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('My Profile',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, fontSize: 18)),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Avatar card ─────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      gradient: AppTheme.accentGradient,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 2),
                    ),
                    child: Center(
                      child: Text(
                        user?.initials ?? '?',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 24,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? '',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? '',
                          style: GoogleFonts.poppins(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            user?.displayRole ?? 'Student',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const PersonalInfoScreen()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25)),
                      ),
                      child: Text(
                        'Edit',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Account section ─────────────────────────────────
            _SectionHeader('Account'),
            const SizedBox(height: 10),
            _MenuCard(items: [
              _MenuItem(
                icon: Icons.person_outline_rounded,
                iconColor: AppTheme.accent,
                label: 'Personal Information',
                subtitle: 'Name, student ID, department',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const PersonalInfoScreen())),
              ),
              _MenuItem(
                icon: Icons.credit_card_rounded,
                iconColor: AppTheme.catSocial,
                label: 'Payment Methods',
                subtitle: 'Cards, mobile money',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const PaymentMethodsScreen())),
              ),
              _MenuItem(
                icon: Icons.confirmation_number_rounded,
                iconColor: AppTheme.success,
                label: 'My Vouchers',
                subtitle: 'Discounts & rewards',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const VouchersScreen())),
                isLast: true,
              ),
            ]),

            const SizedBox(height: 20),

            // ── Support section ─────────────────────────────────
            _SectionHeader('Support'),
            const SizedBox(height: 10),
            _MenuCard(items: [
              _MenuItem(
                icon: Icons.help_outline_rounded,
                iconColor: AppTheme.catTech,
                label: 'Help Center',
                subtitle: 'FAQs and contact support',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const HelpCenterScreen())),
              ),
              _MenuItem(
                icon: Icons.settings_outlined,
                iconColor: AppTheme.textSecondary,
                label: 'Settings',
                subtitle: 'Notifications, preferences',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const SettingsScreen())),
                isLast: true,
              ),
            ]),

            const SizedBox(height: 20),

            // ── Logout ──────────────────────────────────────────
            GestureDetector(
              onTap: () => _confirmLogout(context, auth),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppTheme.error.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: AppTheme.error.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.logout_rounded,
                        color: AppTheme.error, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      'Sign Out',
                      style: GoogleFonts.poppins(
                        color: AppTheme.error,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            Center(
              child: Text(
                'Campus Event App  v1.0.0',
                style: GoogleFonts.poppins(
                    fontSize: 12, color: AppTheme.textHint),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Sign Out',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Are you sure you want to sign out?',
            style: GoogleFonts.poppins(
                fontSize: 14, color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.poppins(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () async {
              Navigator.pop(context);
              await auth.logout();
              if (context.mounted) context.go('/login');
            },
            child: Text('Sign Out',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// SHARED WIDGETS
// ─────────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppTheme.textHint,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(children: items),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  final bool isLast;

  const _MenuItem({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary)),
                      Text(subtitle,
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: AppTheme.textHint, size: 20),
              ],
            ),
          ),
        ),
        if (!isLast)
          const Divider(
              height: 1, indent: 70, endIndent: 16),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// PERSONAL INFO SCREEN
// ─────────────────────────────────────────────────────────────────
class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _phoneCtrl = TextEditingController(text: '+250 788 000 001');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profile updated!', style: GoogleFonts.poppins()),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Personal Information',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Avatar
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: AppTheme.accentGradient,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Center(
                    child: Text(
                      user?.initials ?? '?',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 28,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Read-only info card
              _InfoCard(children: [
                _ReadOnlyRow(
                    label: 'Student ID', value: 'UR/${DateTime.now().year}/00${user?.id ?? '1'}'),
                const Divider(height: 1),
                _ReadOnlyRow(label: 'Email', value: user?.email ?? ''),
                const Divider(height: 1),
                _ReadOnlyRow(
                    label: 'Department', value: 'Computer Science'),
                const Divider(height: 1),
                _ReadOnlyRow(label: 'Year', value: 'Year 3, Semester 2'),
                const Divider(height: 1),
                _ReadOnlyRow(label: 'Role', value: user?.displayRole ?? ''),
              ]),

              const SizedBox(height: 20),

              // Editable fields
              _FieldLabel('Full Name'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              _FieldLabel('Phone Number'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.phone_outlined, size: 20),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppTheme.accentGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.5))
                        : Text('Save Changes',
                            style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 15)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(children: children),
    );
  }
}

class _ReadOnlyRow extends StatelessWidget {
  final String label;
  final String value;
  const _ReadOnlyRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppTheme.textHint)),
          ),
          Expanded(
            child: Text(value,
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary)),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(label,
          style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// PAYMENT METHODS SCREEN
// ─────────────────────────────────────────────────────────────────
class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final List<_PaymentCard> _cards = [
    _PaymentCard(
      type: 'visa',
      last4: '4242',
      holder: 'Cyuzuzo Jean',
      expiry: '08/27',
      isDefault: true,
    ),
    _PaymentCard(
      type: 'mtn',
      last4: '0786',
      holder: 'MTN Mobile Money',
      expiry: '—',
    ),
  ];

  void _simulatePay(_PaymentCard card) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.check_circle_rounded,
                  color: AppTheme.success, size: 20),
            ),
            const SizedBox(width: 10),
            Text('Payment Simulated',
                style:
                    GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('This is a demo. In the real app, a payment of RWF 5,000 would be charged to:',
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppTheme.textSecondary)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F2F8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(_cardIcon(card.type), style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Text('•••• ${card.last4}',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Got it', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _addCard() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddCardSheet(
        onAdd: (card) => setState(() => _cards.add(card)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Payment Methods',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18)),
        actions: [
          TextButton.icon(
            onPressed: _addCard,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text('Add', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Cards
          ..._cards.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _PaymentCardWidget(
                  card: e.value,
                  onPay: () => _simulatePay(e.value),
                  onSetDefault: () => setState(() {
                    for (final c in _cards) {
                      c.isDefault = false;
                    }
                    _cards[e.key].isDefault = true;
                  }),
                  onRemove: e.value.isDefault
                      ? null
                      : () => setState(() => _cards.removeAt(e.key)),
                ),
              )),

          const SizedBox(height: 8),
          // Add button row
          OutlinedButton.icon(
            onPressed: _addCard,
            icon: const Icon(Icons.add_rounded),
            label: Text('Add Payment Method',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),

          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.accentLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_rounded,
                    color: AppTheme.accent, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Payments are encrypted and secure. This is a demo simulation.',
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppTheme.accent),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentCard {
  final String type; // 'visa' | 'mastercard' | 'mtn'
  final String last4;
  final String holder;
  final String expiry;
  bool isDefault;

  _PaymentCard({
    required this.type,
    required this.last4,
    required this.holder,
    required this.expiry,
    this.isDefault = false,
  });
}

String _cardIcon(String type) {
  switch (type) {
    case 'visa':
      return '💳';
    case 'mastercard':
      return '🔴';
    case 'mtn':
      return '📱';
    default:
      return '💳';
  }
}

String _cardTypeName(String type) {
  switch (type) {
    case 'visa':
      return 'Visa';
    case 'mastercard':
      return 'Mastercard';
    case 'mtn':
      return 'MTN MoMo';
    default:
      return 'Card';
  }
}

Color _cardColor(String type) {
  switch (type) {
    case 'visa':
      return const Color(0xFF1A1F71);
    case 'mastercard':
      return const Color(0xFFEB001B);
    case 'mtn':
      return const Color(0xFFFFCC00);
    default:
      return AppTheme.accent;
  }
}

class _PaymentCardWidget extends StatelessWidget {
  final _PaymentCard card;
  final VoidCallback onPay;
  final VoidCallback onSetDefault;
  final VoidCallback? onRemove;

  const _PaymentCardWidget({
    required this.card,
    required this.onPay,
    required this.onSetDefault,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isMtn = card.type == 'mtn';
    final bgColor = _cardColor(card.type);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isMtn
              ? [const Color(0xFFFFCC00), const Color(0xFFFF9500)]
              : [bgColor, bgColor.withValues(alpha: 0.8)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: bgColor.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_cardTypeName(card.type),
                  style: GoogleFonts.poppins(
                    color: isMtn ? Colors.black87 : Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  )),
              Row(
                children: [
                  if (card.isDefault)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('Default',
                          style: GoogleFonts.poppins(
                            color: isMtn ? Colors.black87 : Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          )),
                    ),
                  const SizedBox(width: 6),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert_rounded,
                        color: isMtn ? Colors.black54 : Colors.white70,
                        size: 20),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    itemBuilder: (_) => [
                      if (!card.isDefault)
                        PopupMenuItem(
                          value: 'default',
                          child: Row(children: [
                            const Icon(Icons.star_rounded,
                                size: 18, color: AppTheme.warning),
                            const SizedBox(width: 8),
                            Text('Set as Default',
                                style: GoogleFonts.poppins(fontSize: 13)),
                          ]),
                        ),
                      if (onRemove != null)
                        PopupMenuItem(
                          value: 'remove',
                          child: Row(children: [
                            const Icon(Icons.delete_outline_rounded,
                                size: 18, color: AppTheme.error),
                            const SizedBox(width: 8),
                            Text('Remove',
                                style: GoogleFonts.poppins(
                                    fontSize: 13, color: AppTheme.error)),
                          ]),
                        ),
                    ],
                    onSelected: (v) {
                      if (v == 'default') onSetDefault();
                      if (v == 'remove') onRemove?.call();
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            '•••• •••• •••• ${card.last4}',
            style: GoogleFonts.poppins(
              color: isMtn ? Colors.black87 : Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CARD HOLDER',
                      style: GoogleFonts.poppins(
                          fontSize: 9,
                          color: isMtn
                              ? Colors.black45
                              : Colors.white.withValues(alpha: 0.6))),
                  Text(card.holder,
                      style: GoogleFonts.poppins(
                          color: isMtn ? Colors.black87 : Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ],
              ),
              if (card.expiry != '—')
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('EXPIRES',
                        style: GoogleFonts.poppins(
                            fontSize: 9,
                            color: isMtn
                                ? Colors.black45
                                : Colors.white.withValues(alpha: 0.6))),
                    Text(card.expiry,
                        style: GoogleFonts.poppins(
                            color: isMtn ? Colors.black87 : Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              GestureDetector(
                onTap: onPay,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.4)),
                  ),
                  child: Text('Pay',
                      style: GoogleFonts.poppins(
                        color: isMtn ? Colors.black87 : Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      )),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddCardSheet extends StatefulWidget {
  final Function(_PaymentCard) onAdd;
  const _AddCardSheet({required this.onAdd});

  @override
  State<_AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<_AddCardSheet> {
  final _numberCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();
  String _type = 'visa';
  bool _adding = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _numberCtrl.dispose();
    _nameCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _adding = true);
    await Future.delayed(const Duration(milliseconds: 900));
    final last4 = _numberCtrl.text.replaceAll(' ', '').substring(
        max(0, _numberCtrl.text.replaceAll(' ', '').length - 4));
    widget.onAdd(_PaymentCard(
      type: _type,
      last4: last4,
      holder: _nameCtrl.text.trim(),
      expiry: _expiryCtrl.text.trim(),
    ));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text('Add Payment Method',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700, fontSize: 17)),
              const SizedBox(height: 16),
              // Type selector
              Row(
                children: [
                  _TypeChip(label: 'Visa', value: 'visa', selected: _type, onTap: (v) => setState(() => _type = v)),
                  const SizedBox(width: 8),
                  _TypeChip(label: 'Mastercard', value: 'mastercard', selected: _type, onTap: (v) => setState(() => _type = v)),
                  const SizedBox(width: 8),
                  _TypeChip(label: 'MTN MoMo', value: 'mtn', selected: _type, onTap: (v) => setState(() => _type = v)),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _numberCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  _CardNumberFormatter(),
                ],
                decoration: const InputDecoration(
                  labelText: 'Card / Account Number',
                  prefixIcon: Icon(Icons.credit_card_rounded, size: 20),
                ),
                validator: (v) => (v == null || v.replaceAll(' ', '').length < 12)
                    ? 'Enter a valid number'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Card Holder Name',
                  prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _expiryCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        _ExpiryFormatter(),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'MM/YY',
                        prefixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                      ),
                      validator: (v) =>
                          (v == null || v.length < 5) ? 'Invalid' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _cvvCtrl,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 3,
                      decoration: const InputDecoration(
                        labelText: 'CVV',
                        prefixIcon: Icon(Icons.lock_outline_rounded, size: 18),
                        counterText: '',
                      ),
                      validator: (v) =>
                          (v == null || v.length < 3) ? 'Invalid' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppTheme.accentGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    onPressed: _adding ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _adding
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.5))
                        : Text('Add Card',
                            style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 15)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final String value;
  final String selected;
  final Function(String) onTap;

  const _TypeChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selected;
    return GestureDetector(
      onTap: () => onTap(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accent : const Color(0xFFF0F2F8),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: isSelected ? AppTheme.accent : const Color(0xFFEEF0F5)),
        ),
        child: Text(label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppTheme.textSecondary,
            )),
      ),
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue old, TextEditingValue newVal) {
    final digits = newVal.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length && i < 16; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length));
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue old, TextEditingValue newVal) {
    final digits = newVal.text.replaceAll('/', '');
    if (digits.length > 4) {
      return old;
    }
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 2) buffer.write('/');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length));
  }
}

// ─────────────────────────────────────────────────────────────────
// VOUCHERS SCREEN
// ─────────────────────────────────────────────────────────────────
class VouchersScreen extends StatelessWidget {
  const VouchersScreen({super.key});

  static final List<Map<String, dynamic>> _vouchers = [
    {
      'code': 'CAMPUS20',
      'title': '20% Off Campus Café',
      'desc': 'Valid on any food or drink order at the Campus Café.',
      'expiry': 'Expires May 31, 2026',
      'color': AppTheme.catSocial,
      'icon': Icons.local_cafe_rounded,
      'used': false,
    },
    {
      'code': 'EVENT50',
      'title': '50% Off Event Ticket',
      'desc': 'Half price on your next RSVP with a paid entry event.',
      'expiry': 'Expires Jun 15, 2026',
      'color': AppTheme.accent,
      'icon': Icons.confirmation_number_rounded,
      'used': false,
    },
    {
      'code': 'PRINT10',
      'title': '10 Free Print Pages',
      'desc': 'Redeem at the Main Library print station.',
      'expiry': 'Expires Jun 30, 2026',
      'color': AppTheme.catTech,
      'icon': Icons.print_rounded,
      'used': false,
    },
    {
      'code': 'SPORT15',
      'title': '15% Off Sports Shop',
      'desc': 'Discount on any item at the UR Sports Store.',
      'expiry': 'Expires Jul 01, 2026',
      'color': AppTheme.catSports,
      'icon': Icons.sports_soccer_rounded,
      'used': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('My Vouchers',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18)),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _vouchers.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final v = _vouchers[i];
          final used = v['used'] as bool;
          final color = v['color'] as Color;
          return Opacity(
            opacity: used ? 0.5 : 1.0,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(18),
                boxShadow: used ? [] : AppTheme.cardShadow,
              ),
              child: Row(
                children: [
                  // Color strip + icon
                  Container(
                    width: 72,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(18),
                        bottomLeft: Radius.circular(18),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(v['icon'] as IconData,
                            color: color, size: 28),
                      ],
                    ),
                  ),
                  // Dashed separator
                  Column(
                    children: List.generate(
                        6,
                        (_) => Container(
                              width: 1,
                              height: 8,
                              margin: const EdgeInsets.symmetric(vertical: 2),
                              color: const Color(0xFFE2E8F0),
                            )),
                  ),
                  // Content
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(v['title'] as String,
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: AppTheme.textPrimary)),
                              ),
                              if (used)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppTheme.textHint
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text('Used',
                                      style: GoogleFonts.poppins(
                                          fontSize: 10,
                                          color: AppTheme.textHint,
                                          fontWeight: FontWeight.w600)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(v['desc'] as String,
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: color.withValues(alpha: 0.25),
                                      style: BorderStyle.solid),
                                ),
                                child: Text(v['code'] as String,
                                    style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: color,
                                        letterSpacing: 1)),
                              ),
                              if (!used)
                                GestureDetector(
                                  onTap: () => _showQr(
                                      context, v['code'] as String, color),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: color,
                                      borderRadius:
                                          BorderRadius.circular(20),
                                    ),
                                    child: Text('Use Now',
                                        style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white)),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(v['expiry'] as String,
                              style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AppTheme.textHint)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showQr(BuildContext context, String code, Color color) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Voucher QR Code',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: color.withValues(alpha: 0.3), width: 2),
              ),
              child: Icon(Icons.qr_code_2_rounded, size: 110, color: color),
            ),
            const SizedBox(height: 14),
            Text(code,
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                    letterSpacing: 3,
                    color: color)),
            const SizedBox(height: 6),
            Text('Show this to the cashier to redeem your voucher.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                    fontSize: 12, color: AppTheme.textSecondary)),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Done',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// HELP CENTER SCREEN
// ─────────────────────────────────────────────────────────────────
class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  int? _expanded;

  static const _faqs = [
    {
      'q': 'How do I RSVP to an event?',
      'a': 'Open any event and tap the "RSVP to Event" button at the bottom of the screen. You\'ll see a confirmation and the attendee count will update.',
    },
    {
      'q': 'What does RSVP mean?',
      'a': 'RSVP comes from the French phrase "Répondez s\'il vous plaît," which means "Please respond." It simply means confirming that you will attend an event.',
    },
    {
      'q': 'Can I save events to view offline?',
      'a': 'Yes! Tap the bookmark icon on any event to save it locally. Saved events are available in My Events → Saved, even without an internet connection.',
    },
    {
      'q': 'How do I cancel my RSVP?',
      'a': 'Open the event you RSVP\'d to and tap the "RSVP\'d — Cancel" button. Your spot will be released.',
    },
    {
      'q': 'How are events approved?',
      'a': 'Events submitted by organizers go through an admin review process before they appear on the platform. This ensures quality and relevance.',
    },
    {
      'q': 'How do I use a voucher?',
      'a': 'Go to Profile → My Vouchers, find the voucher you want to use, and tap "Use Now." Show the QR code to the relevant vendor.',
    },
    {
      'q': 'I forgot my password. What do I do?',
      'a': 'On the login screen, tap "Forgot Password" and follow the instructions. A reset link will be sent to your registered email.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Help Center',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Contact card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppTheme.accentGradient,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.support_agent_rounded,
                        color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Contact Support',
                            style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15)),
                        Text('support@ur.ac.rw',
                            style: GoogleFonts.poppins(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 12)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('Email',
                        style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            Text('Frequently Asked Questions',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                children: _faqs.asMap().entries.map((e) {
                  final i = e.key;
                  final faq = e.value;
                  final isExpanded = _expanded == i;
                  return Column(
                    children: [
                      InkWell(
                        onTap: () => setState(
                            () => _expanded = isExpanded ? null : i),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(faq['q']!,
                                    style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: isExpanded
                                            ? AppTheme.accent
                                            : AppTheme.textPrimary)),
                              ),
                              Icon(
                                isExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                color: isExpanded
                                    ? AppTheme.accent
                                    : AppTheme.textHint,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (isExpanded)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                          child: Text(faq['a']!,
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary,
                                  height: 1.6)),
                        ),
                      if (i < _faqs.length - 1)
                        const Divider(height: 1, indent: 16),
                    ],
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 20),
            Center(
              child: Text('Campus Event App — UR, 2026',
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppTheme.textHint)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// SETTINGS SCREEN
// ─────────────────────────────────────────────────────────────────
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushEvents = true;
  bool _pushRsvp = true;
  bool _emailDigest = false;
  bool _emailReminders = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Settings',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notifications
            const _SectionHeader('Notifications'),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                children: [
                  _ToggleTile(
                    icon: Icons.event_available_rounded,
                    iconColor: AppTheme.accent,
                    label: 'New Event Alerts',
                    subtitle: 'Get notified when new events are posted',
                    value: _pushEvents,
                    onChanged: (v) => setState(() => _pushEvents = v),
                  ),
                  const Divider(height: 1, indent: 70),
                  _ToggleTile(
                    icon: Icons.how_to_reg_rounded,
                    iconColor: AppTheme.success,
                    label: 'RSVP Reminders',
                    subtitle: '24 hours before events you\'ve RSVP\'d to',
                    value: _pushRsvp,
                    onChanged: (v) => setState(() => _pushRsvp = v),
                    isLast: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            const _SectionHeader('Email'),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                children: [
                  _ToggleTile(
                    icon: Icons.mail_outline_rounded,
                    iconColor: AppTheme.catSocial,
                    label: 'Weekly Digest',
                    subtitle: 'A summary of upcoming events every Monday',
                    value: _emailDigest,
                    onChanged: (v) => setState(() => _emailDigest = v),
                  ),
                  const Divider(height: 1, indent: 70),
                  _ToggleTile(
                    icon: Icons.notifications_active_rounded,
                    iconColor: AppTheme.warning,
                    label: 'Event Reminders',
                    subtitle: 'Email reminder 1 hour before your events',
                    value: _emailReminders,
                    onChanged: (v) => setState(() => _emailReminders = v),
                    isLast: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            const _SectionHeader('General'),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                children: [
                  _InfoTile(
                    icon: Icons.language_rounded,
                    iconColor: AppTheme.catTech,
                    label: 'Language',
                    value: 'English',
                  ),
                  const Divider(height: 1, indent: 70),
                  _InfoTile(
                    icon: Icons.info_outline_rounded,
                    iconColor: AppTheme.textSecondary,
                    label: 'App Version',
                    value: '1.0.0',
                    isLast: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            // Clear cache button
            OutlinedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text('Cache cleared', style: GoogleFonts.poppins()),
                  backgroundColor: AppTheme.success,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              icon: const Icon(Icons.cleaning_services_rounded, size: 18),
              label: Text('Clear Cache',
                  style:
                      GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                minimumSize: const Size(double.infinity, 0),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isLast;

  const _ToggleTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary)),
                Text(subtitle,
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppTheme.accent,
            activeTrackColor: AppTheme.accentLight,
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final bool isLast;

  const _InfoTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
              child: Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary))),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 13, color: AppTheme.textSecondary)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded,
              color: AppTheme.textHint, size: 18),
        ],
      ),
    );
  }
}
