import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/client_provider.dart';
import '../../utils/app_constants.dart';
import '../../widgets/status_chip.dart';
import 'client_detail_screen.dart';
import 'client_form_screen.dart';

class ClientsListScreen extends StatefulWidget {
  const ClientsListScreen({super.key});

  @override
  State<ClientsListScreen> createState() => _ClientsListScreenState();
}

class _ClientsListScreenState extends State<ClientsListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<ClientProvider>().load());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreate() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ClientFormScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClientProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Клиенты')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreate,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Поиск по ФИО и контактам',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        provider.setSearch('');
                        provider.load();
                      },
                    ),
                  ),
                  onSubmitted: (value) {
                    provider.setSearch(value);
                    provider.load();
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  value: provider.status,
                  decoration: const InputDecoration(labelText: 'Фильтр по статусу'),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('Все статусы')),
                    ...AppConstants.statuses.entries.map((e) => DropdownMenuItem<String?>(value: e.key, child: Text(e.value))),
                  ],
                  onChanged: (value) {
                    provider.setStatus(value);
                    provider.load();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: provider.load,
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : provider.clients.isEmpty
                      ? const Center(child: Text('Клиенты не найдены'))
                      : ListView.builder(
                          itemCount: provider.clients.length,
                          itemBuilder: (context, index) {
                            final client = provider.clients[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              child: ListTile(
                                title: Text(client.fullName),
                                subtitle: Text('Создан: ${DateFormat('dd.MM.yyyy').format(client.createdAt)}'),
                                trailing: StatusChip(status: client.status),
                                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ClientDetailScreen(clientId: client.id))),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}
