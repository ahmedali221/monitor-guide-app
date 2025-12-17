import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../monitors/view/pages/monitors_list_screen.dart';
import '../../monitors/viewmodel/bloc/monitor_cubit.dart';
import '../components/admin_drawer.dart';

class AdminLayoutScreen extends StatelessWidget {
  const AdminLayoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => locator<MonitorCubit>(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Monitors & Guides'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                context.read<MonitorCubit>().loadMonitors();
              },
              tooltip: 'Refresh',
            ),
          ],
        ),
        drawer: const AdminDrawer(),
        body: const MonitorsListScreen(),
      ),
    );
  }
}

