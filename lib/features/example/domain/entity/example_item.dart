import 'package:equatable/equatable.dart';
import 'package:flutter_blueprint/core/logging/models/log_fields_convertible.dart';

/// Pure-Dart domain entity representing a sample catalog item.
class ExampleItem extends Equatable implements LogFieldsConvertible {
  const ExampleItem({
    required this.id,
    required this.name,
    required this.price,
    this.subtitle,
  });

  final String id;
  final String name;
  final int price;
  final String? subtitle;

  @override
  Map<String, Object?> toLogFields() => <String, Object?>{
    'id': id,
    'name': name,
    'price': price,
    if (subtitle != null) 'subtitle': subtitle,
  };

  @override
  List<Object?> get props => <Object?>[id, name, price, subtitle];
}
