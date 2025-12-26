import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:nearby_connections/nearby_connections.dart';
import '../services/bluetooth_radar.dart';
import 'whisper_screen.dart';

class RadarScreen extends StatefulWidget {
  final String alias;
  const RadarScreen({super.key, required this.alias});

  @override
  State<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends State<RadarScreen> with SingleTickerProviderStateMixin {
  final BluetoothRadar _radar = BluetoothRadar();
  final Map<String, String> _discoveredDevices = {};
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _requestPermissionsAndStart();
  }

  Future<void> _requestPermissionsAndStart() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothAdvertise,
      Permission.bluetoothConnect,
      Permission.location,
      Permission.nearbyWifiDevices,
    ].request();

    if (statuses.values.every((status) => status.isGranted)) {
      _startRadar();
    }
  }

  void _startRadar() {
    _radar.startAdvertising(
      widget.alias,
      (id, info) => _onConnectionInitiated(info.endpointName, info.authenticationToken),
      (id, status) => debugPrint("Status: $status"),
      (id) => debugPrint("Disconnected: $id"),
    );

    _radar.startDiscovery(
      (id, name, serviceId) {
        setState(() => _discoveredDevices[id] = name);
      },
      (id) {
        setState(() => _discoveredDevices.remove(id));
      },
    );
  }

  void _onConnectionInitiated(String name, String token) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bolt, color: Color(0xFF38BDF8), size: 48),
            const SizedBox(height: 16),
            Text("Chat request from $name", style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text("Accept to start a proximity-based whisper session.", textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF94A3B8))),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFF475569)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("Ignore"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _navigateToChat(name);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF38BDF8),
                      foregroundColor: const Color(0xFF0F172A),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("Accept", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToChat(String peerAlias) {
    List<String> ids = [widget.alias, peerAlias]..sort();
    String chatId = ids.join("_");

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WhisperScreen(
          chatId: chatId,
          myAlias: widget.alias,
          peerAlias: peerAlias,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _radar.stopAll();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Clozer Radar", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        actions: [
          IconButton(icon: const Icon(Icons.settings_outlined, color: Color(0xFF94A3B8)), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Expanded(
            flex: 2,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ...List.generate(3, (index) {
                  return AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      double progress = (_pulseController.value + (index / 3)) % 1.0;
                      return Container(
                        width: 300 * progress,
                        height: 300 * progress,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF38BDF8).withOpacity(1 - progress),
                            width: 2,
                          ),
                        ),
                      );
                    },
                  );
                }),
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [Color(0xFF38BDF8), Color(0xFF0EA5E9)]),
                    boxShadow: [BoxShadow(color: Color(0x6638BDF8), blurRadius: 20, spreadRadius: 5)],
                  ),
                  child: const Icon(Icons.person, size: 40, color: Color(0xFF0F172A)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF1E293B),
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${_discoveredDevices.length} Students Nearby",
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const Text("Scanning...", style: TextStyle(color: Color(0xFF38BDF8), fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                _discoveredDevices.isEmpty
                    ? Container(
                        height: 200,
                        alignment: Alignment.center,
                        child: const Text("No one here yet. Invite friends!", style: TextStyle(color: Color(0xFF64748B))),
                      )
                    : SizedBox(
                        height: 300,
                        child: ListView.builder(
                          itemCount: _discoveredDevices.length,
                          itemBuilder: (context, index) {
                            String id = _discoveredDevices.keys.elementAt(index);
                            String alias = _discoveredDevices[id]!;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: const Color(0xFF334155),
                                  child: Text(alias[0].toUpperCase(), style: const TextStyle(color: Color(0xFF38BDF8))),
                                ),
                                title: Text(alias, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                subtitle: const Text("Within 5 meters", style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                                trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF475569)),
                                onTap: () => _onConnectionInitiated(alias, "tap"),
                              ),
                            );
                          },
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
