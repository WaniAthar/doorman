class Persona {
  const Persona({required this.version, required this.text});

  final int version;
  final String text;

  Persona copyWith({int? version, String? text}) =>
      Persona(version: version ?? this.version, text: text ?? this.text);
}
