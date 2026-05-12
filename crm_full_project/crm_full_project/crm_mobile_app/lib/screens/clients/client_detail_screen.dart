import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/client.dart';
import '../../providers/client_provider.dart';
import '../../utils/app_constants.dart';
import '../../widgets/status_chip.dart';
import 'client_form_screen.dart';

class ClientDetailScreen extends StatefulWidget {
  final String clientId;
  const ClientDetailScreen({super.key, required this.clientId});

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  late Future<Client> _clientFuture;
  late Future<List<StatusHistoryItem>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    final provider = context.read<ClientProvider>();
    _clientFuture = provider.getById(widget.clientId);
    _historyFuture = provider.history(widget.clientId);
  }

  Future<void> _archive() async {
    await context.read<ClientProvider>().archive(widget.clientId);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Client>(
      future: _clientFuture,
      builder: (context, snapshot) {
        final client = snapshot.data;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Детали клиента'),
            actions: [
              if (client != null)
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ClientFormScreen(client: client)));
                    setState(_reload);
                  },
                ),
              IconButton(icon: const Icon(Icons.delete_outline), onPressed: _archive),
            ],
          ),
          body: snapshot.connectionState == ConnectionState.waiting
              ? const Center(child: CircularProgressIndicator())
              : client == null
                  ? const Center(child: Text('Клиент не найден'))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(client.fullName, style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 8),
                        StatusChip(status: client.status),
                        const SizedBox(height: 16),
                        _InfoRow('Телефон', client.phone ?? '—'),
                        _InfoRow('Email', client.email ?? '—'),
                        _InfoRow('Источник', AppConstants.sources[client.source] ?? client.source),
                        _InfoRow('Ответственный', client.responsibleManagerName ?? client.responsibleManagerId),
                        _InfoRow('Создан', DateFormat('dd.MM.yyyy HH:mm').format(client.createdAt)),
                        _InfoRow('Последнее изменение статуса', DateFormat('dd.MM.yyyy HH:mm').format(client.lastStatusChangeAt)),
                        const SizedBox(height: 16),
                        Text('Комментарии', style: Theme.of(context).textTheme.titleMedium),
                        Text(client.comments?.isNotEmpty == true ? client.comments! : '—'),
                        const SizedBox(height: 24),
                        Text('История статусов', style: Theme.of(context).textTheme.titleLarge),
                        FutureBuilder<List<StatusHistoryItem>>(
                          future: _historyFuture,
                          builder: (context, h) {
                            final items = h.data ?? [];
                            if (h.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator());
                            if (items.isEmpty) return const Text('История пуста');
                            return Column(
                              children: items.map((item) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text('${AppConstants.statuses[item.oldStatus] ?? 'Создан'} → ${AppConstants.statuses[item.newStatus] ?? item.newStatus}'),
                                subtitle: Text('${item.changedByName} · ${DateFormat('dd.MM.yyyy HH:mm').format(item.changedAt)}'),
                              )).toList(),
                            );
                          },
                        ),
                      ],
                    ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 150, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
