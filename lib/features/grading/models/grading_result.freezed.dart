// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'grading_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

GradingResult _$GradingResultFromJson(Map<String, dynamic> json) {
  return _GradingResult.fromJson(json);
}

/// @nodoc
mixin _$GradingResult {
  String get id => throw _privateConstructorUsedError;
  String get templateId => throw _privateConstructorUsedError;
  String get templateName => throw _privateConstructorUsedError;
  String? get studentName => throw _privateConstructorUsedError;
  String? get studentId => throw _privateConstructorUsedError;
  String? get extractedHeaderText => throw _privateConstructorUsedError;
  List<AnswerResult> get answers => throw _privateConstructorUsedError;
  double get totalScore => throw _privateConstructorUsedError;
  double get maxScore => throw _privateConstructorUsedError;
  double get percentage => throw _privateConstructorUsedError;
  String get letterGrade => throw _privateConstructorUsedError;
  DateTime get scannedAt => throw _privateConstructorUsedError;

  /// Serializes this GradingResult to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of GradingResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $GradingResultCopyWith<GradingResult> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GradingResultCopyWith<$Res> {
  factory $GradingResultCopyWith(
    GradingResult value,
    $Res Function(GradingResult) then,
  ) = _$GradingResultCopyWithImpl<$Res, GradingResult>;
  @useResult
  $Res call({
    String id,
    String templateId,
    String templateName,
    String? studentName,
    String? studentId,
    String? extractedHeaderText,
    List<AnswerResult> answers,
    double totalScore,
    double maxScore,
    double percentage,
    String letterGrade,
    DateTime scannedAt,
  });
}

/// @nodoc
class _$GradingResultCopyWithImpl<$Res, $Val extends GradingResult>
    implements $GradingResultCopyWith<$Res> {
  _$GradingResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of GradingResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? templateId = null,
    Object? templateName = null,
    Object? studentName = freezed,
    Object? studentId = freezed,
    Object? extractedHeaderText = freezed,
    Object? answers = null,
    Object? totalScore = null,
    Object? maxScore = null,
    Object? percentage = null,
    Object? letterGrade = null,
    Object? scannedAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            templateId: null == templateId
                ? _value.templateId
                : templateId // ignore: cast_nullable_to_non_nullable
                      as String,
            templateName: null == templateName
                ? _value.templateName
                : templateName // ignore: cast_nullable_to_non_nullable
                      as String,
            studentName: freezed == studentName
                ? _value.studentName
                : studentName // ignore: cast_nullable_to_non_nullable
                      as String?,
            studentId: freezed == studentId
                ? _value.studentId
                : studentId // ignore: cast_nullable_to_non_nullable
                      as String?,
            extractedHeaderText: freezed == extractedHeaderText
                ? _value.extractedHeaderText
                : extractedHeaderText // ignore: cast_nullable_to_non_nullable
                      as String?,
            answers: null == answers
                ? _value.answers
                : answers // ignore: cast_nullable_to_non_nullable
                      as List<AnswerResult>,
            totalScore: null == totalScore
                ? _value.totalScore
                : totalScore // ignore: cast_nullable_to_non_nullable
                      as double,
            maxScore: null == maxScore
                ? _value.maxScore
                : maxScore // ignore: cast_nullable_to_non_nullable
                      as double,
            percentage: null == percentage
                ? _value.percentage
                : percentage // ignore: cast_nullable_to_non_nullable
                      as double,
            letterGrade: null == letterGrade
                ? _value.letterGrade
                : letterGrade // ignore: cast_nullable_to_non_nullable
                      as String,
            scannedAt: null == scannedAt
                ? _value.scannedAt
                : scannedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$GradingResultImplCopyWith<$Res>
    implements $GradingResultCopyWith<$Res> {
  factory _$$GradingResultImplCopyWith(
    _$GradingResultImpl value,
    $Res Function(_$GradingResultImpl) then,
  ) = __$$GradingResultImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String templateId,
    String templateName,
    String? studentName,
    String? studentId,
    String? extractedHeaderText,
    List<AnswerResult> answers,
    double totalScore,
    double maxScore,
    double percentage,
    String letterGrade,
    DateTime scannedAt,
  });
}

/// @nodoc
class __$$GradingResultImplCopyWithImpl<$Res>
    extends _$GradingResultCopyWithImpl<$Res, _$GradingResultImpl>
    implements _$$GradingResultImplCopyWith<$Res> {
  __$$GradingResultImplCopyWithImpl(
    _$GradingResultImpl _value,
    $Res Function(_$GradingResultImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of GradingResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? templateId = null,
    Object? templateName = null,
    Object? studentName = freezed,
    Object? studentId = freezed,
    Object? extractedHeaderText = freezed,
    Object? answers = null,
    Object? totalScore = null,
    Object? maxScore = null,
    Object? percentage = null,
    Object? letterGrade = null,
    Object? scannedAt = null,
  }) {
    return _then(
      _$GradingResultImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        templateId: null == templateId
            ? _value.templateId
            : templateId // ignore: cast_nullable_to_non_nullable
                  as String,
        templateName: null == templateName
            ? _value.templateName
            : templateName // ignore: cast_nullable_to_non_nullable
                  as String,
        studentName: freezed == studentName
            ? _value.studentName
            : studentName // ignore: cast_nullable_to_non_nullable
                  as String?,
        studentId: freezed == studentId
            ? _value.studentId
            : studentId // ignore: cast_nullable_to_non_nullable
                  as String?,
        extractedHeaderText: freezed == extractedHeaderText
            ? _value.extractedHeaderText
            : extractedHeaderText // ignore: cast_nullable_to_non_nullable
                  as String?,
        answers: null == answers
            ? _value._answers
            : answers // ignore: cast_nullable_to_non_nullable
                  as List<AnswerResult>,
        totalScore: null == totalScore
            ? _value.totalScore
            : totalScore // ignore: cast_nullable_to_non_nullable
                  as double,
        maxScore: null == maxScore
            ? _value.maxScore
            : maxScore // ignore: cast_nullable_to_non_nullable
                  as double,
        percentage: null == percentage
            ? _value.percentage
            : percentage // ignore: cast_nullable_to_non_nullable
                  as double,
        letterGrade: null == letterGrade
            ? _value.letterGrade
            : letterGrade // ignore: cast_nullable_to_non_nullable
                  as String,
        scannedAt: null == scannedAt
            ? _value.scannedAt
            : scannedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$GradingResultImpl implements _GradingResult {
  const _$GradingResultImpl({
    required this.id,
    required this.templateId,
    required this.templateName,
    this.studentName,
    this.studentId,
    this.extractedHeaderText,
    required final List<AnswerResult> answers,
    required this.totalScore,
    required this.maxScore,
    required this.percentage,
    required this.letterGrade,
    required this.scannedAt,
  }) : _answers = answers;

  factory _$GradingResultImpl.fromJson(Map<String, dynamic> json) =>
      _$$GradingResultImplFromJson(json);

  @override
  final String id;
  @override
  final String templateId;
  @override
  final String templateName;
  @override
  final String? studentName;
  @override
  final String? studentId;
  @override
  final String? extractedHeaderText;
  final List<AnswerResult> _answers;
  @override
  List<AnswerResult> get answers {
    if (_answers is EqualUnmodifiableListView) return _answers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_answers);
  }

  @override
  final double totalScore;
  @override
  final double maxScore;
  @override
  final double percentage;
  @override
  final String letterGrade;
  @override
  final DateTime scannedAt;

  @override
  String toString() {
    return 'GradingResult(id: $id, templateId: $templateId, templateName: $templateName, studentName: $studentName, studentId: $studentId, extractedHeaderText: $extractedHeaderText, answers: $answers, totalScore: $totalScore, maxScore: $maxScore, percentage: $percentage, letterGrade: $letterGrade, scannedAt: $scannedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GradingResultImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.templateId, templateId) ||
                other.templateId == templateId) &&
            (identical(other.templateName, templateName) ||
                other.templateName == templateName) &&
            (identical(other.studentName, studentName) ||
                other.studentName == studentName) &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId) &&
            (identical(other.extractedHeaderText, extractedHeaderText) ||
                other.extractedHeaderText == extractedHeaderText) &&
            const DeepCollectionEquality().equals(other._answers, _answers) &&
            (identical(other.totalScore, totalScore) ||
                other.totalScore == totalScore) &&
            (identical(other.maxScore, maxScore) ||
                other.maxScore == maxScore) &&
            (identical(other.percentage, percentage) ||
                other.percentage == percentage) &&
            (identical(other.letterGrade, letterGrade) ||
                other.letterGrade == letterGrade) &&
            (identical(other.scannedAt, scannedAt) ||
                other.scannedAt == scannedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    templateId,
    templateName,
    studentName,
    studentId,
    extractedHeaderText,
    const DeepCollectionEquality().hash(_answers),
    totalScore,
    maxScore,
    percentage,
    letterGrade,
    scannedAt,
  );

  /// Create a copy of GradingResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$GradingResultImplCopyWith<_$GradingResultImpl> get copyWith =>
      __$$GradingResultImplCopyWithImpl<_$GradingResultImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$GradingResultImplToJson(this);
  }
}

abstract class _GradingResult implements GradingResult {
  const factory _GradingResult({
    required final String id,
    required final String templateId,
    required final String templateName,
    final String? studentName,
    final String? studentId,
    final String? extractedHeaderText,
    required final List<AnswerResult> answers,
    required final double totalScore,
    required final double maxScore,
    required final double percentage,
    required final String letterGrade,
    required final DateTime scannedAt,
  }) = _$GradingResultImpl;

  factory _GradingResult.fromJson(Map<String, dynamic> json) =
      _$GradingResultImpl.fromJson;

  @override
  String get id;
  @override
  String get templateId;
  @override
  String get templateName;
  @override
  String? get studentName;
  @override
  String? get studentId;
  @override
  String? get extractedHeaderText;
  @override
  List<AnswerResult> get answers;
  @override
  double get totalScore;
  @override
  double get maxScore;
  @override
  double get percentage;
  @override
  String get letterGrade;
  @override
  DateTime get scannedAt;

  /// Create a copy of GradingResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$GradingResultImplCopyWith<_$GradingResultImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

AnswerResult _$AnswerResultFromJson(Map<String, dynamic> json) {
  return _AnswerResult.fromJson(json);
}

/// @nodoc
mixin _$AnswerResult {
  int get questionNumber => throw _privateConstructorUsedError;
  String get extractedAnswer => throw _privateConstructorUsedError;
  String get correctAnswer => throw _privateConstructorUsedError;
  bool get isCorrect => throw _privateConstructorUsedError;
  double get confidence => throw _privateConstructorUsedError;
  AnswerStatus get status => throw _privateConstructorUsedError;

  /// Serializes this AnswerResult to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AnswerResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AnswerResultCopyWith<AnswerResult> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AnswerResultCopyWith<$Res> {
  factory $AnswerResultCopyWith(
    AnswerResult value,
    $Res Function(AnswerResult) then,
  ) = _$AnswerResultCopyWithImpl<$Res, AnswerResult>;
  @useResult
  $Res call({
    int questionNumber,
    String extractedAnswer,
    String correctAnswer,
    bool isCorrect,
    double confidence,
    AnswerStatus status,
  });
}

/// @nodoc
class _$AnswerResultCopyWithImpl<$Res, $Val extends AnswerResult>
    implements $AnswerResultCopyWith<$Res> {
  _$AnswerResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AnswerResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? questionNumber = null,
    Object? extractedAnswer = null,
    Object? correctAnswer = null,
    Object? isCorrect = null,
    Object? confidence = null,
    Object? status = null,
  }) {
    return _then(
      _value.copyWith(
            questionNumber: null == questionNumber
                ? _value.questionNumber
                : questionNumber // ignore: cast_nullable_to_non_nullable
                      as int,
            extractedAnswer: null == extractedAnswer
                ? _value.extractedAnswer
                : extractedAnswer // ignore: cast_nullable_to_non_nullable
                      as String,
            correctAnswer: null == correctAnswer
                ? _value.correctAnswer
                : correctAnswer // ignore: cast_nullable_to_non_nullable
                      as String,
            isCorrect: null == isCorrect
                ? _value.isCorrect
                : isCorrect // ignore: cast_nullable_to_non_nullable
                      as bool,
            confidence: null == confidence
                ? _value.confidence
                : confidence // ignore: cast_nullable_to_non_nullable
                      as double,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as AnswerStatus,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AnswerResultImplCopyWith<$Res>
    implements $AnswerResultCopyWith<$Res> {
  factory _$$AnswerResultImplCopyWith(
    _$AnswerResultImpl value,
    $Res Function(_$AnswerResultImpl) then,
  ) = __$$AnswerResultImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int questionNumber,
    String extractedAnswer,
    String correctAnswer,
    bool isCorrect,
    double confidence,
    AnswerStatus status,
  });
}

/// @nodoc
class __$$AnswerResultImplCopyWithImpl<$Res>
    extends _$AnswerResultCopyWithImpl<$Res, _$AnswerResultImpl>
    implements _$$AnswerResultImplCopyWith<$Res> {
  __$$AnswerResultImplCopyWithImpl(
    _$AnswerResultImpl _value,
    $Res Function(_$AnswerResultImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AnswerResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? questionNumber = null,
    Object? extractedAnswer = null,
    Object? correctAnswer = null,
    Object? isCorrect = null,
    Object? confidence = null,
    Object? status = null,
  }) {
    return _then(
      _$AnswerResultImpl(
        questionNumber: null == questionNumber
            ? _value.questionNumber
            : questionNumber // ignore: cast_nullable_to_non_nullable
                  as int,
        extractedAnswer: null == extractedAnswer
            ? _value.extractedAnswer
            : extractedAnswer // ignore: cast_nullable_to_non_nullable
                  as String,
        correctAnswer: null == correctAnswer
            ? _value.correctAnswer
            : correctAnswer // ignore: cast_nullable_to_non_nullable
                  as String,
        isCorrect: null == isCorrect
            ? _value.isCorrect
            : isCorrect // ignore: cast_nullable_to_non_nullable
                  as bool,
        confidence: null == confidence
            ? _value.confidence
            : confidence // ignore: cast_nullable_to_non_nullable
                  as double,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as AnswerStatus,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$AnswerResultImpl implements _AnswerResult {
  const _$AnswerResultImpl({
    required this.questionNumber,
    required this.extractedAnswer,
    required this.correctAnswer,
    required this.isCorrect,
    required this.confidence,
    required this.status,
  });

  factory _$AnswerResultImpl.fromJson(Map<String, dynamic> json) =>
      _$$AnswerResultImplFromJson(json);

  @override
  final int questionNumber;
  @override
  final String extractedAnswer;
  @override
  final String correctAnswer;
  @override
  final bool isCorrect;
  @override
  final double confidence;
  @override
  final AnswerStatus status;

  @override
  String toString() {
    return 'AnswerResult(questionNumber: $questionNumber, extractedAnswer: $extractedAnswer, correctAnswer: $correctAnswer, isCorrect: $isCorrect, confidence: $confidence, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AnswerResultImpl &&
            (identical(other.questionNumber, questionNumber) ||
                other.questionNumber == questionNumber) &&
            (identical(other.extractedAnswer, extractedAnswer) ||
                other.extractedAnswer == extractedAnswer) &&
            (identical(other.correctAnswer, correctAnswer) ||
                other.correctAnswer == correctAnswer) &&
            (identical(other.isCorrect, isCorrect) ||
                other.isCorrect == isCorrect) &&
            (identical(other.confidence, confidence) ||
                other.confidence == confidence) &&
            (identical(other.status, status) || other.status == status));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    questionNumber,
    extractedAnswer,
    correctAnswer,
    isCorrect,
    confidence,
    status,
  );

  /// Create a copy of AnswerResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AnswerResultImplCopyWith<_$AnswerResultImpl> get copyWith =>
      __$$AnswerResultImplCopyWithImpl<_$AnswerResultImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AnswerResultImplToJson(this);
  }
}

abstract class _AnswerResult implements AnswerResult {
  const factory _AnswerResult({
    required final int questionNumber,
    required final String extractedAnswer,
    required final String correctAnswer,
    required final bool isCorrect,
    required final double confidence,
    required final AnswerStatus status,
  }) = _$AnswerResultImpl;

  factory _AnswerResult.fromJson(Map<String, dynamic> json) =
      _$AnswerResultImpl.fromJson;

  @override
  int get questionNumber;
  @override
  String get extractedAnswer;
  @override
  String get correctAnswer;
  @override
  bool get isCorrect;
  @override
  double get confidence;
  @override
  AnswerStatus get status;

  /// Create a copy of AnswerResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AnswerResultImplCopyWith<_$AnswerResultImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
