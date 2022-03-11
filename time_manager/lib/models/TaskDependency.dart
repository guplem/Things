/*
* Copyright 2021 Amazon.com, Inc. or its affiliates. All Rights Reserved.
*
* Licensed under the Apache License, Version 2.0 (the "License").
* You may not use this file except in compliance with the License.
* A copy of the License is located at
*
*  http://aws.amazon.com/apache2.0
*
* or in the "license" file accompanying this file. This file is distributed
* on an "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either
* express or implied. See the License for the specific language governing
* permissions and limitations under the License.
*/

// NOTE: This file is generated and may not follow lint rules defined in your app
// Generated files can be excluded from analysis in analysis_options.yaml
// For more info, see: https://dart.dev/guides/language/analysis-options#excluding-code-from-analysis

// ignore_for_file: public_member_api_docs, file_names, unnecessary_new, prefer_if_null_operators, prefer_const_constructors, slash_for_doc_comments, annotate_overrides, non_constant_identifier_names, unnecessary_string_interpolations, prefer_adjacent_string_concatenation, unnecessary_const, dead_code

import 'package:amplify_core/amplify_core.dart';
import 'package:flutter/foundation.dart';


/** This is an auto generated class representing the TaskDependency type in your schema. */
@immutable
class TaskDependency extends Model {
  static const classType = const _TaskDependencyModelType();
  final String id;
  final String? _dependsOnTask;
  final String? _partOfTask;
  final TemporalDateTime? _createdAt;
  final TemporalDateTime? _updatedAt;

  @override
  getInstanceType() => classType;
  
  @override
  String getId() {
    return id;
  }
  
  String? get dependsOnTask {
    return _dependsOnTask;
  }
  
  String? get partOfTask {
    return _partOfTask;
  }
  
  TemporalDateTime? get createdAt {
    return _createdAt;
  }
  
  TemporalDateTime? get updatedAt {
    return _updatedAt;
  }
  
  const TaskDependency._internal({required this.id, dependsOnTask, partOfTask, createdAt, updatedAt}): _dependsOnTask = dependsOnTask, _partOfTask = partOfTask, _createdAt = createdAt, _updatedAt = updatedAt;
  
  factory TaskDependency({String? id, String? dependsOnTask, String? partOfTask}) {
    return TaskDependency._internal(
      id: id == null ? UUID.getUUID() : id,
      dependsOnTask: dependsOnTask,
      partOfTask: partOfTask);
  }
  
  bool equals(Object other) {
    return this == other;
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TaskDependency &&
      id == other.id &&
      _dependsOnTask == other._dependsOnTask &&
      _partOfTask == other._partOfTask;
  }
  
  @override
  int get hashCode => toString().hashCode;
  
  @override
  String toString() {
    var buffer = new StringBuffer();
    
    buffer.write("TaskDependency {");
    buffer.write("id=" + "$id" + ", ");
    buffer.write("dependsOnTask=" + "$_dependsOnTask" + ", ");
    buffer.write("partOfTask=" + "$_partOfTask" + ", ");
    buffer.write("createdAt=" + (_createdAt != null ? _createdAt!.format() : "null") + ", ");
    buffer.write("updatedAt=" + (_updatedAt != null ? _updatedAt!.format() : "null"));
    buffer.write("}");
    
    return buffer.toString();
  }
  
  TaskDependency copyWith({String? id, String? dependsOnTask, String? partOfTask}) {
    return TaskDependency._internal(
      id: id ?? this.id,
      dependsOnTask: dependsOnTask ?? this.dependsOnTask,
      partOfTask: partOfTask ?? this.partOfTask);
  }
  
  TaskDependency.fromJson(Map<String, dynamic> json)  
    : id = json['id'],
      _dependsOnTask = json['dependsOnTask'],
      _partOfTask = json['partOfTask'],
      _createdAt = json['createdAt'] != null ? TemporalDateTime.fromString(json['createdAt']) : null,
      _updatedAt = json['updatedAt'] != null ? TemporalDateTime.fromString(json['updatedAt']) : null;
  
  Map<String, dynamic> toJson() => {
    'id': id, 'dependsOnTask': _dependsOnTask, 'partOfTask': _partOfTask, 'createdAt': _createdAt?.format(), 'updatedAt': _updatedAt?.format()
  };

  static final QueryField ID = QueryField(fieldName: "taskDependency.id");
  static final QueryField DEPENDSONTASK = QueryField(fieldName: "dependsOnTask");
  static final QueryField PARTOFTASK = QueryField(fieldName: "partOfTask");
  static var schema = Model.defineSchema(define: (ModelSchemaDefinition modelSchemaDefinition) {
    modelSchemaDefinition.name = "TaskDependency";
    modelSchemaDefinition.pluralName = "TaskDependencies";
    
    modelSchemaDefinition.authRules = [
      AuthRule(
        authStrategy: AuthStrategy.PUBLIC,
        operations: [
          ModelOperation.CREATE,
          ModelOperation.UPDATE,
          ModelOperation.DELETE,
          ModelOperation.READ
        ])
    ];
    
    modelSchemaDefinition.addField(ModelFieldDefinition.id());
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: TaskDependency.DEPENDSONTASK,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: TaskDependency.PARTOFTASK,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.nonQueryField(
      fieldName: 'createdAt',
      isRequired: false,
      isReadOnly: true,
      ofType: ModelFieldType(ModelFieldTypeEnum.dateTime)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.nonQueryField(
      fieldName: 'updatedAt',
      isRequired: false,
      isReadOnly: true,
      ofType: ModelFieldType(ModelFieldTypeEnum.dateTime)
    ));
  });
}

class _TaskDependencyModelType extends ModelType<TaskDependency> {
  const _TaskDependencyModelType();
  
  @override
  TaskDependency fromJson(Map<String, dynamic> jsonData) {
    return TaskDependency.fromJson(jsonData);
  }
}