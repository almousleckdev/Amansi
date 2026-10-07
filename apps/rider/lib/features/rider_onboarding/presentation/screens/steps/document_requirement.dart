
class DocumentRequirement {
  final String id;
  final String title;
  final String description;
  final bool required;

  DocumentRequirement(this.id, this.title, this.description, {this.required = true});
}
