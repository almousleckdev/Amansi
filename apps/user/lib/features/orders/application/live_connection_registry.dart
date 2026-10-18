class LiveConnectionRegistry {
  final Set<String> _connected = {};

  bool isConnected(String deliveryId) => _connected.contains(deliveryId);

  void update(String deliveryId, {required bool connected}) {
    if (connected) {
      _connected.add(deliveryId);
    } else {
      _connected.remove(deliveryId);
    }
  }
}
