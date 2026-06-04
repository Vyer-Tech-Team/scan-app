// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'assessment_template.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

AssessmentTemplate _$AssessmentTemplateFromJson(Map<String, dynamic> json) {
  return _AssessmentTemplate.fromJson(json);
}

/// @nodoc
mixin _$AssessmentTemplate {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get subject => throw _privateConstructorUsedError;
  List<TemplateZone> get zones => throw _privateConstructorUsedError;
  List<Question> get questions => throw _privateConstructorUsedError;
  GradingScheme get gradingScheme => throw _privateConstructorUsedError;
  Map<String, double> get gradeThresholds => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt =>
      throw _privateConstructorUsedError; // ignore: invalid_annotation_target
  @JsonKey(includeIfNull: false)
  String? get testId => throw _privateConstructorUsedError; // ignore: invalid_annotation_target
  @JsonKey(includeIfNull: false)
  int? get bankId => throw _privateConstructorUsedError;

  /// Serializes this AssessmentTemplate to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AssessmentTemplate
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AssessmentTemplateCopyWith<AssessmentTemplate> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AssessmentTemplateCopyWith<$Res> {
  factory $AssessmentTemplateCopyWith(
    AssessmentTemplate value,
    $Res Function(AssessmentTemplate) then,
  ) = _$AssessmentTemplateCopyWithImpl<$Res, AssessmentTemplate>;
  @useResult
  $Res call({
    String id,
    String name,
    String subject,
    List<TemplateZone> zones,
    List<Question> questions,
    GradingScheme gradingScheme,
    Map<String, double> gradeThresholds,
    DateTime createdAt,
    DateTime updatedAt,
    @JsonKey(includeIfNull: false) String? testId,
    @JsonKey(includeIfNull: false) int? bankId,
  });
}

/// @nodoc
class _$AssessmentTemplateCopyWithImpl<$Res, $Val extends AssessmentTemplate>
    implements $AssessmentTemplateCopyWith<$Res> {
  _$AssessmentTemplateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AssessmentTemplate
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? subject = null,
    Object? zones = null,
    Object? questions = null,
    Object? gradingScheme = null,
    Object? gradeThresholds = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? testId = freezed,
    Object? bankId = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            subject: null == subject
                ? _value.subject
                : subject // ignore: cast_nullable_to_non_nullable
                      as String,
            zones: null == zones
                ? _value.zones
                : zones // ignore: cast_nullable_to_non_nullable
                      as List<TemplateZone>,
            questions: null == questions
                ? _value.questions
                : questions // ignore: cast_nullable_to_non_nullable
                      as List<Question>,
            gradingScheme: null == gradingScheme
                ? _value.gradingScheme
                : gradingScheme // ignore: cast_nullable_to_non_nullable
                      as GradingScheme,
            gradeThresholds: null == gradeThresholds
                ? _value.gradeThresholds
                : gradeThresholds // ignore: cast_nullable_to_non_nullable
                      as Map<String, double>,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            updatedAt: null == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            testId: freezed == testId
                ? _value.testId
                : testId // ignore: cast_nullable_to_non_nullable
                      as String?,
            bankId: freezed == bankId
                ? _value.bankId
                : bankId // ignore: cast_nullable_to_non_nullable
                      as int?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AssessmentTemplateImplCopyWith<$Res>
    implements $AssessmentTemplateCopyWith<$Res> {
  factory _$$AssessmentTemplateImplCopyWith(
    _$AssessmentTemplateImpl value,
    $Res Function(_$AssessmentTemplateImpl) then,
  ) = __$$AssessmentTemplateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    String subject,
    List<TemplateZone> zones,
    List<Question> questions,
    GradingScheme gradingScheme,
    Map<String, double> gradeThresholds,
    DateTime createdAt,
    DateTime updatedAt,
    @JsonKey(includeIfNull: false) String? testId,
    @JsonKey(includeIfNull: false) int? bankId,
  });
}

/// @nodoc
class __$$AssessmentTemplateImplCopyWithImpl<$Res>
    extends _$AssessmentTemplateCopyWithImpl<$Res, _$AssessmentTemplateImpl>
    implements _$$AssessmentTemplateImplCopyWith<$Res> {
  __$$AssessmentTemplateImplCopyWithImpl(
    _$AssessmentTemplateImpl _value,
    $Res Function(_$AssessmentTemplateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AssessmentTemplate
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? subject = null,
    Object? zones = null,
    Object? questions = null,
    Object? gradingScheme = null,
    Object? gradeThresholds = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? testId = freezed,
    Object? bankId = freezed,
  }) {
    return _then(
      _$AssessmentTemplateImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        subject: null == subject
            ? _value.subject
            : subject // ignore: cast_nullable_to_non_nullable
                  as String,
        zones: null == zones
            ? _value._zones
            : zones // ignore: cast_nullable_to_non_nullable
                  as List<TemplateZone>,
        questions: null == questions
            ? _value._questions
            : questions // ignore: cast_nullable_to_non_nullable
                  as List<Question>,
        gradingScheme: null == gradingScheme
            ? _value.gradingScheme
            : gradingScheme // ignore: cast_nullable_to_non_nullable
                  as GradingScheme,
        gradeThresholds: null == gradeThresholds
            ? _value._gradeThresholds
            : gradeThresholds // ignore: cast_nullable_to_non_nullable
                  as Map<String, double>,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        updatedAt: null == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        testId: freezed == testId
            ? _value.testId
            : testId // ignore: cast_nullable_to_non_nullable
                  as String?,
        bankId: freezed == bankId
            ? _value.bankId
            : bankId // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$AssessmentTemplateImpl implements _AssessmentTemplate {
  const _$AssessmentTemplateImpl({
    required this.id,
    required this.name,
    required this.subject,
    required final List<TemplateZone> zones,
    required final List<Question> questions,
    required this.gradingScheme,
    required final Map<String, double> gradeThresholds,
    required this.createdAt,
    required this.updatedAt,
    @JsonKey(includeIfNull: false) this.testId,
    @JsonKey(includeIfNull: false) this.bankId,
  }) : _zones = zones,
       _questions = questions,
       _gradeThresholds = gradeThresholds;

  factory _$AssessmentTemplateImpl.fromJson(Map<String, dynamic> json) =>
      _$$AssessmentTemplateImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String subject;
  final List<TemplateZone> _zones;
  @override
  List<TemplateZone> get zones {
    if (_zones is EqualUnmodifiableListView) return _zones;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_zones);
  }

  final List<Question> _questions;
  @override
  List<Question> get questions {
    if (_questions is EqualUnmodifiableListView) return _questions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_questions);
  }

  @override
  final GradingScheme gradingScheme;
  final Map<String, double> _gradeThresholds;
  @override
  Map<String, double> get gradeThresholds {
    if (_gradeThresholds is EqualUnmodifiableMapView) return _gradeThresholds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_gradeThresholds);
  }

  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  // ignore: invalid_annotation_target
  @override
  @JsonKey(includeIfNull: false)
  final String? testId;
  // ignore: invalid_annotation_target
  @override
  @JsonKey(includeIfNull: false)
  final int? bankId;

  @override
  String toString() {
    return 'AssessmentTemplate(id: $id, name: $name, subject: $subject, zones: $zones, questions: $questions, gradingScheme: $gradingScheme, gradeThresholds: $gradeThresholds, createdAt: $createdAt, updatedAt: $updatedAt, testId: $testId, bankId: $bankId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AssessmentTemplateImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.subject, subject) || other.subject == subject) &&
            const DeepCollectionEquality().equals(other._zones, _zones) &&
            const DeepCollectionEquality().equals(
              other._questions,
              _questions,
            ) &&
            (identical(other.gradingScheme, gradingScheme) ||
                other.gradingScheme == gradingScheme) &&
            const DeepCollectionEquality().equals(
              other._gradeThresholds,
              _gradeThresholds,
            ) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.testId, testId) || other.testId == testId) &&
            (identical(other.bankId, bankId) || other.bankId == bankId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    subject,
    const DeepCollectionEquality().hash(_zones),
    const DeepCollectionEquality().hash(_questions),
    gradingScheme,
    const DeepCollectionEquality().hash(_gradeThresholds),
    createdAt,
    updatedAt,
    testId,
    bankId,
  );

  /// Create a copy of AssessmentTemplate
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AssessmentTemplateImplCopyWith<_$AssessmentTemplateImpl> get copyWith =>
      __$$AssessmentTemplateImplCopyWithImpl<_$AssessmentTemplateImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$AssessmentTemplateImplToJson(this);
  }
}

abstract class _AssessmentTemplate implements AssessmentTemplate {
  const factory _AssessmentTemplate({
    required final String id,
    required final String name,
    required final String subject,
    required final List<TemplateZone> zones,
    required final List<Question> questions,
    required final GradingScheme gradingScheme,
    required final Map<String, double> gradeThresholds,
    required final DateTime createdAt,
    required final DateTime updatedAt,
    @JsonKey(includeIfNull: false) final String? testId,
    @JsonKey(includeIfNull: false) final int? bankId,
  }) = _$AssessmentTemplateImpl;

  factory _AssessmentTemplate.fromJson(Map<String, dynamic> json) =
      _$AssessmentTemplateImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get subject;
  @override
  List<TemplateZone> get zones;
  @override
  List<Question> get questions;
  @override
  GradingScheme get gradingScheme;
  @override
  Map<String, double> get gradeThresholds;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt; // ignore: invalid_annotation_target
  @override
  @JsonKey(includeIfNull: false)
  String? get testId; // ignore: invalid_annotation_target
  @override
  @JsonKey(includeIfNull: false)
  int? get bankId;

  /// Create a copy of AssessmentTemplate
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AssessmentTemplateImplCopyWith<_$AssessmentTemplateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TemplateZone _$TemplateZoneFromJson(Map<String, dynamic> json) {
  return _TemplateZone.fromJson(json);
}

/// @nodoc
mixin _$TemplateZone {
  String get id => throw _privateConstructorUsedError;
  ZoneType get type => throw _privateConstructorUsedError;
  String get label => throw _privateConstructorUsedError;
  ZoneRect get rect => throw _privateConstructorUsedError;
  QuestionRange? get questionRange => throw _privateConstructorUsedError;
  HeaderConfig? get headerConfig => throw _privateConstructorUsedError;

  /// Serializes this TemplateZone to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TemplateZone
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TemplateZoneCopyWith<TemplateZone> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TemplateZoneCopyWith<$Res> {
  factory $TemplateZoneCopyWith(
    TemplateZone value,
    $Res Function(TemplateZone) then,
  ) = _$TemplateZoneCopyWithImpl<$Res, TemplateZone>;
  @useResult
  $Res call({
    String id,
    ZoneType type,
    String label,
    ZoneRect rect,
    QuestionRange? questionRange,
    HeaderConfig? headerConfig,
  });

  $ZoneRectCopyWith<$Res> get rect;
  $QuestionRangeCopyWith<$Res>? get questionRange;
  $HeaderConfigCopyWith<$Res>? get headerConfig;
}

/// @nodoc
class _$TemplateZoneCopyWithImpl<$Res, $Val extends TemplateZone>
    implements $TemplateZoneCopyWith<$Res> {
  _$TemplateZoneCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TemplateZone
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? label = null,
    Object? rect = null,
    Object? questionRange = freezed,
    Object? headerConfig = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as ZoneType,
            label: null == label
                ? _value.label
                : label // ignore: cast_nullable_to_non_nullable
                      as String,
            rect: null == rect
                ? _value.rect
                : rect // ignore: cast_nullable_to_non_nullable
                      as ZoneRect,
            questionRange: freezed == questionRange
                ? _value.questionRange
                : questionRange // ignore: cast_nullable_to_non_nullable
                      as QuestionRange?,
            headerConfig: freezed == headerConfig
                ? _value.headerConfig
                : headerConfig // ignore: cast_nullable_to_non_nullable
                      as HeaderConfig?,
          )
          as $Val,
    );
  }

  /// Create a copy of TemplateZone
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ZoneRectCopyWith<$Res> get rect {
    return $ZoneRectCopyWith<$Res>(_value.rect, (value) {
      return _then(_value.copyWith(rect: value) as $Val);
    });
  }

  /// Create a copy of TemplateZone
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $QuestionRangeCopyWith<$Res>? get questionRange {
    if (_value.questionRange == null) {
      return null;
    }

    return $QuestionRangeCopyWith<$Res>(_value.questionRange!, (value) {
      return _then(_value.copyWith(questionRange: value) as $Val);
    });
  }

  /// Create a copy of TemplateZone
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $HeaderConfigCopyWith<$Res>? get headerConfig {
    if (_value.headerConfig == null) {
      return null;
    }

    return $HeaderConfigCopyWith<$Res>(_value.headerConfig!, (value) {
      return _then(_value.copyWith(headerConfig: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$TemplateZoneImplCopyWith<$Res>
    implements $TemplateZoneCopyWith<$Res> {
  factory _$$TemplateZoneImplCopyWith(
    _$TemplateZoneImpl value,
    $Res Function(_$TemplateZoneImpl) then,
  ) = __$$TemplateZoneImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    ZoneType type,
    String label,
    ZoneRect rect,
    QuestionRange? questionRange,
    HeaderConfig? headerConfig,
  });

  @override
  $ZoneRectCopyWith<$Res> get rect;
  @override
  $QuestionRangeCopyWith<$Res>? get questionRange;
  @override
  $HeaderConfigCopyWith<$Res>? get headerConfig;
}

/// @nodoc
class __$$TemplateZoneImplCopyWithImpl<$Res>
    extends _$TemplateZoneCopyWithImpl<$Res, _$TemplateZoneImpl>
    implements _$$TemplateZoneImplCopyWith<$Res> {
  __$$TemplateZoneImplCopyWithImpl(
    _$TemplateZoneImpl _value,
    $Res Function(_$TemplateZoneImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TemplateZone
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? label = null,
    Object? rect = null,
    Object? questionRange = freezed,
    Object? headerConfig = freezed,
  }) {
    return _then(
      _$TemplateZoneImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as ZoneType,
        label: null == label
            ? _value.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String,
        rect: null == rect
            ? _value.rect
            : rect // ignore: cast_nullable_to_non_nullable
                  as ZoneRect,
        questionRange: freezed == questionRange
            ? _value.questionRange
            : questionRange // ignore: cast_nullable_to_non_nullable
                  as QuestionRange?,
        headerConfig: freezed == headerConfig
            ? _value.headerConfig
            : headerConfig // ignore: cast_nullable_to_non_nullable
                  as HeaderConfig?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TemplateZoneImpl implements _TemplateZone {
  const _$TemplateZoneImpl({
    required this.id,
    required this.type,
    required this.label,
    required this.rect,
    this.questionRange,
    this.headerConfig,
  });

  factory _$TemplateZoneImpl.fromJson(Map<String, dynamic> json) =>
      _$$TemplateZoneImplFromJson(json);

  @override
  final String id;
  @override
  final ZoneType type;
  @override
  final String label;
  @override
  final ZoneRect rect;
  @override
  final QuestionRange? questionRange;
  @override
  final HeaderConfig? headerConfig;

  @override
  String toString() {
    return 'TemplateZone(id: $id, type: $type, label: $label, rect: $rect, questionRange: $questionRange, headerConfig: $headerConfig)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TemplateZoneImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.rect, rect) || other.rect == rect) &&
            (identical(other.questionRange, questionRange) ||
                other.questionRange == questionRange) &&
            (identical(other.headerConfig, headerConfig) ||
                other.headerConfig == headerConfig));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    type,
    label,
    rect,
    questionRange,
    headerConfig,
  );

  /// Create a copy of TemplateZone
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TemplateZoneImplCopyWith<_$TemplateZoneImpl> get copyWith =>
      __$$TemplateZoneImplCopyWithImpl<_$TemplateZoneImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TemplateZoneImplToJson(this);
  }
}

abstract class _TemplateZone implements TemplateZone {
  const factory _TemplateZone({
    required final String id,
    required final ZoneType type,
    required final String label,
    required final ZoneRect rect,
    final QuestionRange? questionRange,
    final HeaderConfig? headerConfig,
  }) = _$TemplateZoneImpl;

  factory _TemplateZone.fromJson(Map<String, dynamic> json) =
      _$TemplateZoneImpl.fromJson;

  @override
  String get id;
  @override
  ZoneType get type;
  @override
  String get label;
  @override
  ZoneRect get rect;
  @override
  QuestionRange? get questionRange;
  @override
  HeaderConfig? get headerConfig;

  /// Create a copy of TemplateZone
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TemplateZoneImplCopyWith<_$TemplateZoneImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ZoneRect _$ZoneRectFromJson(Map<String, dynamic> json) {
  return _ZoneRect.fromJson(json);
}

/// @nodoc
mixin _$ZoneRect {
  double get left => throw _privateConstructorUsedError;
  double get top => throw _privateConstructorUsedError;
  double get width => throw _privateConstructorUsedError;
  double get height => throw _privateConstructorUsedError;

  /// Serializes this ZoneRect to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ZoneRect
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ZoneRectCopyWith<ZoneRect> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ZoneRectCopyWith<$Res> {
  factory $ZoneRectCopyWith(ZoneRect value, $Res Function(ZoneRect) then) =
      _$ZoneRectCopyWithImpl<$Res, ZoneRect>;
  @useResult
  $Res call({double left, double top, double width, double height});
}

/// @nodoc
class _$ZoneRectCopyWithImpl<$Res, $Val extends ZoneRect>
    implements $ZoneRectCopyWith<$Res> {
  _$ZoneRectCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ZoneRect
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? left = null,
    Object? top = null,
    Object? width = null,
    Object? height = null,
  }) {
    return _then(
      _value.copyWith(
            left: null == left
                ? _value.left
                : left // ignore: cast_nullable_to_non_nullable
                      as double,
            top: null == top
                ? _value.top
                : top // ignore: cast_nullable_to_non_nullable
                      as double,
            width: null == width
                ? _value.width
                : width // ignore: cast_nullable_to_non_nullable
                      as double,
            height: null == height
                ? _value.height
                : height // ignore: cast_nullable_to_non_nullable
                      as double,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ZoneRectImplCopyWith<$Res>
    implements $ZoneRectCopyWith<$Res> {
  factory _$$ZoneRectImplCopyWith(
    _$ZoneRectImpl value,
    $Res Function(_$ZoneRectImpl) then,
  ) = __$$ZoneRectImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({double left, double top, double width, double height});
}

/// @nodoc
class __$$ZoneRectImplCopyWithImpl<$Res>
    extends _$ZoneRectCopyWithImpl<$Res, _$ZoneRectImpl>
    implements _$$ZoneRectImplCopyWith<$Res> {
  __$$ZoneRectImplCopyWithImpl(
    _$ZoneRectImpl _value,
    $Res Function(_$ZoneRectImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ZoneRect
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? left = null,
    Object? top = null,
    Object? width = null,
    Object? height = null,
  }) {
    return _then(
      _$ZoneRectImpl(
        left: null == left
            ? _value.left
            : left // ignore: cast_nullable_to_non_nullable
                  as double,
        top: null == top
            ? _value.top
            : top // ignore: cast_nullable_to_non_nullable
                  as double,
        width: null == width
            ? _value.width
            : width // ignore: cast_nullable_to_non_nullable
                  as double,
        height: null == height
            ? _value.height
            : height // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ZoneRectImpl implements _ZoneRect {
  const _$ZoneRectImpl({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  factory _$ZoneRectImpl.fromJson(Map<String, dynamic> json) =>
      _$$ZoneRectImplFromJson(json);

  @override
  final double left;
  @override
  final double top;
  @override
  final double width;
  @override
  final double height;

  @override
  String toString() {
    return 'ZoneRect(left: $left, top: $top, width: $width, height: $height)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ZoneRectImpl &&
            (identical(other.left, left) || other.left == left) &&
            (identical(other.top, top) || other.top == top) &&
            (identical(other.width, width) || other.width == width) &&
            (identical(other.height, height) || other.height == height));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, left, top, width, height);

  /// Create a copy of ZoneRect
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ZoneRectImplCopyWith<_$ZoneRectImpl> get copyWith =>
      __$$ZoneRectImplCopyWithImpl<_$ZoneRectImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ZoneRectImplToJson(this);
  }
}

abstract class _ZoneRect implements ZoneRect {
  const factory _ZoneRect({
    required final double left,
    required final double top,
    required final double width,
    required final double height,
  }) = _$ZoneRectImpl;

  factory _ZoneRect.fromJson(Map<String, dynamic> json) =
      _$ZoneRectImpl.fromJson;

  @override
  double get left;
  @override
  double get top;
  @override
  double get width;
  @override
  double get height;

  /// Create a copy of ZoneRect
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ZoneRectImplCopyWith<_$ZoneRectImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

QuestionRange _$QuestionRangeFromJson(Map<String, dynamic> json) {
  return _QuestionRange.fromJson(json);
}

/// @nodoc
mixin _$QuestionRange {
  int get start => throw _privateConstructorUsedError;
  int get end => throw _privateConstructorUsedError;

  /// Serializes this QuestionRange to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of QuestionRange
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $QuestionRangeCopyWith<QuestionRange> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $QuestionRangeCopyWith<$Res> {
  factory $QuestionRangeCopyWith(
    QuestionRange value,
    $Res Function(QuestionRange) then,
  ) = _$QuestionRangeCopyWithImpl<$Res, QuestionRange>;
  @useResult
  $Res call({int start, int end});
}

/// @nodoc
class _$QuestionRangeCopyWithImpl<$Res, $Val extends QuestionRange>
    implements $QuestionRangeCopyWith<$Res> {
  _$QuestionRangeCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of QuestionRange
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? start = null, Object? end = null}) {
    return _then(
      _value.copyWith(
            start: null == start
                ? _value.start
                : start // ignore: cast_nullable_to_non_nullable
                      as int,
            end: null == end
                ? _value.end
                : end // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$QuestionRangeImplCopyWith<$Res>
    implements $QuestionRangeCopyWith<$Res> {
  factory _$$QuestionRangeImplCopyWith(
    _$QuestionRangeImpl value,
    $Res Function(_$QuestionRangeImpl) then,
  ) = __$$QuestionRangeImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int start, int end});
}

/// @nodoc
class __$$QuestionRangeImplCopyWithImpl<$Res>
    extends _$QuestionRangeCopyWithImpl<$Res, _$QuestionRangeImpl>
    implements _$$QuestionRangeImplCopyWith<$Res> {
  __$$QuestionRangeImplCopyWithImpl(
    _$QuestionRangeImpl _value,
    $Res Function(_$QuestionRangeImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of QuestionRange
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? start = null, Object? end = null}) {
    return _then(
      _$QuestionRangeImpl(
        start: null == start
            ? _value.start
            : start // ignore: cast_nullable_to_non_nullable
                  as int,
        end: null == end
            ? _value.end
            : end // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$QuestionRangeImpl implements _QuestionRange {
  const _$QuestionRangeImpl({required this.start, required this.end});

  factory _$QuestionRangeImpl.fromJson(Map<String, dynamic> json) =>
      _$$QuestionRangeImplFromJson(json);

  @override
  final int start;
  @override
  final int end;

  @override
  String toString() {
    return 'QuestionRange(start: $start, end: $end)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$QuestionRangeImpl &&
            (identical(other.start, start) || other.start == start) &&
            (identical(other.end, end) || other.end == end));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, start, end);

  /// Create a copy of QuestionRange
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$QuestionRangeImplCopyWith<_$QuestionRangeImpl> get copyWith =>
      __$$QuestionRangeImplCopyWithImpl<_$QuestionRangeImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$QuestionRangeImplToJson(this);
  }
}

abstract class _QuestionRange implements QuestionRange {
  const factory _QuestionRange({
    required final int start,
    required final int end,
  }) = _$QuestionRangeImpl;

  factory _QuestionRange.fromJson(Map<String, dynamic> json) =
      _$QuestionRangeImpl.fromJson;

  @override
  int get start;
  @override
  int get end;

  /// Create a copy of QuestionRange
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$QuestionRangeImplCopyWith<_$QuestionRangeImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

HeaderConfig _$HeaderConfigFromJson(Map<String, dynamic> json) {
  return _HeaderConfig.fromJson(json);
}

/// @nodoc
mixin _$HeaderConfig {
  int get nameLineIndex => throw _privateConstructorUsedError;
  int? get idLineIndex => throw _privateConstructorUsedError;

  /// Serializes this HeaderConfig to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of HeaderConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HeaderConfigCopyWith<HeaderConfig> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HeaderConfigCopyWith<$Res> {
  factory $HeaderConfigCopyWith(
    HeaderConfig value,
    $Res Function(HeaderConfig) then,
  ) = _$HeaderConfigCopyWithImpl<$Res, HeaderConfig>;
  @useResult
  $Res call({int nameLineIndex, int? idLineIndex});
}

/// @nodoc
class _$HeaderConfigCopyWithImpl<$Res, $Val extends HeaderConfig>
    implements $HeaderConfigCopyWith<$Res> {
  _$HeaderConfigCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HeaderConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? nameLineIndex = null, Object? idLineIndex = freezed}) {
    return _then(
      _value.copyWith(
            nameLineIndex: null == nameLineIndex
                ? _value.nameLineIndex
                : nameLineIndex // ignore: cast_nullable_to_non_nullable
                      as int,
            idLineIndex: freezed == idLineIndex
                ? _value.idLineIndex
                : idLineIndex // ignore: cast_nullable_to_non_nullable
                      as int?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$HeaderConfigImplCopyWith<$Res>
    implements $HeaderConfigCopyWith<$Res> {
  factory _$$HeaderConfigImplCopyWith(
    _$HeaderConfigImpl value,
    $Res Function(_$HeaderConfigImpl) then,
  ) = __$$HeaderConfigImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int nameLineIndex, int? idLineIndex});
}

/// @nodoc
class __$$HeaderConfigImplCopyWithImpl<$Res>
    extends _$HeaderConfigCopyWithImpl<$Res, _$HeaderConfigImpl>
    implements _$$HeaderConfigImplCopyWith<$Res> {
  __$$HeaderConfigImplCopyWithImpl(
    _$HeaderConfigImpl _value,
    $Res Function(_$HeaderConfigImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of HeaderConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? nameLineIndex = null, Object? idLineIndex = freezed}) {
    return _then(
      _$HeaderConfigImpl(
        nameLineIndex: null == nameLineIndex
            ? _value.nameLineIndex
            : nameLineIndex // ignore: cast_nullable_to_non_nullable
                  as int,
        idLineIndex: freezed == idLineIndex
            ? _value.idLineIndex
            : idLineIndex // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$HeaderConfigImpl implements _HeaderConfig {
  const _$HeaderConfigImpl({this.nameLineIndex = 0, this.idLineIndex});

  factory _$HeaderConfigImpl.fromJson(Map<String, dynamic> json) =>
      _$$HeaderConfigImplFromJson(json);

  @override
  @JsonKey()
  final int nameLineIndex;
  @override
  final int? idLineIndex;

  @override
  String toString() {
    return 'HeaderConfig(nameLineIndex: $nameLineIndex, idLineIndex: $idLineIndex)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HeaderConfigImpl &&
            (identical(other.nameLineIndex, nameLineIndex) ||
                other.nameLineIndex == nameLineIndex) &&
            (identical(other.idLineIndex, idLineIndex) ||
                other.idLineIndex == idLineIndex));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, nameLineIndex, idLineIndex);

  /// Create a copy of HeaderConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HeaderConfigImplCopyWith<_$HeaderConfigImpl> get copyWith =>
      __$$HeaderConfigImplCopyWithImpl<_$HeaderConfigImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$HeaderConfigImplToJson(this);
  }
}

abstract class _HeaderConfig implements HeaderConfig {
  const factory _HeaderConfig({
    final int nameLineIndex,
    final int? idLineIndex,
  }) = _$HeaderConfigImpl;

  factory _HeaderConfig.fromJson(Map<String, dynamic> json) =
      _$HeaderConfigImpl.fromJson;

  @override
  int get nameLineIndex;
  @override
  int? get idLineIndex;

  /// Create a copy of HeaderConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HeaderConfigImplCopyWith<_$HeaderConfigImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Question _$QuestionFromJson(Map<String, dynamic> json) {
  return _Question.fromJson(json);
}

/// @nodoc
mixin _$Question {
  String get id => throw _privateConstructorUsedError;
  int get number => throw _privateConstructorUsedError;
  QuestionType get type => throw _privateConstructorUsedError;
  String get correctAnswer => throw _privateConstructorUsedError;
  double get points =>
      throw _privateConstructorUsedError; // ignore: invalid_annotation_target
  @JsonKey(includeIfNull: false)
  String? get expression => throw _privateConstructorUsedError;

  /// Serializes this Question to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Question
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $QuestionCopyWith<Question> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $QuestionCopyWith<$Res> {
  factory $QuestionCopyWith(Question value, $Res Function(Question) then) =
      _$QuestionCopyWithImpl<$Res, Question>;
  @useResult
  $Res call({
    String id,
    int number,
    QuestionType type,
    String correctAnswer,
    double points,
    @JsonKey(includeIfNull: false) String? expression,
  });
}

/// @nodoc
class _$QuestionCopyWithImpl<$Res, $Val extends Question>
    implements $QuestionCopyWith<$Res> {
  _$QuestionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Question
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? number = null,
    Object? type = null,
    Object? correctAnswer = null,
    Object? points = null,
    Object? expression = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            number: null == number
                ? _value.number
                : number // ignore: cast_nullable_to_non_nullable
                      as int,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as QuestionType,
            correctAnswer: null == correctAnswer
                ? _value.correctAnswer
                : correctAnswer // ignore: cast_nullable_to_non_nullable
                      as String,
            points: null == points
                ? _value.points
                : points // ignore: cast_nullable_to_non_nullable
                      as double,
            expression: freezed == expression
                ? _value.expression
                : expression // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$QuestionImplCopyWith<$Res>
    implements $QuestionCopyWith<$Res> {
  factory _$$QuestionImplCopyWith(
    _$QuestionImpl value,
    $Res Function(_$QuestionImpl) then,
  ) = __$$QuestionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    int number,
    QuestionType type,
    String correctAnswer,
    double points,
    @JsonKey(includeIfNull: false) String? expression,
  });
}

/// @nodoc
class __$$QuestionImplCopyWithImpl<$Res>
    extends _$QuestionCopyWithImpl<$Res, _$QuestionImpl>
    implements _$$QuestionImplCopyWith<$Res> {
  __$$QuestionImplCopyWithImpl(
    _$QuestionImpl _value,
    $Res Function(_$QuestionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Question
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? number = null,
    Object? type = null,
    Object? correctAnswer = null,
    Object? points = null,
    Object? expression = freezed,
  }) {
    return _then(
      _$QuestionImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        number: null == number
            ? _value.number
            : number // ignore: cast_nullable_to_non_nullable
                  as int,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as QuestionType,
        correctAnswer: null == correctAnswer
            ? _value.correctAnswer
            : correctAnswer // ignore: cast_nullable_to_non_nullable
                  as String,
        points: null == points
            ? _value.points
            : points // ignore: cast_nullable_to_non_nullable
                  as double,
        expression: freezed == expression
            ? _value.expression
            : expression // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$QuestionImpl implements _Question {
  const _$QuestionImpl({
    required this.id,
    required this.number,
    required this.type,
    required this.correctAnswer,
    this.points = 1.0,
    @JsonKey(includeIfNull: false) this.expression,
  });

  factory _$QuestionImpl.fromJson(Map<String, dynamic> json) =>
      _$$QuestionImplFromJson(json);

  @override
  final String id;
  @override
  final int number;
  @override
  final QuestionType type;
  @override
  final String correctAnswer;
  @override
  @JsonKey()
  final double points;
  // ignore: invalid_annotation_target
  @override
  @JsonKey(includeIfNull: false)
  final String? expression;

  @override
  String toString() {
    return 'Question(id: $id, number: $number, type: $type, correctAnswer: $correctAnswer, points: $points, expression: $expression)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$QuestionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.number, number) || other.number == number) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.correctAnswer, correctAnswer) ||
                other.correctAnswer == correctAnswer) &&
            (identical(other.points, points) || other.points == points) &&
            (identical(other.expression, expression) ||
                other.expression == expression));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    number,
    type,
    correctAnswer,
    points,
    expression,
  );

  /// Create a copy of Question
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$QuestionImplCopyWith<_$QuestionImpl> get copyWith =>
      __$$QuestionImplCopyWithImpl<_$QuestionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$QuestionImplToJson(this);
  }
}

abstract class _Question implements Question {
  const factory _Question({
    required final String id,
    required final int number,
    required final QuestionType type,
    required final String correctAnswer,
    final double points,
    @JsonKey(includeIfNull: false) final String? expression,
  }) = _$QuestionImpl;

  factory _Question.fromJson(Map<String, dynamic> json) =
      _$QuestionImpl.fromJson;

  @override
  String get id;
  @override
  int get number;
  @override
  QuestionType get type;
  @override
  String get correctAnswer;
  @override
  double get points; // ignore: invalid_annotation_target
  @override
  @JsonKey(includeIfNull: false)
  String? get expression;

  /// Create a copy of Question
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$QuestionImplCopyWith<_$QuestionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
