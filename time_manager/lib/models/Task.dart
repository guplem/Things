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

import 'ModelProvider.dart';
import 'package:amplify_core/amplify_core.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';


/** This is an auto generated class representing the Task type in your schema. */
@immutable
class Task extends Model {
  static const classType = const _TaskModelType();
  final String id;
  final String? _name;
  final bool? _completed;
  final String? _description;
  final String? _creator;
  final TemporalDateTime? _lastRejection;
  final double? _priority;
  final TemporalTime? _durationMin;
  final TemporalTime? _durationMax;
  final List<TaskUserData>? _collaborators;
  final TemporalDateTime? _createdAt;
  final TemporalDateTime? _updatedAt;

  @override
  getInstanceType() => classType;
  
  @override
  String getId() {
    return id;
  }
  
  String get name {
    try {
      return _name!;
    } catch(e) {
      throw new AmplifyCodeGenModelException(
          AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  bool get completed {
    try {
      return _completed!;
    } catch(e) {
      throw new AmplifyCodeGenModelException(
          AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  String? get description {
    return _description;
  }
  
  String? get creator {
    return _creator;
  }
  
  TemporalDateTime? get lastRejection {
    return _lastRejection;
  }
  
  double? get priority {
    return _priority;
  }
  
  TemporalTime? get durationMin {
    return _durationMin;
  }
  
  TemporalTime? get durationMax {
    return _durationMax;
  }
  
  List<TaskUserData>? get collaborators {
    return _collaborators;
  }
  
  TemporalDateTime? get createdAt {
    return _createdAt;
  }
  
  TemporalDateTime? get updatedAt {
    return _updatedAt;
  }
  
  const Task._internal({required this.id, required name, required completed, description, creator, lastRejection, priority, durationMin, durationMax, collaborators, createdAt, updatedAt}): _name = name, _completed = completed, _description = description, _creator = creator, _lastRejection = lastRejection, _priority = priority, _durationMin = durationMin, _durationMax = durationMax, _collaborators = collaborators, _createdAt = createdAt, _updatedAt = updatedAt;
  
  factory Task({String? id, required String name, required bool completed, String? description, String? creator, TemporalDateTime? lastRejection, double? priority, TemporalTime? durationMin, TemporalTime? durationMax, List<TaskUserData>? collaborators}) {
    return Task._internal(
      id: id == null ? UUID.getUUID() : id,
      name: name,
      completed: completed,
      description: description,
      creator: creator,
      lastRejection: lastRejection,
      priority: priority,
      durationMin: durationMin,
      durationMax: durationMax,
      collaborators: collaborators != null ? List<TaskUserData>.unmodifiable(collaborators) : collaborators);
  }
  
  bool equals(Object other) {
    return this == other;
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Task &&
      id == other.id &&
      _name == other._name &&
      _completed == other._completed &&
      _description == other._description &&
      _creator == other._creator &&
      _lastRejection == other._lastRejection &&
      _priority == other._priority &&
      _durationMin == other._durationMin &&
      _durationMax == other._durationMax &&
      DeepCollectionEquality().equals(_collaborators, other._collaborators);
  }
  
  @override
  int get hashCode => toString().hashCode;
  
  @override
  String toString() {
    var buffer = new StringBuffer();
    
    buffer.write("Task {");
    buffer.write("id=" + "$id" + ", ");
    buffer.write("name=" + "$_name" + ", ");
    buffer.write("completed=" + (_completed != null ? _completed!.toString() : "null") + ", ");
    buffer.write("description=" + "$_description" + ", ");
    buffer.write("creator=" + "$_creator" + ", ");
    buffer.write("lastRejection=" + (_lastRejection != null ? _lastRejection!.format() : "null") + ", ");
    buffer.write("priority=" + (_priority != null ? _priority!.toString() : "null") + ", ");
    buffer.write("durationMin=" + (_durationMin != null ? _durationMin!.format() : "null") + ", ");
    buffer.write("durationMax=" + (_durationMax != null ? _durationMax!.format() : "null") + ", ");
    buffer.write("createdAt=" + (_createdAt != null ? _createdAt!.format() : "null") + ", ");
    buffer.write("updatedAt=" + (_updatedAt != null ? _updatedAt!.format() : "null"));
    buffer.write("}");
    
    return buffer.toString();
  }
  
  Task copyWith({String? id, String? name, bool? completed, String? description, String? creator, TemporalDateTime? lastRejection, double? priority, TemporalTime? durationMin, TemporalTime? durationMax, List<TaskUserData>? collaborators}) {
    return Task._internal(
      id: id ?? this.id,
      name: name ?? this.name,
      completed: completed ?? this.completed,
      description: description ?? this.description,
      creator: creator ?? this.creator,
      lastRejection: lastRejection ?? this.lastRejection,
      priority: priority ?? this.priority,
      durationMin: durationMin ?? this.durationMin,
      durationMax: durationMax ?? this.durationMax,
      collaborators: collaborators ?? this.collaborators);
  }
  
  Task.fromJson(Map<String, dynamic> json)  
    : id = json['id'],
      _name = json['name'],
      _completed = json['completed'],
      _description = json['description'],
      _creator = json['creator'],
      _lastRejection = json['lastRejection'] != null ? TemporalDateTime.fromString(json['lastRejection']) : null,
      _priority = (json['priority'] as num?)?.toDouble(),
      _durationMin = json['durationMin'] != null ? TemporalTime.fromString(json['durationMin']) : null,
      _durationMax = json['durationMax'] != null ? TemporalTime.fromString(json['durationMax']) : null,
      _collaborators = json['collaborators'] is List
        ? (json['collaborators'] as List)
          .where((e) => e?['serializedData'] != null)
          .map((e) => TaskUserData.fromJson(new Map<String, dynamic>.from(e['serializedData'])))
          .toList()
        : null,
      _createdAt = json['createdAt'] != null ? TemporalDateTime.fromString(json['createdAt']) : null,
      _updatedAt = json['updatedAt'] != null ? TemporalDateTime.fromString(json['updatedAt']) : null;
  
  Map<String, dynamic> toJson() => {
    'id': id, 'name': _name, 'completed': _completed, 'description': _description, 'creator': _creator, 'lastRejection': _lastRejection?.format(), 'priority': _priority, 'durationMin': _durationMin?.format(), 'durationMax': _durationMax?.format(), 'collaborators': _collaborators?.map((TaskUserData? e) => e?.toJson()).toList(), 'createdAt': _createdAt?.format(), 'updatedAt': _updatedAt?.format()
  };

  static final QueryField ID = QueryField(fieldName: "task.id");
  static final QueryField NAME = QueryField(fieldName: "name");
  static final QueryField COMPLETED = QueryField(fieldName: "completed");
  static final QueryField DESCRIPTION = QueryField(fieldName: "description");
  static final QueryField CREATOR = QueryField(fieldName: "creator");
  static final QueryField LASTREJECTION = QueryField(fieldName: "lastRejection");
  static final QueryField PRIORITY = QueryField(fieldName: "priority");
  static final QueryField DURATIONMIN = QueryField(fieldName: "durationMin");
  static final QueryField DURATIONMAX = QueryField(fieldName: "durationMax");
  static final QueryField COLLABORATORS = QueryField(
    fieldName: "collaborators",
    fieldType: ModelFieldType(ModelFieldTypeEnum.model, ofModelName: (TaskUserData).toString()));
  static var schema = Model.defineSchema(define: (ModelSchemaDefinition modelSchemaDefinition) {
    modelSchemaDefinition.name = "Task";
    modelSchemaDefinition.pluralName = "Tasks";
    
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
      key: Task.NAME,
      isRequired: true,
      ofType: ModelFieldType(ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: Task.COMPLETED,
      isRequired: true,
      ofType: ModelFieldType(ModelFieldTypeEnum.bool)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: Task.DESCRIPTION,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: Task.CREATOR,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: Task.LASTREJECTION,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.dateTime)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: Task.PRIORITY,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.double)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: Task.DURATIONMIN,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.time)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: Task.DURATIONMAX,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.time)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.hasMany(
      key: Task.COLLABORATORS,
      isRequired: false,
      ofModelName: (TaskUserData).toString(),
      associatedKey: TaskUserData.TASK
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

class _TaskModelType extends ModelType<Task> {
  const _TaskModelType();
  
  @override
  Task fromJson(Map<String, dynamic> jsonData) {
    return Task.fromJson(jsonData);
  }
}