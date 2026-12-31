
import 'dart:async';
import 'package:signalr_netcore/signalr_client.dart';

import '../network/api_endpoints.dart';

class SignalRService {
  late HubConnection _connection;

  final StreamController<dynamic> _dataController =
  StreamController<dynamic>.broadcast();

  Stream<dynamic> get dataStream => _dataController.stream;

  Future<void> connect(String hubUrl) async {
    _connection = HubConnectionBuilder().withUrl(
      "${ApiEndpoints.baseUrl}${ApiEndpoints.liveHub}",
      options: HttpConnectionOptions(
        accessTokenFactory: () async {
          return 'YOUR_ACCESS_TOKEN';
        },
      ),
    )
        .withAutomaticReconnect()
        .build();

    _connection.on('ReceiveData', (arguments) {
      if (arguments != null && arguments.isNotEmpty) {
        _dataController.add(arguments.first);
      }
    });

    await _connection.start();
  }

  Future<void> disconnect() async {
    await _connection.stop();
  }

  Future<void> dispose() async {
    await disconnect();
    await _dataController.close();
  }
}
