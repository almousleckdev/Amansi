enum ApiActor {
  customer,
  driver,
  vendor;

  String get apiRoot => '/api/v1/$name';

  String get storagePrefix => 'amansi.$name';
}
