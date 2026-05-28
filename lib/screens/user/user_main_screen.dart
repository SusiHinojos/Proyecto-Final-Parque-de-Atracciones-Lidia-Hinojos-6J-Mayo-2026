import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/attraction_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../providers/purchase_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/bottom_nav.dart';
import 'user_home_screen.dart';
import 'attractions_screen.dart';
import 'account_screen.dart';
import 'tickets_screen.dart';
import 'cart_screen.dart';

class UserMainScreen extends StatefulWidget {
  const UserMainScreen({super.key});

  @override
  State<UserMainScreen> createState() => _UserMainScreenState();
}

class _UserMainScreenState extends State<UserMainScreen> {
  int _currentIndex = 2;

  final List<Widget> _screens = const [
    AccountScreen(),
    AttractionsScreen(),
    UserHomeScreen(),
    TicketsScreen(),
    CartScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttractionProvider>().listenAttractions();
      context.read<TicketProvider>().listenTickets();
      final uid = context.read<AuthProvider>().currentUser?.uid ?? '';
      if (uid.isNotEmpty) {
        context.read<PurchaseProvider>().listenUserPurchases(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: UserBottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}