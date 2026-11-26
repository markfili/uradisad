// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'activism_source.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ActivismSourceAuthor {
  String get name;
  String? get url;

  /// Create a copy of ActivismSourceAuthor
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ActivismSourceAuthorCopyWith<ActivismSourceAuthor> get copyWith =>
      _$ActivismSourceAuthorCopyWithImpl<ActivismSourceAuthor>(
          this as ActivismSourceAuthor, _$identity);

  /// Serializes this ActivismSourceAuthor to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as ActivismSourceAuthor;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ActivismSourceAuthor &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.url, _this.url) || other.url == _this.url));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ActivismSourceAuthor;
    return Object.hash(runtimeType, _this.name, _this.url);
  }

  @override
  String toString() {
    final _this = this as ActivismSourceAuthor;
    return 'ActivismSourceAuthor(name: ${_this.name}, url: ${_this.url})';
  }
}

/// @nodoc
abstract mixin class $ActivismSourceAuthorCopyWith<$Res> {
  factory $ActivismSourceAuthorCopyWith(ActivismSourceAuthor value,
          $Res Function(ActivismSourceAuthor) _then) =
      _$ActivismSourceAuthorCopyWithImpl;
  @useResult
  $Res call({String name, String? url});
}

/// @nodoc
class _$ActivismSourceAuthorCopyWithImpl<$Res>
    implements $ActivismSourceAuthorCopyWith<$Res> {
  _$ActivismSourceAuthorCopyWithImpl(this._self, this._then);

  final ActivismSourceAuthor _self;
  final $Res Function(ActivismSourceAuthor) _then;

  /// Create a copy of ActivismSourceAuthor
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? url = freezed,
  }) {
    return _then(ActivismSourceAuthor(
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      url: freezed == url
          ? _self.url
          : url // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [ActivismSourceAuthor].
extension ActivismSourceAuthorPatterns on ActivismSourceAuthor {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_ActivismSourceAuthor value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ActivismSourceAuthor() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_ActivismSourceAuthor value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ActivismSourceAuthor():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_ActivismSourceAuthor value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ActivismSourceAuthor() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String name, String? url)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ActivismSourceAuthor() when $default != null:
        return $default(_that.name, _that.url);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String name, String? url) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ActivismSourceAuthor():
        return $default(_that.name, _that.url);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String name, String? url)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ActivismSourceAuthor() when $default != null:
        return $default(_that.name, _that.url);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _ActivismSourceAuthor implements ActivismSourceAuthor {
  const _ActivismSourceAuthor({required this.name, this.url});
  factory _ActivismSourceAuthor.fromJson(Map<String, dynamic> json) =>
      _$ActivismSourceAuthorFromJson(json);

  @override
  final String name;
  @override
  final String? url;

  /// Create a copy of ActivismSourceAuthor
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ActivismSourceAuthorCopyWith<_ActivismSourceAuthor> get copyWith =>
      __$ActivismSourceAuthorCopyWithImpl<_ActivismSourceAuthor>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$ActivismSourceAuthorToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ActivismSourceAuthor &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.url, url) || other.url == url));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, name, url);
  }

  @override
  String toString() {
    return 'ActivismSourceAuthor(name: $name, url: $url)';
  }
}

/// @nodoc
abstract mixin class _$ActivismSourceAuthorCopyWith<$Res>
    implements $ActivismSourceAuthorCopyWith<$Res> {
  factory _$ActivismSourceAuthorCopyWith(_ActivismSourceAuthor value,
          $Res Function(_ActivismSourceAuthor) _then) =
      __$ActivismSourceAuthorCopyWithImpl;
  @override
  @useResult
  $Res call({String name, String? url});
}

/// @nodoc
class __$ActivismSourceAuthorCopyWithImpl<$Res>
    implements _$ActivismSourceAuthorCopyWith<$Res> {
  __$ActivismSourceAuthorCopyWithImpl(this._self, this._then);

  final _ActivismSourceAuthor _self;
  final $Res Function(_ActivismSourceAuthor) _then;

  /// Create a copy of ActivismSourceAuthor
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? name = null,
    Object? url = freezed,
  }) {
    return _then(_ActivismSourceAuthor(
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      url: freezed == url
          ? _self.url
          : url // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$ActivismSource {
  String get id;
  String get image;
  String get title;
  String get description;
  @JsonKey(name: 'url')
  String get link;

  /// Vocabulary IDs (see `Vocabulary`); the first domain is the primary one.
  List<String> get domains;
  List<String> get ways;
  String get kind;
  String get region;
  ActivismSourceAuthor? get by;
  String? get organizer;
  Map<String, dynamic>? get socials;

  /// IDs of the notes (`events`) that mention this listing.
  List<String> get seenAt;

  /// Create a copy of ActivismSource
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ActivismSourceCopyWith<ActivismSource> get copyWith =>
      _$ActivismSourceCopyWithImpl<ActivismSource>(
          this as ActivismSource, _$identity);

  /// Serializes this ActivismSource to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as ActivismSource;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ActivismSource &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.image, _this.image) ||
                other.image == _this.image) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.link, _this.link) || other.link == _this.link) &&
            const DeepCollectionEquality()
                .equals(other.domains, _this.domains) &&
            const DeepCollectionEquality().equals(other.ways, _this.ways) &&
            (identical(other.kind, _this.kind) || other.kind == _this.kind) &&
            (identical(other.region, _this.region) ||
                other.region == _this.region) &&
            (identical(other.by, _this.by) || other.by == _this.by) &&
            (identical(other.organizer, _this.organizer) ||
                other.organizer == _this.organizer) &&
            const DeepCollectionEquality()
                .equals(other.socials, _this.socials) &&
            const DeepCollectionEquality().equals(other.seenAt, _this.seenAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ActivismSource;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.image,
        _this.title,
        _this.description,
        _this.link,
        const DeepCollectionEquality().hash(_this.domains),
        const DeepCollectionEquality().hash(_this.ways),
        _this.kind,
        _this.region,
        _this.by,
        _this.organizer,
        const DeepCollectionEquality().hash(_this.socials),
        const DeepCollectionEquality().hash(_this.seenAt));
  }

  @override
  String toString() {
    final _this = this as ActivismSource;
    return 'ActivismSource(id: ${_this.id}, image: ${_this.image}, title: ${_this.title}, description: ${_this.description}, link: ${_this.link}, domains: ${_this.domains}, ways: ${_this.ways}, kind: ${_this.kind}, region: ${_this.region}, by: ${_this.by}, organizer: ${_this.organizer}, socials: ${_this.socials}, seenAt: ${_this.seenAt})';
  }
}

/// @nodoc
abstract mixin class $ActivismSourceCopyWith<$Res> {
  factory $ActivismSourceCopyWith(
          ActivismSource value, $Res Function(ActivismSource) _then) =
      _$ActivismSourceCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String image,
      String title,
      String description,
      @JsonKey(name: 'url') String link,
      List<String> domains,
      List<String> ways,
      String kind,
      String region,
      ActivismSourceAuthor? by,
      String? organizer,
      Map<String, dynamic>? socials,
      List<String> seenAt});

  $ActivismSourceAuthorCopyWith<$Res>? get by;
}

/// @nodoc
class _$ActivismSourceCopyWithImpl<$Res>
    implements $ActivismSourceCopyWith<$Res> {
  _$ActivismSourceCopyWithImpl(this._self, this._then);

  final ActivismSource _self;
  final $Res Function(ActivismSource) _then;

  /// Create a copy of ActivismSource
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? image = null,
    Object? title = null,
    Object? description = null,
    Object? link = null,
    Object? domains = null,
    Object? ways = null,
    Object? kind = null,
    Object? region = null,
    Object? by = freezed,
    Object? organizer = freezed,
    Object? socials = freezed,
    Object? seenAt = null,
  }) {
    return _then(ActivismSource(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      image: null == image
          ? _self.image
          : image // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      link: null == link
          ? _self.link
          : link // ignore: cast_nullable_to_non_nullable
              as String,
      domains: null == domains
          ? _self.domains
          : domains // ignore: cast_nullable_to_non_nullable
              as List<String>,
      ways: null == ways
          ? _self.ways
          : ways // ignore: cast_nullable_to_non_nullable
              as List<String>,
      kind: null == kind
          ? _self.kind
          : kind // ignore: cast_nullable_to_non_nullable
              as String,
      region: null == region
          ? _self.region
          : region // ignore: cast_nullable_to_non_nullable
              as String,
      by: freezed == by
          ? _self.by
          : by // ignore: cast_nullable_to_non_nullable
              as ActivismSourceAuthor?,
      organizer: freezed == organizer
          ? _self.organizer
          : organizer // ignore: cast_nullable_to_non_nullable
              as String?,
      socials: freezed == socials
          ? _self.socials
          : socials // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      seenAt: null == seenAt
          ? _self.seenAt
          : seenAt // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }

  /// Create a copy of ActivismSource
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ActivismSourceAuthorCopyWith<$Res>? get by {
    if (_self.by == null) {
      return null;
    }

    return $ActivismSourceAuthorCopyWith<$Res>(_self.by!, (value) {
      return _then(_self.copyWith(by: value));
    });
  }
}

/// Adds pattern-matching-related methods to [ActivismSource].
extension ActivismSourcePatterns on ActivismSource {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_ActivismSource value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ActivismSource() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_ActivismSource value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ActivismSource():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_ActivismSource value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ActivismSource() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String id,
            String image,
            String title,
            String description,
            @JsonKey(name: 'url') String link,
            List<String> domains,
            List<String> ways,
            String kind,
            String region,
            ActivismSourceAuthor? by,
            String? organizer,
            Map<String, dynamic>? socials,
            List<String> seenAt)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ActivismSource() when $default != null:
        return $default(
            _that.id,
            _that.image,
            _that.title,
            _that.description,
            _that.link,
            _that.domains,
            _that.ways,
            _that.kind,
            _that.region,
            _that.by,
            _that.organizer,
            _that.socials,
            _that.seenAt);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String id,
            String image,
            String title,
            String description,
            @JsonKey(name: 'url') String link,
            List<String> domains,
            List<String> ways,
            String kind,
            String region,
            ActivismSourceAuthor? by,
            String? organizer,
            Map<String, dynamic>? socials,
            List<String> seenAt)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ActivismSource():
        return $default(
            _that.id,
            _that.image,
            _that.title,
            _that.description,
            _that.link,
            _that.domains,
            _that.ways,
            _that.kind,
            _that.region,
            _that.by,
            _that.organizer,
            _that.socials,
            _that.seenAt);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String id,
            String image,
            String title,
            String description,
            @JsonKey(name: 'url') String link,
            List<String> domains,
            List<String> ways,
            String kind,
            String region,
            ActivismSourceAuthor? by,
            String? organizer,
            Map<String, dynamic>? socials,
            List<String> seenAt)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ActivismSource() when $default != null:
        return $default(
            _that.id,
            _that.image,
            _that.title,
            _that.description,
            _that.link,
            _that.domains,
            _that.ways,
            _that.kind,
            _that.region,
            _that.by,
            _that.organizer,
            _that.socials,
            _that.seenAt);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _ActivismSource implements ActivismSource {
  const _ActivismSource(
      {this.id = '',
      this.image = '',
      this.title = '',
      this.description = '',
      @JsonKey(name: 'url') this.link = '',
      List<String> domains = const [],
      List<String> ways = const [],
      this.kind = '',
      this.region = '',
      this.by,
      this.organizer,
      Map<String, dynamic>? socials,
      List<String> seenAt = const []})
      : _domains = domains,
        _ways = ways,
        _socials = socials,
        _seenAt = seenAt;
  factory _ActivismSource.fromJson(Map<String, dynamic> json) =>
      _$ActivismSourceFromJson(json);

  @override
  @JsonKey()
  final String id;
  @override
  @JsonKey()
  final String image;
  @override
  @JsonKey()
  final String title;
  @override
  @JsonKey()
  final String description;
  @override
  @JsonKey(name: 'url')
  final String link;

  /// Vocabulary IDs (see `Vocabulary`); the first domain is the primary one.
  final List<String> _domains;

  /// Vocabulary IDs (see `Vocabulary`); the first domain is the primary one.
  @override
  @JsonKey()
  List<String> get domains {
    if (_domains is EqualUnmodifiableListView) return _domains;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_domains);
  }

  final List<String> _ways;
  @override
  @JsonKey()
  List<String> get ways {
    if (_ways is EqualUnmodifiableListView) return _ways;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_ways);
  }

  @override
  @JsonKey()
  final String kind;
  @override
  @JsonKey()
  final String region;
  @override
  final ActivismSourceAuthor? by;
  @override
  final String? organizer;
  final Map<String, dynamic>? _socials;
  @override
  Map<String, dynamic>? get socials {
    final value = _socials;
    if (value == null) return null;
    if (_socials is EqualUnmodifiableMapView) return _socials;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  /// IDs of the notes (`events`) that mention this listing.
  final List<String> _seenAt;

  /// IDs of the notes (`events`) that mention this listing.
  @override
  @JsonKey()
  List<String> get seenAt {
    if (_seenAt is EqualUnmodifiableListView) return _seenAt;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_seenAt);
  }

  /// Create a copy of ActivismSource
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ActivismSourceCopyWith<_ActivismSource> get copyWith =>
      __$ActivismSourceCopyWithImpl<_ActivismSource>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$ActivismSourceToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ActivismSource &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.image, image) || other.image == image) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.link, link) || other.link == link) &&
            const DeepCollectionEquality().equals(other.domains, _domains) &&
            const DeepCollectionEquality().equals(other.ways, _ways) &&
            (identical(other.kind, kind) || other.kind == kind) &&
            (identical(other.region, region) || other.region == region) &&
            (identical(other.by, by) || other.by == by) &&
            (identical(other.organizer, organizer) ||
                other.organizer == organizer) &&
            const DeepCollectionEquality().equals(other.socials, _socials) &&
            const DeepCollectionEquality().equals(other.seenAt, _seenAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
        runtimeType,
        id,
        image,
        title,
        description,
        link,
        const DeepCollectionEquality().hash(_domains),
        const DeepCollectionEquality().hash(_ways),
        kind,
        region,
        by,
        organizer,
        const DeepCollectionEquality().hash(_socials),
        const DeepCollectionEquality().hash(_seenAt));
  }

  @override
  String toString() {
    return 'ActivismSource(id: $id, image: $image, title: $title, description: $description, link: $link, domains: $domains, ways: $ways, kind: $kind, region: $region, by: $by, organizer: $organizer, socials: $socials, seenAt: $seenAt)';
  }
}

/// @nodoc
abstract mixin class _$ActivismSourceCopyWith<$Res>
    implements $ActivismSourceCopyWith<$Res> {
  factory _$ActivismSourceCopyWith(
          _ActivismSource value, $Res Function(_ActivismSource) _then) =
      __$ActivismSourceCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String image,
      String title,
      String description,
      @JsonKey(name: 'url') String link,
      List<String> domains,
      List<String> ways,
      String kind,
      String region,
      ActivismSourceAuthor? by,
      String? organizer,
      Map<String, dynamic>? socials,
      List<String> seenAt});

  @override
  $ActivismSourceAuthorCopyWith<$Res>? get by;
}

/// @nodoc
class __$ActivismSourceCopyWithImpl<$Res>
    implements _$ActivismSourceCopyWith<$Res> {
  __$ActivismSourceCopyWithImpl(this._self, this._then);

  final _ActivismSource _self;
  final $Res Function(_ActivismSource) _then;

  /// Create a copy of ActivismSource
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? image = null,
    Object? title = null,
    Object? description = null,
    Object? link = null,
    Object? domains = null,
    Object? ways = null,
    Object? kind = null,
    Object? region = null,
    Object? by = freezed,
    Object? organizer = freezed,
    Object? socials = freezed,
    Object? seenAt = null,
  }) {
    return _then(_ActivismSource(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      image: null == image
          ? _self.image
          : image // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      link: null == link
          ? _self.link
          : link // ignore: cast_nullable_to_non_nullable
              as String,
      domains: null == domains
          ? _self._domains
          : domains // ignore: cast_nullable_to_non_nullable
              as List<String>,
      ways: null == ways
          ? _self._ways
          : ways // ignore: cast_nullable_to_non_nullable
              as List<String>,
      kind: null == kind
          ? _self.kind
          : kind // ignore: cast_nullable_to_non_nullable
              as String,
      region: null == region
          ? _self.region
          : region // ignore: cast_nullable_to_non_nullable
              as String,
      by: freezed == by
          ? _self.by
          : by // ignore: cast_nullable_to_non_nullable
              as ActivismSourceAuthor?,
      organizer: freezed == organizer
          ? _self.organizer
          : organizer // ignore: cast_nullable_to_non_nullable
              as String?,
      socials: freezed == socials
          ? _self._socials
          : socials // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      seenAt: null == seenAt
          ? _self._seenAt
          : seenAt // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }

  /// Create a copy of ActivismSource
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ActivismSourceAuthorCopyWith<$Res>? get by {
    if (_self.by == null) {
      return null;
    }

    return $ActivismSourceAuthorCopyWith<$Res>(_self.by!, (value) {
      return _then(_self.copyWith(by: value));
    });
  }
}

// dart format on
