import 'package:flutter/material.dart';
import 'student_dashboard.dart';
import 'hackathons_screen.dart';
import 'teams_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

// ── Dark palette (shared) ─────────────────────────────────────────────────────
const _kBg      = Color(0xFF0F172A);
const _kSurface = Color(0xFF1E293B);
const _kBorder  = Color(0xFF334155);
const _kPurple  = Color(0xFF8B5CF6);
const _kT2      = Color(0xFF94A3B8);

class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;

  static const _screens = [
    StudentDashboard(),
    HackathonsScreen(),
    TeamsScreen(),
    NotificationsScreen(),
    StudentProfileScreen(),
  ];

  static const _navItems = [
    _NavItem(icon: Icons.home_outlined,      activeIcon: Icons.home_rounded,          label: 'Home'),
    _NavItem(icon: Icons.explore_outlined,   activeIcon: Icons.explore_rounded,       label: 'Events'),
    _NavItem(icon: Icons.group_outlined,     activeIcon: Icons.group_rounded,         label: 'Teams'),
    _NavItem(icon: Icons.notifications_outlined, activeIcon: Icons.notifications_rounded, label: 'Alerts'),
    _NavItem(icon: Icons.person_outline,     activeIcon: Icons.person_rounded,        label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _DarkNavBar(
        currentIndex: _currentIndex,
        items: _navItems,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

// ── Nav Item data class ───────────────────────────────────────────────────────
class _NavItem {
  final IconData icon, activeIcon;
  final String label;
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
}

// ── Dark Bottom Nav Bar ───────────────────────────────────────────────────────
class _DarkNavBar extends StatelessWidget {
  final int currentIndex;
  final List<_NavItem> items;
  final ValueChanged<int> onTap;

  const _DarkNavBar({
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _kSurface,
        border: const Border(top: BorderSide(color: _kBorder, width: 1)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              final isActive = i == currentIndex;
              return _NavBarItem(
                item: item,
                isActive: isActive,
                onTap: () => onTap(i),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final _NavItem item;
  final bool isActive;
  final VoidCallback onTap;

  const _NavBarItem({required this.item, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(horizontal: isActive ? 18 : 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: isActive
            ? const LinearGradient(
                colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
          color: isActive ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isActive
            ? [BoxShadow(color: _kPurple.withOpacity(0.35), blurRadius: 12, offset: const Offset(0, 4))]
            : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? item.activeIcon : item.icon,
              size: 22,
              color: isActive ? Colors.white : _kT2,
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              child: isActive
                ? Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Text(
                      item.label,
                      style: const TextStyle(
                        color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  )
                : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
