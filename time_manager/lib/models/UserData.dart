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


/** This is an auto generated class representing the UserData type in your schema. */
@immutable
class UserData extends Model {
  static const classType = const _UserDataModelType();
  final String id;
  final String? _user;
  final List<Task>? _tasks;
  final Task? _activeTask;
  final TemporalDateTime? _createdAt;
  final TemporalDateTime? _updatedAt;
  final String? _userDataActiveTaskId;

  @override
  getInstanceType() => classType;
  
  @override
  String getId() {
    return id;
  }
  
  String get user {
    try {
      return _user!;
    } catch(e) {
      throw new AmplifyCodeGenModelException(
          AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  List<Task>? get tasks {
    return _tasks;
  }
  
  Task? get activeTask {
    return _activeTask;
  }
  
  TemporalDateTime? get createdAt {
    return _createdAt;
  }
  
  TemporalDateTime? get updatedAt {
    return _updatedAt;
  }
  
  String? get userDataActiveTaskId {
    return _userDataActiveTaskId;
  }
  
  const UserData._internal({required this.id, required user, tasks, activeTask, createdAt, updatedAt, userDataActiveTaskId}): _user = user, _tasks = tasks, _activeTask = activeTask, _createdAt = createdAt, _updatedAt = updatedAt, _userDataActiveTaskId = userDataActiveTaskId;
  
  factory UserData({String? id, required String user, List<Task>? tasks, Task? activeTask, String? userDataActiveTaskId}) {
    return UserData._internal(
      id: id == null ? UUID.getUUID() : id,
      user: user,
      tasks: tasks != null ? List<Task>.unmodifiable(tasks) : tasks,
      activeTask: activeTask,
      userDataActiveTaskId: userDataActiveTaskId);
  }
  
  bool equals(Object other) {
    return this == other;
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UserData &&
      id == other.id &&
      _user == other._user &&
      DeepCollectionEquality().equals(_tasks, other._tasks) &&
      _activeTask == other._activeTask &&
      _userDataActiveTaskId == other._userDataActiveTaskId;
  }
  
  @override
  int get hashCode => toString().hashCode;
  
  @override
  String toString() {
    var buffer = new StringBuffer();
    
    buffer.write("UserData {");
    buffer.write("id=" + "$id" + ", ");
    buffer.write("user=" + "$_user" + ", ");
    buffer.write("createdAt=" + (_createdAt != null ? _createdAt!.format() : "null") + ", ");
    buffer.write("updatedAt=" + (_updatedAt != null ? _updatedAt!.format() : "null") + ", ");
    buffer.write("userDataActiveTaskId=" + "$_userDataActiveTaskId");
    buffer.write("}");
    
    return buffer.toString();
  }
  
  UserData copyWith({String? id, String? user, List<Task>? tasks, Task? activeTask, String? userDataActiveTaskId}) {
    return UserData._internal(
      id: id ?? this.id,
      user: user ?? this.user,
      tasks: tasks ?? this.tasks,
      activeTask: activeTask ?? this.activeTask,
      userDataActiveTaskId: userDataActiveTaskId ?? this.userDataActiveTaskId);
  }
  
  UserData.fromJson(Map<String, dynamic> json)  
    : id = json['id'],
      _user = json['user'],
      _tasks = json['tasks'] is List
        ? (json['tasks'] as List)
          .where((e) => e?['serializedData'] != null)
          .map((e) => Task.fromJson(new Map<String, dynamic>.from(e['serializedData'])))
          .toList()
        : null,
      _activeTask = json['activeTask']?['serializedData'] != null
        ? Task.fromJson(new Map<String, dynamic>.from(json['activeTask']['serializedData']))
        : null,
      _createdAt = json['createdAt'] != null ? TemporalDateTime.fromString(json['createdAt']) : null,
      _updatedAt = json['updatedAt'] != null ? TemporalDateTime.fromString(json['updatedAt']) : null,
      _userDataActiveTaskId = json['userDataActiveTaskId'];
  
  Map<String, dynamic> toJson() => {
    'id': id, 'user': _user, 'tasks': _tasks?.map((Task? e) => e?.toJson()).toList(), 'activeTask': _activeTask?.toJson(), 'createdAt': _createdAt?.format(), 'updatedAt': _updatedAt?.format(), 'userDataActiveTaskId': _userDataActiveTaskId
  };

  static final QueryField ID = QueryField(fieldName: "userData.id");
  static final QueryField USER = QueryField(fieldName: "user");
  static final QueryField TASKS = QueryField(
    fieldName: "tasks",
    fieldType: ModelFieldType(ModelFieldTypeEnum.model, ofModelName: (Task).toString()));
  static final QueryField ACTIVETASK = QueryField(
    fieldName: "activeTask",
    fieldType: ModelFieldType(ModelFieldTypeEnum.model, ofModelName: (Task).toString()));
  static final QueryField USERDATAACTIVETASKID = QueryField(fieldName: "userDataActiveTaskId");
  static var schema = Model.defineSchema(define: (ModelSchemaDefinition modelSchemaDefinition) {
    modelSchemaDefinition.name = "UserData";
    modelSchemaDefinition.pluralName = "UserData";
    
    modelSchemaDefinition.authRules = [
      AuthRule(
        authStrategy: AuthStrategy.PUBLIC,
        operations: [
          ModelOperation.CREATE,
          ModelOperation.UPDATE,
          ModelOperation.DELETE,
          ModelOperation.READ
        ]),
      AuthRule(
        authStrategy: AuthStrategy.OWNER,
        ownerField: "owner",
        identityClaim: "cognito:username",
        provider: AuthRuleProvider.USERPOOLS,
        operations: [
          ModelOperation.CREATE,
          ModelOperation.UPDATE,
          ModelOperation.DELETE,
          ModelOperation.READ
        ])
    ];
    
    modelSchemaDefinition.addField(ModelFieldDefinition.id());
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: UserData.USER,
      isRequired: true,
      ofType: ModelFieldType(ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.hasMany(
      key: UserData.TASKS,
      isRequired: false,
      ofModelName: (Task).toString(),
      associatedKey: Task.CREATOR
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.hasOne(
      key: UserData.ACTIVETASK,
      isRequired: false,
      ofModelName: (Task).toString(),
      associatedKey: Task.ID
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
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: UserData.USERDATAACTIVETASKID,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.string)
    ));
  });
}

class _UserDataModelType extends ModelType<UserData> {
  const _UserDataModelType();
  
  @override
  UserData fromJson(Map<String, dynamic> jsonData) {
    return UserData.fromJson(jsonData);
  }
}