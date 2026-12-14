import 'package:flutter_blueprint/core/utils/json_parser.dart';
import 'package:flutter_blueprint/features/example/domain/entity/example_item.dart';

/// DTO responsible for type-checked JSON parsing and mapping to [ExampleItem].
///
/// All DTO properties remain nullable to mirror backend payloads faithfully;
/// required domain invariants are enforced inside [toEntity].
class ExampleItemModel {
  const ExampleItemModel({this.id, this.name, this.price, this.subtitle});

  factory ExampleItemModel.fromJson(Map<String, dynamic> json) {
    return ExampleItemModel(
      id: JsonParser.optionalString(json, 'id'),
      name: JsonParser.optionalString(json, 'name'),
      price: JsonParser.optionalInt(json, 'price'),
      subtitle: JsonParser.optionalString(json, 'subtitle'),
    );
  }

  final String? id;
  final String? name;
  final int? price;
  final String? subtitle;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'price': price,
    'subtitle': subtitle,
  };

  ExampleItem toEntity() {
    return ExampleItem(
      id: JsonParser.requireField(id, field: 'id'),
      name: JsonParser.requireField(name, field: 'name'),
      price: JsonParser.requireField(price, field: 'price'),
      subtitle: subtitle,
    );
  }
}
