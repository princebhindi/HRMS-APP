import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _username = '';
  String _empId = '';
  Map<String, dynamic>? _stats;
  Map<String, dynamic>? _todayAttendance;
  bool _punching = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    _username = await AuthService.getUsername() ?? '';
    _empId = await AuthService.getEmpId() ?? '';
    if (_empId.isNotEmpty) {
      try {
        final res = await ApiService.getEmployeeStats(_empId);
        if (res['sucess'] == true) {
          _stats = res['data'];
        }
      } catch (_) {}

      try {
        final attRes = await ApiService.getAttendance();
        if (attRes['sucess'] == true && attRes['data'] != null) {
          final list = attRes['data'] as List;
          final todayStr = DateTime.now().toIso8601String().substring(0, 10);
          
          dynamic todayItem;
          for (final item in list) {
            if (item['date']?.toString().startsWith(todayStr) == true) {
              todayItem = item;
              break;
            }
          }
          
          _todayAttendance = todayItem != null ? Map<String, dynamic>.from(todayItem) : null;
        } else {
          _todayAttendance = null;
        }
      } catch (_) {
        _todayAttendance = null;
      }
    }
    setState(() => _isLoading = false);
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 18) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildOverviewTab(),
          _buildAttendanceTab(),
          _buildLeavesTab(),
          _buildProfileTab(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, -4),
          )
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        selectedItemColor: const Color(0xFF6366F1),
        unselectedItemColor: const Color(0xFF94A3B8),
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedLabelStyle: GoogleFonts.inter(
            fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 11),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded), label: 'Overview'),
          BottomNavigationBarItem(
              icon: Icon(Icons.check_circle_outline_rounded),
              label: 'Attendance'),
          BottomNavigationBarItem(
              icon: Icon(Icons.event_note_rounded), label: 'Leaves'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
        ],
      ),
    );
  }

  // ── OVERVIEW TAB ──────────────────────────────────────────
  Widget _buildOverviewTab() {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 160,
          pinned: true,
          backgroundColor: const Color(0xFF1E1B4B),
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${_getGreeting()}, $_username 👋',
                    style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Here\'s your work snapshot',
                    style: GoogleFonts.inter(
                        color: const Color(0xFFA5B4FC), fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_rounded, color: Colors.white),
              onPressed: _logout,
              tooltip: 'Logout',
            )
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: _isLoading
              ? const SliverToBoxAdapter(
                  child: Center(
                      child: Padding(
                  padding: EdgeInsets.only(top: 60),
                  child: CircularProgressIndicator(
                      color: Color(0xFF6366F1)),
                )))
              : SliverList(
                  delegate: SliverChildListDelegate([
                    _buildPunchCard(),
                    const SizedBox(height: 20),
                    _statsGrid(),
                    const SizedBox(height: 20),
                    _secondaryCards(),
                    const SizedBox(height: 20),
                    _quickActionsSection(),
                    const SizedBox(height: 20),
                  ]),
                ),
        ),
      ],
    );
  }

  Widget _statsGrid() {
    final cards = [
      _StatCard(
          label: 'Days Present',
          value: '${_stats?['employeeTotalPresentDaysCount'] ?? '--'}',
          sub: 'This month',
          icon: '📅',
          color: const Color(0xFF10B981)),
      _StatCard(
          label: 'Leaves Taken',
          value: '${_stats?['employeeLeaveCount'] ?? '--'}',
          sub: 'Total approved',
          icon: '📋',
          color: const Color(0xFFF59E0B)),
      _StatCard(
          label: 'Pending Requests',
          value: '${_stats?['pendingLeaveRequests'] ?? '--'}',
          sub: 'Awaiting approval',
          icon: '⏳',
          color: const Color(0xFF3B82F6)),
      _StatCard(
          label: 'Last Salary',
          value: '₹${_stats?['lastMonthsNetSalary'] ?? '--'}',
          sub: 'Previous month',
          icon: '💰',
          color: const Color(0xFF8B5CF6)),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.25,
      children: cards
          .map((c) => _buildStatCard(c.label, c.value, c.sub, c.icon, c.color))
          .toList(),
    );
  }

  Widget _buildStatCard(
      String label, String value, String sub, String icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(icon, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 40), // Spacing replacing Spacer
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                )
              ],
            ),
            const SizedBox(height: 12),
            Text(value,
                style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A)),
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(label,
                style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF475569)),
                overflow: TextOverflow.ellipsis),
            Text(sub,
                style: GoogleFonts.inter(
                    fontSize: 10, color: const Color(0xFF94A3B8)),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _secondaryCards() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _infoCard('⏰ Working Hrs',
              '${_stats?['averageWorkingHours'] ?? '--'} hrs', 'Avg/day'),
          const SizedBox(width: 12),
          _infoCard('🌅 Late Check-ins',
              '${_stats?['employeeLateCheckinsCount'] ?? '--'}',
              'This month',
              valueColor: const Color(0xFFF59E0B)),
          const SizedBox(width: 12),
          _infoCard('📆 Rem. Leaves',
              '${_stats?['remainingLeaves'] ?? '--'}', 'Available',
              valueColor: const Color(0xFF10B981)),
        ],
      ),
    );
  }

  Widget _infoCard(String title, String value, String sub,
      {Color valueColor = const Color(0xFF0F172A)}) {
    return SizedBox(
      width: 120,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title,
                style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF475569)),
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Text(value,
                style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: valueColor),
                overflow: TextOverflow.ellipsis),
            Text(sub,
                style: GoogleFonts.inter(
                    fontSize: 10, color: const Color(0xFF94A3B8)),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _quickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions',
            style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A))),
        const SizedBox(height: 12),
        Row(
          children: [
            _quickAction('📊', 'Attendance', () => setState(() => _selectedIndex = 1)),
            const SizedBox(width: 12),
            _quickAction('📝', 'Leaves', () => setState(() => _selectedIndex = 2)),
            const SizedBox(width: 12),
            _quickAction('👤', 'Profile', () => setState(() => _selectedIndex = 3)),
          ],
        ),
      ],
    );
  }

  Widget _quickAction(String icon, String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              Text(icon, style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 6),
              Text(label,
                  style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF475569))),
            ],
          ),
        ),
      ),
    );
  }

  // ── ATTENDANCE TAB ────────────────────────────────────────
  Widget _buildAttendanceTab() => _FetchListTab(
        title: 'My Attendance',
        icon: Icons.check_circle_outline_rounded,
        fetcher: ApiService.getAttendance,
        itemBuilder: (item) => _attendanceItem(item),
      );

  Widget _attendanceItem(Map<String, dynamic> item) {
    final status = item['status'] ?? '';
    Color statusColor;
    if (status == 'Present') {
      statusColor = const Color(0xFF10B981);
    } else if (status == 'Late') {
      statusColor = const Color(0xFFF59E0B);
    } else {
      statusColor = const Color(0xFFF87171);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.check_circle_outline_rounded,
                color: statusColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['date']?.toString().substring(0, 10) ?? '--',
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: const Color(0xFF0F172A))),
                const SizedBox(height: 2),
                Text(
                    'In: ${item['checkInTime'] ?? '--'}  |  Out: ${item['checkOutTime'] ?? '--'}',
                    style: GoogleFonts.inter(
                        fontSize: 12, color: const Color(0xFF64748B))),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(status,
                style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusColor)),
          ),
        ],
      ),
    );
  }

  // ── LEAVES TAB ────────────────────────────────────────────
  Widget _buildLeavesTab() => _FetchListTab(
        title: 'My Leaves',
        icon: Icons.event_note_rounded,
        fetcher: ApiService.getLeaves,
        itemBuilder: (item) => _leaveItem(item),
      );

  Widget _leaveItem(Map<String, dynamic> item) {
    final isPending = item['isPending'] == true;
    final isApproved = item['isApproved'] == true;
    final statusLabel = isPending ? 'Pending' : (isApproved ? 'Approved' : 'Rejected');
    final statusColor = isPending
        ? const Color(0xFFF59E0B)
        : (isApproved ? const Color(0xFF10B981) : const Color(0xFFF87171));

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.event_note_rounded,
                color: Color(0xFF6366F1), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['leaveType'] ?? 'Leave',
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: const Color(0xFF0F172A))),
                const SizedBox(height: 2),
                Text(item['reason'] ?? '',
                    style: GoogleFonts.inter(
                        fontSize: 12, color: const Color(0xFF64748B)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(statusLabel,
                style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusColor)),
          ),
        ],
      ),
    );
  }

  // ── PROFILE TAB ───────────────────────────────────────────
  Widget _buildProfileTab() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFF3B82F6)]),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Center(
                child: Text(
                  _username.isNotEmpty
                      ? _username.substring(0, 1).toUpperCase()
                      : 'E',
                  style: GoogleFonts.outfit(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(_username,
                style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A))),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Employee',
                  style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF6366F1))),
            ),
            const SizedBox(height: 32),
            _profileInfoRow(Icons.badge_outlined, 'Employee ID', _empId),
            const Divider(height: 24, color: Color(0xFFE2E8F0)),
            _profileInfoRow(Icons.work_outline_rounded, 'Role', 'Employee'),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded,
                    color: Color(0xFFEF4444)),
                label: Text('Logout',
                    style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFEF4444))),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFEF4444)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _profileInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF6366F1)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: GoogleFonts.inter(
                      fontSize: 11, color: const Color(0xFF94A3B8))),
              Text(value,
                  style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0F172A)),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildPunchCard() {
    final hasPunchedIn = _todayAttendance != null;
    final hasPunchedOut = _todayAttendance != null && _todayAttendance!['checkOutTime'] != null;

    String cardText = "You haven't punched in today.";
    String buttonText = "Punch In";
    Color buttonColor = const Color(0xFF6366F1);
    IconData buttonIcon = Icons.login_rounded;

    if (hasPunchedIn) {
      final checkInStr = _todayAttendance!['checkInTime']?.toString() ?? '';
      String formattedCheckIn = '';
      try {
        final dt = DateTime.parse(checkInStr).toLocal();
        formattedCheckIn = "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
      } catch (_) {
        formattedCheckIn = checkInStr.length > 16 ? checkInStr.substring(11, 16) : checkInStr;
      }
      
      if (hasPunchedOut) {
        final checkOutStr = _todayAttendance!['checkOutTime']?.toString() ?? '';
        String formattedCheckOut = '';
        try {
          final dt = DateTime.parse(checkOutStr).toLocal();
          formattedCheckOut = "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
        } catch (_) {
          formattedCheckOut = checkOutStr.length > 16 ? checkOutStr.substring(11, 16) : checkOutStr;
        }
        cardText = "Shift Completed.\nIn: $formattedCheckIn | Out: $formattedCheckOut";
        buttonText = "Punched Out";
        buttonColor = Colors.grey;
        buttonIcon = Icons.check_circle_rounded;
      } else {
        cardText = "Checked In at $formattedCheckIn.\nDon't forget to check out!";
        buttonText = "Punch Out";
        buttonColor = const Color(0xFFEF4444);
        buttonIcon = Icons.logout_rounded;
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: hasPunchedOut 
              ? [const Color(0xFFF1F5F9), const Color(0xFFE2E8F0)]
              : hasPunchedIn 
                  ? [const Color(0xFFFEF2F2), const Color(0xFFFEE2E2)]
                  : [const Color(0xFFEEF2FF), const Color(0xFFE0E7FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasPunchedOut 
              ? const Color(0xFFCBD5E1)
              : hasPunchedIn 
                  ? const Color(0xFFFCA5A5)
                  : const Color(0xFFC7D2FE),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Attendance',
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: hasPunchedOut
                        ? const Color(0xFF475569)
                        : hasPunchedIn
                            ? const Color(0xFF991B1B)
                            : const Color(0xFF3730A3),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  cardText,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: hasPunchedOut
                        ? const Color(0xFF64748B)
                        : hasPunchedIn
                            ? const Color(0xFFB91C1C)
                            : const Color(0xFF4338CA),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _punching
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF6366F1)),
                )
              : ElevatedButton.icon(
                  onPressed: (hasPunchedIn && hasPunchedOut) ? null : _handlePunch,
                  icon: Icon(buttonIcon, size: 16),
                  label: Text(
                    buttonText,
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonColor,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFE2E8F0),
                    disabledForegroundColor: const Color(0xFF94A3B8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                ),
        ],
      ),
    );
  }

  Future<void> _handlePunch() async {
    setState(() => _punching = true);
    try {
      if (_todayAttendance == null) {
        // Punch In
        final res = await ApiService.punchIn();
        if (res['sucess'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Punched In successfully!'), backgroundColor: Colors.green),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res['message'] ?? 'Failed to punch in.'), backgroundColor: Colors.red),
          );
        }
      } else {
        // Punch Out
        final res = await ApiService.punchOut(_todayAttendance!);
        if (res['sucess'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Punched Out successfully!'), backgroundColor: Colors.green),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res['message'] ?? 'Failed to punch out.'), backgroundColor: Colors.red),
          );
        }
      }
      // Reload stats and punch status
      await _loadData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _punching = false);
    }
  }
}

class _StatCard {
  final String label, value, sub, icon;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.sub,
      required this.icon,
      required this.color});
}

// ── Generic Fetching List Tab ─────────────────────────────────
class _FetchListTab extends StatefulWidget {
  final String title;
  final IconData icon;
  final Future<Map<String, dynamic>> Function(
      {int pageNumber, int pageSize}) fetcher;
  final Widget Function(Map<String, dynamic>) itemBuilder;

  const _FetchListTab({
    required this.title,
    required this.icon,
    required this.fetcher,
    required this.itemBuilder,
  });

  @override
  State<_FetchListTab> createState() => _FetchListTabState();
}

class _FetchListTabState extends State<_FetchListTab> {
  List<dynamic> _items = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final res = await widget.fetcher(pageNumber: 1, pageSize: 50);
      if (res['sucess'] == true) {
        setState(() {
          _items = (res['data'] as List?) ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = res['message'] ?? 'Failed to load data';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Connection error. Pull down to retry.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1B4B),
        title: Text(widget.title,
            style: GoogleFonts.outfit(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18)),
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF6366F1)))
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.wifi_off_rounded,
                          size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text(_error!,
                          style: GoogleFonts.inter(
                              color: const Color(0xFF64748B))),
                      const SizedBox(height: 16),
                      ElevatedButton(
                          onPressed: _load,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6366F1)),
                          child: const Text('Retry')),
                    ],
                  ),
                )
              : _items.isEmpty
                  ? Center(
                      child: Text('No records found',
                          style: GoogleFonts.inter(
                              color: const Color(0xFF64748B),
                              fontSize: 15)))
                  : RefreshIndicator(
                      onRefresh: _load,
                      color: const Color(0xFF6366F1),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _items.length,
                        itemBuilder: (_, i) => widget
                            .itemBuilder(_items[i] as Map<String, dynamic>),
                      ),
                    ),
    );
  }
}
