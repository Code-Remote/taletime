import 'package:{{package_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/domain/entities/{{feature_name.snakeCase()}}.dart';

class {{feature_name.pascalCase()}}Model {
  const {{feature_name.pascalCase()}}Model({
    required this.id,
  });

  final String id;

  factory {{feature_name.pascalCase()}}Model.fromJson(Map<String, dynamic> json) {
    return {{feature_name.pascalCase()}}Model(
      id: json['id'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
    };
  }

  {{feature_name.pascalCase()}}Entity toEntity() {
    return {{feature_name.pascalCase()}}Entity(
      id: id,
    );
  }

  static {{feature_name.pascalCase()}}Model fromEntity({{feature_name.pascalCase()}}Entity entity) {
    return {{feature_name.pascalCase()}}Model(
      id: entity.id,
    );
  }
}
