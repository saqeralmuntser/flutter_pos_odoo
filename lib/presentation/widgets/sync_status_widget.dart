import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sync_provider.dart';

class SyncStatusWidget extends StatelessWidget {
  const SyncStatusWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<SyncProvider>(
      builder: (context, p, _) {
        if (p.isSyncing) {
          return const Row(children: [Icon(Icons.sync), SizedBox(width: 6), Text('Syncing...')]);
        }
        if (p.syncError != null) {
          return Row(children: const [Icon(Icons.error, color: Colors.red), SizedBox(width: 6), Text('Sync error')]);
        }
        return Row(children: const [Icon(Icons.check_circle, color: Colors.green), SizedBox(width: 6), Text('Synced')]);
      },
    );
  }
}
