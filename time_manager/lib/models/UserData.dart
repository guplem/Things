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
  final String? _selectedTaskId;
  final bool? _selectedTaskOngoing;
  final TemporalTime? _maxSessionDuration;
  final TemporalDateTime? _sessionStart;
  final String? _username;
  final List<TaskUserData>? _tasks;
  final TemporalDateTime? _createdAt;
  final TemporalDateTime? _updatedAt;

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
  
  String? get selectedTaskId {
    return _selectedTaskId;
  }
  
  bool? get selectedTaskOngoing {
    return _selectedTaskOngoing;
  }
  
  TemporalTime? get maxSessionDuration {
    return _maxSessionDuration;
  }
  
  TemporalDateTime? get sessionStart {
    return _sessionStart;
  }
  
  String? get username {
    return _username;
  }
  
  List<TaskUserData>? get tasks {
    return _tasks;
  }
  
  TemporalDateTime? get createdAt {
    return _createdAt;
  }
  
  TemporalDateTime? get updatedAt {
    return _updatedAt;
  }
  
  const UserData._internal({required this.id, required user, selectedTaskId, selectedTaskOngoing, maxSessionDuration, sessionStart, username, tasks, createdAt, updatedAt}): _user = user, _selectedTaskId = selectedTaskId, _selectedTaskOngoing = selectedTaskOngoing, _maxSessionDuration = maxSessionDuration, _sessionStart = sessionStart, _username = username, _tasks = tasks, _createdAt = createdAt, _updatedAt = updatedAt;
  
  factory UserData({String? id, required String user, String? selectedTaskId, bool? selectedTaskOngoing, TemporalTime? maxSessionDuration, TemporalDateTime? sessionStart, String? username, List<TaskUserData>? tasks}) {
    return UserData._internal(
      id: id == null ? UUID.getUUID() : id,
      user: user,
      selectedTaskId: selectedTaskId,
      selectedTaskOngoing: selectedTaskOngoing,
      maxSessionDuration: maxSessionDuration,
      sessionStart: sessionStart,
      username: username,
      tasks: tasks != null ? List<TaskUserData>.unmodifiable(tasks) : tasks);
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
      _selectedTaskId == other._selectedTaskId &&
      _selectedTaskOngoing == other._selectedTaskOngoing &&
      _maxSessionDuration == other._maxSessionDuration &&
      _sessionStart == other._sessionStart &&
      _username == other._username &&
      DeepCollectionEquality().equals(_tasks, other._tasks);
  }
  
  @override
  int get hashCode => toString().hashCode;
  
  @override
  String toString() {
    var buffer = new StringBuffer();
    
    buffer.write("UserData {");
    buffer.write("id=" + "$id" + ", ");
    buffer.write("user=" + "$_user" + ", ");
    buffer.write("selectedTaskId=" + "$_selectedTaskId" + ", ");
    buffer.write("selectedTaskOngoing=" + (_selectedTaskOngoing != null ? _selectedTaskOngoing!.toString() : "null") + ", ");
    buffer.write("maxSessionDuration=" + (_maxSessionDuration != null ? _maxSessionDuration!.format() : "null") + ", ");
    buffer.write("sessionStart=" + (_sessionStart != null ? _sessionStart!.format() : "null") + ", ");
    buffer.write("username=" + "$_username" + ", ");
    buffer.write("createdAt=" + (_createdAt != null ? _createdAt!.format() : "null") + ", ");
    buffer.write("updatedAt=" + (_updatedAt != null ? _updatedAt!.format() : "null"));
    buffer.write("}");
    
    return buffer.toString();
  }
  
  UserData copyWith({String? id, String? user, String? selectedTaskId, bool? selectedTaskOngoing, TemporalTime? maxSessionDuration, TemporalDateTime? sessionStart, String? username, List<TaskUserData>? tasks}) {
    return UserData._internal(
      id: id ?? this.id,
      user: user ?? this.user,
      selectedTaskId: selectedTaskId ?? this.selectedTaskId,
      selectedTaskOngoing: selectedTaskOngoing ?? this.selectedTaskOngoing,
      maxSessionDuration: maxSessionDuration ?? this.maxSessionDuration,
      sessionStart: sessionStart ?? this.sessionStart,
      username: username ?? this.username,
      tasks: tasks ?? this.tasks);
  }
  
  UserData.fromJson(Map<String, dynamic> json)  
    : id = json['id'],
      _user = json['user'],
      _selectedTaskId = json['selectedTaskId'],
      _selectedTaskOngoing = json['selectedTaskOngoing'],
      _maxSessionDuration = json['maxSessionDuration'] != null ? TemporalTime.fromString(json['maxSessionDuration']) : null,
      _sessionStart = json['sessionStart'] != null ? TemporalDateTime.fromString(json['sessionStart']) : null,
      _username = json['username'],
      _tasks = json['tasks'] is List
        ? (json['tasks'] as List)
          .where((e) => e?['serializedData'] != null)
          .map((e) => TaskUserData.fromJson(new Map<String, dynamic>.from(e['serializedData'])))
          .toList()
        : null,
      _createdAt = json['createdAt'] != null ? TemporalDateTime.fromString(json['createdAt']) : null,
      _updatedAt = json['updatedAt'] != null ? TemporalDateTime.fromString(json['updatedAt']) : null;
  
  Map<String, dynamic> toJson() => {
    'id': id, 'user': _user, 'selectedTaskId': _selectedTaskId, 'selectedTaskOngoing': _selectedTaskOngoing, 'maxSessionDuration': _maxSessionDuration?.format(), 'sessionStart': _sessionStart?.format(), 'username': _username, 'tasks': _tasks?.map((TaskUserData? e) => e?.toJson()).toList(), 'createdAt': _createdAt?.format(), 'updatedAt': _updatedAt?.format()
  };

  static final QueryField ID = QueryField(fieldName: "userData.id");
  static final QueryField USER = QueryField(fieldName: "user");
  static final QueryField SELECTEDTASKID = QueryField(fieldName: "selectedTaskId");
  static final QueryField SELECTEDTASKONGOING = QueryField(fieldName: "selectedTaskOngoing");
  static final QueryField MAXSESSIONDURATION = QueryField(fieldName: "maxSessionDuration");
  static final QueryField SESSIONSTART = QueryField(fieldName: "sessionStart");
  static final QueryField USERNAME = QueryField(fieldName: "username");
  static final QueryField TASKS = QueryField(
    fieldName: "tasks",
    fieldType: ModelFieldType(ModelFieldTypeEnum.model, ofModelName: (TaskUserData).toString()));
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
        ])
    ];
    
    modelSchemaDefinition.addField(ModelFieldDefinition.id());
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: UserData.USER,
      isRequired: true,
      ofType: ModelFieldType(ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: UserData.SELECTEDTASKID,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: UserData.SELECTEDTASKONGOING,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.bool)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: UserData.MAXSESSIONDURATION,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.time)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: UserData.SESSIONSTART,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.dateTime)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: UserData.USERNAME,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.hasMany(
      key: UserData.TASKS,
      isRequired: false,
      ofModelName: (TaskUserData).toString(),
      associatedKey: TaskUserData.USERDATA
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

class _UserDataModelType extends ModelType<UserData> {
  const _UserDataModelType();
  
  @override
  UserData fromJson(Map<String, dynamic> jsonData) {
    return UserData.fromJson(jsonData);
  }
}