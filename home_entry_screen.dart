import 'package:flutter/material.dart';
import '../services/ride_controller.dart';
import '../theme/app_theme.dart';
import 'account_and_history_screen.dart';
import 'admin_overview_screen.dart';
import 'client_rides_screen.dart';
import 'driver_rides_screen.dart';

class QenaRideEntryScreen extends StatelessWidget {
  const QenaRideEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('QenaRide • مشاوير قنا الذكية'),
          actions: [
            IconButton(
              tooltip: 'لوحة الإدارة والسيرفر',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminOverviewScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.admin_panel_settings_outlined),
            ),
            IconButton(
              tooltip: 'الحساب والسجل والإشعارات',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AccountAndHistoryScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.person_outline),
            ),
          ],
        ),
        body: AnimatedBuilder(
          animation: RideController.instance,
          builder: (context, _) {
            final ctrl = RideController.instance;
            final activeRide = ctrl.activeRide;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.lightBlue, width: 2),
                  ),
                  child: Row(
                    children: [
                      const UpperEgyptMascot(
                        size: 72,
                        badgeText: 'قنا • نجع حمادي',
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'أهلاً بك يا ${ctrl.userName}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkBlue,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'من قوص لفرشوط وأبو تشت — خريطة حية، تسعير فوري، ودفع كاش بإيصال وحفظ تلقائي للبيانات.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textMuted,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.lightBlue),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statBadge(
                        Icons.account_balance_wallet,
                        'محفظة الكاش',
                        '${ctrl.driverWalletBalance.toInt()} ج.م',
                      ),
                      Container(
                          width: 1, height: 28, color: Colors.grey.shade300),
                      _statBadge(
                        Icons.check_circle_outline,
                        'المشاوير المكتملة',
                        '${ctrl.completedHistory.length} رحلة',
                      ),
                    ],
                  ),
                ),
                if (activeRide != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warmGold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.warmGold),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.notifications_active,
                            color: AppColors.darkBlue),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'يوجد مشوار نشط: ${activeRide.pickupAddress} ← ${activeRide.dropoffAddress}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ClientRidesScreen(
                          clientName: ctrl.userName,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  icon: const Icon(Icons.person_pin_circle, size: 24),
                  label: const Text(
                    'واجهة العميل (خريطة وطلب مشوار)',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DriverRidesScreen(
                          driverName: 'كابتن ${ctrl.userName}',
                          vehicleType: 'موتوسيكل',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentBlue,
                    minimumSize: const Size.fromHeight(56),
                  ),
                  icon: const Icon(Icons.two_wheeler, size: 24),
                  label: const Text(
                    'واجهة الكابتن (موتوسيكل / توك توك)',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DriverRidesScreen(
                          driverName: 'كابتن ${ctrl.userName}',
                          vehicleType: 'عربية',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkBlue,
                    minimumSize: const Size.fromHeight(56),
                  ),
                  icon: const Icon(Icons.directions_car, size: 24),
                  label: const Text(
                    'واجهة الكابتن (عربية)',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AccountAndHistoryScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.history),
                        label: const Text('السجل والمفضلة'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AdminOverviewScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.settings_ethernet),
                        label: const Text('الإدارة والسيرفر'),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _statBadge(IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryBlue, size: 22),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: AppColors.darkBlue,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
