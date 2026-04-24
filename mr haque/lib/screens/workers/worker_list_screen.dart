import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_provider.dart';
import '../../core/providers/worker_provider.dart';
import '../../core/utils/app_utils.dart';
import 'add_worker_screen.dart';
import 'worker_profile_screen.dart';

class WorkerListScreen extends StatefulWidget {
  const WorkerListScreen({super.key});

  @override
  State<WorkerListScreen> createState() => _WorkerListScreenState();
}

class _WorkerListScreenState extends State<WorkerListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkerProvider>().loadWorkers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final workerProvider = context.watch<WorkerProvider>();
    final isHindi = appProvider.isHindi;
    final workers = workerProvider.workers;

    return Scaffold(
      appBar: AppBar(
        title: Text(isHindi ? 'मजदूर' : 'Workers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddWorkerScreen()),
            ).then((_) => workerProvider.loadWorkers()),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: isHindi ? 'नाम से खोजें...' : 'Search by name...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          workerProvider.clearSearch();
                        },
                      )
                    : null,
              ),
              onChanged: (q) => workerProvider.setSearchQuery(q),
            ),
          ),

          // Worker count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  isHindi
                      ? '${workers.length} मजदूर'
                      : '${workers.length} Workers',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                if (workerProvider.loading)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Workers List
          Expanded(
            child: workerProvider.loading && workers.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : workers.isEmpty
                    ? _EmptyWorkers(isHindi: isHindi)
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: workers.length,
                        itemBuilder: (_, i) {
                          final worker = workers[i];
                          return Dismissible(
                            key: Key('worker_${worker.id}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: AppTheme.dangerRed,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.delete_rounded, color: Colors.white),
                                  Text('Delete', style: TextStyle(color: Colors.white, fontSize: 12)),
                                ],
                              ),
                            ),
                            confirmDismiss: (_) => showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text(isHindi ? 'मजदूर हटाएं?' : 'Delete Worker?'),
                                content: Text(
                                  isHindi
                                      ? '${worker.name} को हटाना चाहते हैं?'
                                      : 'Remove ${worker.name}?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: Text(isHindi ? 'रद्द' : 'Cancel'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.dangerRed,
                                    ),
                                    child: Text(isHindi ? 'हटाएं' : 'Delete'),
                                  ),
                                ],
                              ),
                            ),
                            onDismissed: (_) {
                              workerProvider.deleteWorker(worker.id!);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isHindi
                                        ? '${worker.name} हटाया गया'
                                        : '${worker.name} removed',
                                  ),
                                  action: SnackBarAction(
                                    label: isHindi ? 'वापस' : 'Undo',
                                    onPressed: () {},
                                  ),
                                ),
                              );
                            },
                            child: _WorkerCard(
                              worker: worker,
                              isHindi: isHindi,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => WorkerProfileScreen(workerId: worker.id!),
                                ),
                              ).then((_) => workerProvider.loadWorkers()),
                              onEdit: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddWorkerScreen(worker: worker),
                                ),
                              ).then((_) => workerProvider.loadWorkers()),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_worker_fab',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddWorkerScreen()),
        ).then((_) => workerProvider.loadWorkers()),
        child: const Icon(Icons.person_add_rounded),
      ),
    );
  }
}

class _WorkerCard extends StatelessWidget {
  final dynamic worker;
  final bool isHindi;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  const _WorkerCard({
    required this.worker,
    required this.isHindi,
    required this.onTap,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 26,
              backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
              child: Text(
                AppUtils.getInitials(worker.name),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    worker.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(Icons.phone_outlined, size: 13, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        worker.phone.isEmpty ? (isHindi ? 'नंबर नहीं' : 'No phone') : worker.phone,
                        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.currency_rupee, size: 13, color: AppTheme.successGreen),
                      Text(
                        '${AppUtils.formatCurrency(worker.dailyWage)} / ${isHindi ? 'दिन' : 'day'}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.successGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Actions
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_rounded, size: 20, color: AppTheme.primaryBlue),
                  onPressed: onEdit,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  padding: EdgeInsets.zero,
                ),
                const Icon(Icons.chevron_right_rounded, color: AppTheme.textHint),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.05);
  }
}

class _EmptyWorkers extends StatelessWidget {
  final bool isHindi;
  const _EmptyWorkers({required this.isHindi});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline_rounded, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            isHindi ? 'कोई मजदूर नहीं' : 'No workers yet',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            isHindi ? '+ बटन दबाकर मजदूर जोड़ें' : 'Tap + to add your first worker',
            style: const TextStyle(fontSize: 14, color: AppTheme.textHint),
          ),
        ],
      ),
    );
  }
}
