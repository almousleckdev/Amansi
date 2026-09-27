import 'package:flutter/material.dart';
import '../../data/address_dto.dart';

class AddressFormScreen extends StatelessWidget {
  const AddressFormScreen({super.key, this.existing});

  final AddressDto? existing;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SizedBox.shrink());
  }
}
