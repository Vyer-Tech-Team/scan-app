// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'extraction_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ExtractionResult _$ExtractionResultFromJson(Map<String, dynamic> json) {
  return _ExtractionResult.fromJson(json);
}

/// @nodoc
mixin _$ExtractionResult {
  String? get studentName => throw _privateConstructorUsedError;
  String? get studentId => throw _privateConstructorUsedError;
  String? get headerRawText => throw _privateConstructorUsedError;
  List<ExtractedAnswer> get answers => throw _privateConstructorUsedError;

  /// Serializes this ExtractionResult to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ExtractionResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ExtractionResultCopyWith<ExtractionResult> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ExtractionResultCopyWith<$Res> {
  factory $ExtractionResultCopyWith(
    ExtractionResult value,
    $Res Function(ExtractionResult) then,
  ) = _$ExtractionResultCopyWithImpl<$Res, ExtractionResult>;
  @useResult
  $Res call({
    String? studentName,
    String? studentId,
    String? headerRawText,
    List<ExtractedAnswer> answers,
  });
}

/// @nodoc
class _$ExtractionResultCopyWithImpl<$Res, $Val extends ExtractionResult>
    implements $ExtractionResultCopyWith<$Res> {
  _$ExtractionResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ExtractionResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentName = freezed,
    Object? studentId = freezed,
    Object? headerRawText = freezed,
    Object? answers = null,
  }) {
    return _then(
      _value.copyWith(
            studentName: freezed == studentName
                ? _value.studentName
                : studentName // ignore: cast_nullable_to_non_nullable
                      as String?,
            studentId: freezed == studentId
                ? _value.studentId
                : studentId // ignore: cast_nullable_to_non_nullable
                      as String?,
            headerRawText: freezed == headerRawText
                ? _value.headerRawText
                : headerRawText // ignore: cast_nullable_to_non_nullable
                      as String?,
            answers: null == answers
                ? _value.answers
                : answers // ignore: cast_nullable_to_non_nullable
                      as List<ExtractedAnswer>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ExtractionResultImplCopyWith<$Res>
    implements $ExtractionResultCopyWith<$Res> {
  factory _$$ExtractionResultImplCopyWith(
    _$ExtractionResultImpl value,
    $Res Function(_$ExtractionResultImpl) then,
  ) = __$$ExtractionResultImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String? studentName,
    String? studentId,
    String? headerRawText,
    List<ExtractedAnswer> answers,
  });
}

/// @nodoc
class __$$ExtractionResultImplCopyWithImpl<$Res>
    extends _$ExtractionResultCopyWithImpl<$Res, _$ExtractionResultImpl>
    implements _$$ExtractionResultImplCopyWith<$Res> {
  __$$ExtractionResultImplCopyWithImpl(
    _$ExtractionResultImpl _value,
    $Res Function(_$ExtractionResultImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ExtractionResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentName = freezed,
    Object? studentId = freezed,
    Object? headerRawText = freezed,
    Object? answers = null,
  }) {
    return _then(
      _$ExtractionResultImpl(
        studentName: freezed == studentName
            ? _value.studentName
            : studentName // ignore: cast_nullable_to_non_nullable
                  as String?,
        studentId: freezed == studentId
            ? _value.studentId
            : studentId // ignore: cast_nullable_to_non_nullable
                  as String?,
        headerRawText: freezed == headerRawText
            ? _value.headerRawText
            : headerRawText // ignore: cast_nullable_to_non_nullable
                  as String?,
        answers: null == answers
            ? _value._answers
            : answers // ignore: cast_nullable_to_non_nullable
                  as List<ExtractedAnswer>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ExtractionResultImpl implements _ExtractionResult {
  const _$ExtractionResultImpl({
    this.studentName,
    this.studentId,
    this.headerRawText,
    required final List<ExtractedAnswer> answers,
  }) : _answers = answers;

  factory _$ExtractionResultImpl.fromJson(Map<String, dynamic> json) =>
      _$$ExtractionResultImplFromJson(json);

  @override
  final String? studentName;
  @override
  final String? studentId;
  @override
  final String? headerRawText;
  final List<ExtractedAnswer> _answers;
  @override
  List<ExtractedAnswer> get answers {
    if (_answers is EqualUnmodifiableListView) return _answers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_answers);
  }

  @override
  String toString() {
    return 'ExtractionResult(studentName: $studentName, studentId: $studentId, headerRawText: $headerRawText, answers: $answers)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ExtractionResultImpl &&
            (identical(other.studentName, studentName) ||
                other.studentName == studentName) &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId) &&
            (identical(other.headerRawText, headerRawText) ||
                other.headerRawText == headerRawText) &&
            const DeepCollectionEquality().equals(other._answers, _answers));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    studentName,
    studentId,
    headerRawText,
    const DeepCollectionEquality().hash(_answers),
  );

  /// Create a copy of ExtractionResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ExtractionResultImplCopyWith<_$ExtractionResultImpl> get copyWith =>
      __$$ExtractionResultImplCopyWithImpl<_$ExtractionResultImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ExtractionResultImplToJson(this);
  }
}

abstract class _ExtractionResult implements ExtractionResult {
  const factory _ExtractionResult({
    final String? studentName,
    final String? studentId,
    final String? headerRawText,
    required final List<ExtractedAnswer> answers,
  }) = _$ExtractionResultImpl;

  factory _ExtractionResult.fromJson(Map<String, dynamic> json) =
      _$ExtractionResultImpl.fromJson;

  @override
  String? get studentName;
  @override
  String? get studentId;
  @override
  String? get headerRawText;
  @override
  List<ExtractedAnswer> get answers;

  /// Create a copy of ExtractionResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ExtractionResultImplCopyWith<_$ExtractionResultImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ExtractedAnswer _$ExtractedAnswerFromJson(Map<String, dynamic> json) {
  return _ExtractedAnswer.fromJson(json);
}

/// @nodoc
mixin _$ExtractedAnswer {
  int get questionNumber => throw _privateConstructorUsedError;
  String get answer => throw _privateConstructorUsedError;
  double get confidence => throw _privateConstructorUsedError;
  bool get needsReview => throw _privateConstructorUsedError;
  String get zoneId => throw _privateConstructorUsedError;

  /// Serializes this ExtractedAnswer to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ExtractedAnswer
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ExtractedAnswerCopyWith<ExtractedAnswer> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ExtractedAnswerCopyWith<$Res> {
  factory $ExtractedAnswerCopyWith(
    ExtractedAnswer value,
    $Res Function(ExtractedAnswer) then,
  ) = _$ExtractedAnswerCopyWithImpl<$Res, ExtractedAnswer>;
  @useResult
  $Res call({
    int questionNumber,
    String answer,
    double confidence,
    bool needsReview,
    String zoneId,
  });
}

/// @nodoc
class _$ExtractedAnswerCopyWithImpl<$Res, $Val extends ExtractedAnswer>
    implements $ExtractedAnswerCopyWith<$Res> {
  _$ExtractedAnswerCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ExtractedAnswer
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? questionNumber = null,
    Object? answer = null,
    Object? confidence = null,
    Object? needsReview = null,
    Object? zoneId = null,
  }) {
    return _then(
      _value.copyWith(
            questionNumber: null == questionNumber
                ? _value.questionNumber
                : questionNumber // ignore: cast_nullable_to_non_nullable
                      as int,
            answer: null == answer
                ? _value.answer
                : answer // ignore: cast_nullable_to_non_nullable
                      as String,
            confidence: null == confidence
                ? _value.confidence
                : confidence // ignore: cast_nullable_to_non_nullable
                      as double,
            needsReview: null == needsReview
                ? _value.needsReview
                : needsReview // ignore: cast_nullable_to_non_nullable
                      as bool,
            zoneId: null == zoneId
                ? _value.zoneId
                : zoneId // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ExtractedAnswerImplCopyWith<$Res>
    implements $ExtractedAnswerCopyWith<$Res> {
  factory _$$ExtractedAnswerImplCopyWith(
    _$ExtractedAnswerImpl value,
    $Res Function(_$ExtractedAnswerImpl) then,
  ) = __$$ExtractedAnswerImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int questionNumber,
    String answer,
    double confidence,
    bool needsReview,
    String zoneId,
  });
}

/// @nodoc
class __$$ExtractedAnswerImplCopyWithImpl<$Res>
    extends _$ExtractedAnswerCopyWithImpl<$Res, _$ExtractedAnswerImpl>
    implements _$$ExtractedAnswerImplCopyWith<$Res> {
  __$$ExtractedAnswerImplCopyWithImpl(
    _$ExtractedAnswerImpl _value,
    $Res Function(_$ExtractedAnswerImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ExtractedAnswer
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? questionNumber = null,
    Object? answer = null,
    Object? confidence = null,
    Object? needsReview = null,
    Object? zoneId = null,
  }) {
    return _then(
      _$ExtractedAnswerImpl(
        questionNumber: null == questionNumber
            ? _value.questionNumber
            : questionNumber // ignore: cast_nullable_to_non_nullable
                  as int,
        answer: null == answer
            ? _value.answer
            : answer // ignore: cast_nullable_to_non_nullable
                  as String,
        confidence: null == confidence
            ? _value.confidence
            : confidence // ignore: cast_nullable_to_non_nullable
                  as double,
        needsReview: null == needsReview
            ? _value.needsReview
            : needsReview // ignore: cast_nullable_to_non_nullable
                  as bool,
        zoneId: null == zoneId
            ? _value.zoneId
            : zoneId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ExtractedAnswerImpl implements _ExtractedAnswer {
  const _$ExtractedAnswerImpl({
    required this.questionNumber,
    required this.answer,
    required this.confidence,
    required this.needsReview,
    required this.zoneId,
  });

  factory _$ExtractedAnswerImpl.fromJson(Map<String, dynamic> json) =>
      _$$ExtractedAnswerImplFromJson(json);

  @override
  final int questionNumber;
  @override
  final String answer;
  @override
  final double confidence;
  @override
  final bool needsReview;
  @override
  final String zoneId;

  @override
  String toString() {
    return 'ExtractedAnswer(questionNumber: $questionNumber, answer: $answer, confidence: $confidence, needsReview: $needsReview, zoneId: $zoneId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ExtractedAnswerImpl &&
            (identical(other.questionNumber, questionNumber) ||
                other.questionNumber == questionNumber) &&
            (identical(other.answer, answer) || other.answer == answer) &&
            (identical(other.confidence, confidence) ||
                other.confidence == confidence) &&
            (identical(other.needsReview, needsReview) ||
                other.needsReview == needsReview) &&
            (identical(other.zoneId, zoneId) || other.zoneId == zoneId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    questionNumber,
    answer,
    confidence,
    needsReview,
    zoneId,
  );

  /// Create a copy of ExtractedAnswer
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ExtractedAnswerImplCopyWith<_$ExtractedAnswerImpl> get copyWith =>
      __$$ExtractedAnswerImplCopyWithImpl<_$ExtractedAnswerImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ExtractedAnswerImplToJson(this);
  }
}

abstract class _ExtractedAnswer implements ExtractedAnswer {
  const factory _ExtractedAnswer({
    required final int questionNumber,
    required final String answer,
    required final double confidence,
    required final bool needsReview,
    required final String zoneId,
  }) = _$ExtractedAnswerImpl;

  factory _ExtractedAnswer.fromJson(Map<String, dynamic> json) =
      _$ExtractedAnswerImpl.fromJson;

  @override
  int get questionNumber;
  @override
  String get answer;
  @override
  double get confidence;
  @override
  bool get needsReview;
  @override
  String get zoneId;

  /// Create a copy of ExtractedAnswer
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ExtractedAnswerImplCopyWith<_$ExtractedAnswerImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
