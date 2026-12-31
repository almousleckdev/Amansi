enum OfferAction {
  submit('submit'),
  pause('pause'),
  resume('resume'),
  end('end');

  const OfferAction(this.apiName);

  final String apiName;
}
