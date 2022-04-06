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
import 'package:flutter/foundation.dart';


/** This is an auto generated class representing the TaskUserData type in your schema. */
@immutable
class TaskUserData extends Model {
  static const classType = const _TaskUserDataModelType();
  final String id;
  final UserData? _userData;
  final Task? _task;
  final TemporalDateTime? _createdAt;
  final TemporalDateTime? _updatedAt;

  @override
  getInstanceType() => classType;
  
  @override
  String getId() {
    return id;
  }
  
  UserData get userData {
    try {
      return _userData!;
    } catch(e) {
      throw new AmplifyCodeGenModelException(
          AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  Task get task {
    try {
      return _task!;
    } catch(e) {
      throw new AmplifyCodeGenModelException(
          AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  TemporalDateTime? get createdAt {
    return _createdAt;
  }
  
  TemporalDateTime? get updatedAt {
    return _updatedAt;
  }
  
  const TaskUserData._internal({required this.id, required userData, required task, createdAt, updatedAt}): _userData = userData, _task = task, _createdAt = createdAt, _updatedAt = updatedAt;
  
  factory TaskUserData({String? id, required UserData userData, required Task task}) {
    return TaskUserData._internal(
      id: id == null ? UUID.getUUID() : id,
      userData: userData,
      task: task);
  }
  
  bool equals(Object other) {
    return this == other;
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TaskUserData &&
      id == other.id &&
      _userData == other._userData &&
      _task == other._task;
  }
  
  @override
  int get hashCode => toString().hashCode;
  
  @override
  String toString() {
    var buffer = new StringBuffer();
    
    buffer.write("TaskUserData {");
    buffer.write("id=" + "$id" + ", ");
    buffer.write("userData=" + (_userData != null ? _userData!.toString() : "null") + ", ");
    buffer.write("task=" + (_task != null ? _task!.toString() : "null") + ", ");
    buffer.write("createdAt=" + (_createdAt != null ? _createdAt!.format() : "null") + ", ");
    buffer.write("updatedAt=" + (_updatedAt != null ? _updatedAt!.format() : "null"));
    buffer.write("}");
    
    return buffer.toString();
  }
  
  TaskUserData copyWith({String? id, UserData? userData, Task? task}) {
    return TaskUserData._internal(
      id: id ?? this.id,
      userData: userData ?? this.userData,
      task: task ?? this.task);
  }
  
  TaskUserData.fromJson(Map<String, dynamic> json)  
    : id = json['id'],
      _userData = json['userData']?['serializedData'] != null
        ? UserData.fromJson(new Map<String, dynamic>.from(json['userData']['serializedData']))
        : null,
      _task = json['task']?['serializedData'] != null
        ? Task.fromJson(new Map<String, dynamic>.from(json['task']['serializedData']))
        : null,
      _createdAt = json['createdAt'] != null ? TemporalDateTime.fromString(json['createdAt']) : null,
      _updatedAt = json['updatedAt'] != null ? TemporalDateTime.fromString(json['updatedAt']) : null;
  
  Map<String, dynamic> toJson() => {
    'id': id, 'userData': _userData?.toJson(), 'task': _task?.toJson(), 'createdAt': _createdAt?.format(), 'updatedAt': _updatedAt?.format()
  };

  static final QueryField ID = QueryField(fieldName: "taskUserData.id");
  static final QueryField USERDATA = QueryField(
    fieldName: "userData",
    fieldType: ModelFieldType(ModelFieldTypeEnum.model, ofModelName: (UserData).toString()));
  static final QueryField TASK = QueryField(
    fieldName: "task",
    fieldType: ModelFieldType(ModelFieldTypeEnum.model, ofModelName: (Task).toString()));
  static var schema = Model.defineSchema(define: (ModelSchemaDefinition modelSchemaDefinition) {
    modelSchemaDefinition.name = "TaskUserData";
    modelSchemaDefinition.pluralName = "TaskUserData";
    
    modelSchemaDefinition.addField(ModelFieldDefinition.id());
    
    modelSchemaDefinition.addField(ModelFieldDefinition.belongsTo(
      key: TaskUserData.USERDATA,
      isRequired: true,
      targetName: "userDataID",
      ofModelName: (UserData).toString()
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.belongsTo(
      key: TaskUserData.TASK,
      isRequired: true,
      targetName: "taskID",
      ofModelName: (Task).toString()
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

class _TaskUserDataModelType extends ModelType<TaskUserData> {
  const _TaskUserDataModelType();
  
  @override
  TaskUserData fromJson(Map<String, dynamic> jsonData) {
    return TaskUserData.fromJson(jsonData);
  }
}