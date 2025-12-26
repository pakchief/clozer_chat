import 'package:nearby_connections/nearby_connections.dart';
import 'package:flutter/foundation.dart';

class BluetoothRadar {
  final Strategy strategy = Strategy.P2P_STAR;
  final String serviceId = "com.example.clozer"; 

  Future<void> startAdvertising(
    String alias, 
    void Function(String, ConnectionInfo) onConnectionInitiated, 
    void Function(String, Status) onConnectionResult, 
    void Function(String) onDisconnected
  ) async {
    if (kIsWeb) return;
    try {
      await Nearby().startAdvertising(
        alias,
        strategy,
        onConnectionInitiated: onConnectionInitiated,
        onConnectionResult: onConnectionResult,
        onDisconnected: onDisconnected,
        serviceId: serviceId,
      );
    } catch (e) {
      debugPrint("Advertising error: $e");
    }
  }

  Future<void> startDiscovery(
    void Function(String, String, String) onDeviceFound, 
    void Function(String?) onDeviceLost
  ) async {
    if (kIsWeb) return;
    try {
      await Nearby().startDiscovery(
        "User", 
        strategy,
        onEndpointFound: onDeviceFound,
        onEndpointLost: onDeviceLost,
        serviceId: serviceId,
      );
    } catch (e) {
      debugPrint("Discovery error: $e");
    }
  }

  void stopAll() {
    if (kIsWeb) return;
    Nearby().stopAdvertising();
    Nearby().stopDiscovery();
    Nearby().stopAllEndpoints();
  }

  Future<void> requestConnection(
    String endpointId, 
    String alias, 
    void Function(String, ConnectionInfo) onConnectionInitiated, 
    void Function(String, Status) onConnectionResult, 
    void Function(String) onDisconnected
  ) async {
    if (kIsWeb) return;
    await Nearby().requestConnection(
      alias,
      endpointId,
      onConnectionInitiated: onConnectionInitiated,
      onConnectionResult: onConnectionResult,
      onDisconnected: onDisconnected,
    );
  }

  Future<void> acceptConnection(String endpointId) async {
    if (kIsWeb) return;
    // In 4.x, acceptConnection uses positional arguments for the required payload callback
    await Nearby().acceptConnection(
      endpointId,
      onPayLoadRecieved: (id, payload) {
        debugPrint("Payload received from $id");
      },
      onPayloadTransferUpdate: (id, payloadTransferUpdate) {},
    );
  }
}
