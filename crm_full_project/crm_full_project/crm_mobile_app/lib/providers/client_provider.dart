import 'package:flutter/material.dart';
import '../models/client.dart';
import '../services/api_service.dart';
import '../services/client_service.dart';

class ClientProvider extends ChangeNotifier {
  late final ClientService _service;
  List<Client> clients = [];
  bool isLoading = false;
  String? error;
  String? search;
  String? status;

  ClientProvider(ApiService api) {
    _service = ClientService(api);
  }

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      clients = await _service.list(search: search, status: status);
    } catch (e) {
      error = e.toString();
    }
    isLoading = false;
    notifyListeners();
  }

  void setSearch(String value) {
    search = value.trim().isEmpty ? null : value.trim();
  }

  void setStatus(String? value) {
    status = value;
  }

  Future<Client> create(ClientPayload payload) async {
    final created = await _service.create(payload);
    await load();
    return created;
  }

  Future<Client> update(String id, ClientPayload payload) async {
    final updated = await _service.update(id, payload);
    await load();
    return updated;
  }

  Future<void> archive(String id) async {
    await _service.archive(id);
    await load();
  }

  Future<Client> getById(String id) => _service.getById(id);
  Future<List<StatusHistoryItem>> history(String id) => _service.history(id);
}
