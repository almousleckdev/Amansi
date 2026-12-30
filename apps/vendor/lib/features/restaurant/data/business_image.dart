enum BusinessImage {
  logo('logo', 'logo'),
  cover('cover-image', 'coverImage');

  const BusinessImage(this.path, this.field);

  final String path;
  final String field;
}
