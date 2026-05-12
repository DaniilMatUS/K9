import '../models/client.dart';
import 'api_service.dart';

class ClientService {
  final ApiService api;
  ClientService(this.api);

  Future<List<Client>> list({String? search, String? status, String? managerId}) async {
    final json = await api.get('/clients', {
      'search': search,
      'status': status,
      'managerId': managerId,
    });
    return (json['data'] as List).map((e) => Client.fromJson(e)).toList();
  }

  Future<Client> getById(String id) async {
    final json = await api.get('/clients/$id');
    return Client.fromJson(json['data']);
  }

  Future<Client> create(ClientPayload payload) async {
    final json = await api.post('/clients', payload.toJson());
    return Client.fromJson(json['data']);
  }

  Future<Client> update(String id, ClientPayload payload) async {
    final json = await api.put('/clients/$id', payload.toJson());
    return Client.fromJson(json['data']);
  }

  Future<void> archive(String id) => api.delete('/clients/$id');

  Future<List<StatusHistoryItem>> history(String id) async {
    final json = await api.get('/clients/$id/history');
    return (json['data'] as List).map((e) => StatusHistoryItem.fromJson(e)).toList();
  }
}
