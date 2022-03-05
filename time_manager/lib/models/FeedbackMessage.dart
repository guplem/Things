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


/** This is an auto generated class representing the FeedbackMessage type in your schema. */
@immutable
class FeedbackMessage extends Model {
  static const classType = const _FeedbackMessageModelType();
  final String id;
  final FeedbackCategory? _category;
  final String? _mainInformation;
  final String? _secondaryInformation;
  final String? _logs;
  final TemporalDateTime? _createdAt;
  final TemporalDateTime? _updatedAt;

  @override
  getInstanceType() => classType;
  
  @override
  String getId() {
    return id;
  }
  
  FeedbackCategory get category {
    try {
      return _category!;
    } catch(e) {
      throw new AmplifyCodeGenModelException(
          AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  String get mainInformation {
    try {
      return _mainInformation!;
    } catch(e) {
      throw new AmplifyCodeGenModelException(
          AmplifyExceptionMessages.codeGenRequiredFieldForceCastExceptionMessage,
          recoverySuggestion:
            AmplifyExceptionMessages.codeGenRequiredFieldForceCastRecoverySuggestion,
          underlyingException: e.toString()
          );
    }
  }
  
  String? get secondaryInformation {
    return _secondaryInformation;
  }
  
  String? get logs {
    return _logs;
  }
  
  TemporalDateTime? get createdAt {
    return _createdAt;
  }
  
  TemporalDateTime? get updatedAt {
    return _updatedAt;
  }
  
  const FeedbackMessage._internal({required this.id, required category, required mainInformation, secondaryInformation, logs, createdAt, updatedAt}): _category = category, _mainInformation = mainInformation, _secondaryInformation = secondaryInformation, _logs = logs, _createdAt = createdAt, _updatedAt = updatedAt;
  
  factory FeedbackMessage({String? id, required FeedbackCategory category, required String mainInformation, String? secondaryInformation, String? logs}) {
    return FeedbackMessage._internal(
      id: id == null ? UUID.getUUID() : id,
      category: category,
      mainInformation: mainInformation,
      secondaryInformation: secondaryInformation,
      logs: logs);
  }
  
  bool equals(Object other) {
    return this == other;
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FeedbackMessage &&
      id == other.id &&
      _category == other._category &&
      _mainInformation == other._mainInformation &&
      _secondaryInformation == other._secondaryInformation &&
      _logs == other._logs;
  }
  
  @override
  int get hashCode => toString().hashCode;
  
  @override
  String toString() {
    var buffer = new StringBuffer();
    
    buffer.write("FeedbackMessage {");
    buffer.write("id=" + "$id" + ", ");
    buffer.write("category=" + (_category != null ? enumToString(_category)! : "null") + ", ");
    buffer.write("mainInformation=" + "$_mainInformation" + ", ");
    buffer.write("secondaryInformation=" + "$_secondaryInformation" + ", ");
    buffer.write("logs=" + "$_logs" + ", ");
    buffer.write("createdAt=" + (_createdAt != null ? _createdAt!.format() : "null") + ", ");
    buffer.write("updatedAt=" + (_updatedAt != null ? _updatedAt!.format() : "null"));
    buffer.write("}");
    
    return buffer.toString();
  }
  
  FeedbackMessage copyWith({String? id, FeedbackCategory? category, String? mainInformation, String? secondaryInformation, String? logs}) {
    return FeedbackMessage._internal(
      id: id ?? this.id,
      category: category ?? this.category,
      mainInformation: mainInformation ?? this.mainInformation,
      secondaryInformation: secondaryInformation ?? this.secondaryInformation,
      logs: logs ?? this.logs);
  }
  
  FeedbackMessage.fromJson(Map<String, dynamic> json)  
    : id = json['id'],
      _category = enumFromString<FeedbackCategory>(json['category'], FeedbackCategory.values),
      _mainInformation = json['mainInformation'],
      _secondaryInformation = json['secondaryInformation'],
      _logs = json['logs'],
      _createdAt = json['createdAt'] != null ? TemporalDateTime.fromString(json['createdAt']) : null,
      _updatedAt = json['updatedAt'] != null ? TemporalDateTime.fromString(json['updatedAt']) : null;
  
  Map<String, dynamic> toJson() => {
    'id': id, 'category': enumToString(_category), 'mainInformation': _mainInformation, 'secondaryInformation': _secondaryInformation, 'logs': _logs, 'createdAt': _createdAt?.format(), 'updatedAt': _updatedAt?.format()
  };

  static final QueryField ID = QueryField(fieldName: "feedbackMessage.id");
  static final QueryField CATEGORY = QueryField(fieldName: "category");
  static final QueryField MAININFORMATION = QueryField(fieldName: "mainInformation");
  static final QueryField SECONDARYINFORMATION = QueryField(fieldName: "secondaryInformation");
  static final QueryField LOGS = QueryField(fieldName: "logs");
  static var schema = Model.defineSchema(define: (ModelSchemaDefinition modelSchemaDefinition) {
    modelSchemaDefinition.name = "FeedbackMessage";
    modelSchemaDefinition.pluralName = "FeedbackMessages";
    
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
      key: FeedbackMessage.CATEGORY,
      isRequired: true,
      ofType: ModelFieldType(ModelFieldTypeEnum.enumeration)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: FeedbackMessage.MAININFORMATION,
      isRequired: true,
      ofType: ModelFieldType(ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: FeedbackMessage.SECONDARYINFORMATION,
      isRequired: false,
      ofType: ModelFieldType(ModelFieldTypeEnum.string)
    ));
    
    modelSchemaDefinition.addField(ModelFieldDefinition.field(
      key: FeedbackMessage.LOGS,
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

class _FeedbackMessageModelType extends ModelType<FeedbackMessage> {
  const _FeedbackMessageModelType();
  
  @override
  FeedbackMessage fromJson(Map<String, dynamic> jsonData) {
    return FeedbackMessage.fromJson(jsonData);
  }
}