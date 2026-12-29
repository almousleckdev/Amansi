Uri phoneUri(String phoneNumber) => Uri(scheme: 'tel', path: phoneNumber);

Uri whatsappUri(String phoneNumber) => Uri.https('wa.me', '/${phoneNumber.replaceAll(RegExp(r'\D'), '')}');

Uri emailUri(String address) => Uri(scheme: 'mailto', path: address);
