import 'package:equatable/equatable.dart';

/// Pure-Dart domain entity representing a sample catalog item.
class ExampleItem extends Equatable {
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
  List<Object?> get props => <Object?>[id, name, price, subtitle];
}
