import 'package:flutter/foundation.dart';
import 'package:quiver/core.dart';

import 'index.dart';

@immutable
class CompanionRequest {

  const CompanionRequest({
    this.id,
    this.userId,
    this.routeId,
    this.route,
    this.applicantId,
    this.applicant,
    this.status,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final String? id;
  final String? userId;
  final String? routeId;
  final RouteMap? route;
  final String? applicantId;
  final User? applicant;
  final bool? status;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory CompanionRequest.fromJson(Map<String,dynamic> json) => CompanionRequest(
    id: json['id']?.toString(),
    userId: json['user_id']?.toString(),
    routeId: json['route_id']?.toString(),
    route: json['route'] != null ? RouteMap.fromJson(json['route'] as Map<String, dynamic>) : null,
    applicantId: json['applicant_id']?.toString(),
    applicant: json['applicant'] != null ? User.fromJson(json['applicant'] as Map<String, dynamic>) : null,
    status: json['status'] != null ? json['status'] as bool : null,
    notes: json['notes']?.toString(),
    createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
    updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null
  );
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'route_id': routeId,
    'route': route?.toJson(),
    'applicant_id': applicantId,
    'applicant': applicant?.toJson(),
    'status': status,
    'notes': notes,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String()
  };

  CompanionRequest clone() => CompanionRequest(
    id: id,
    userId: userId,
    routeId: routeId,
    route: route?.clone(),
    applicantId: applicantId,
    applicant: applicant?.clone(),
    status: status,
    notes: notes,
    createdAt: createdAt,
    updatedAt: updatedAt
  );


  CompanionRequest copyWith({
    Optional<String?>? id,
    Optional<String?>? userId,
    Optional<String?>? routeId,
    Optional<RouteMap?>? route,
    Optional<String?>? applicantId,
    Optional<User?>? applicant,
    Optional<bool?>? status,
    Optional<String?>? notes,
    Optional<DateTime?>? createdAt,
    Optional<DateTime?>? updatedAt
  }) => CompanionRequest(
    id: checkOptional(id, () => this.id),
    userId: checkOptional(userId, () => this.userId),
    routeId: checkOptional(routeId, () => this.routeId),
    route: checkOptional(route, () => this.route),
    applicantId: checkOptional(applicantId, () => this.applicantId),
    applicant: checkOptional(applicant, () => this.applicant),
    status: checkOptional(status, () => this.status),
    notes: checkOptional(notes, () => this.notes),
    createdAt: checkOptional(createdAt, () => this.createdAt),
    updatedAt: checkOptional(updatedAt, () => this.updatedAt),
  );

  @override
  bool operator ==(Object other) => identical(this, other)
    || other is CompanionRequest && id == other.id && userId == other.userId && routeId == other.routeId && route == other.route && applicantId == other.applicantId && applicant == other.applicant && status == other.status && notes == other.notes && createdAt == other.createdAt && updatedAt == other.updatedAt;

  @override
  int get hashCode => id.hashCode ^ userId.hashCode ^ routeId.hashCode ^ route.hashCode ^ applicantId.hashCode ^ applicant.hashCode ^ status.hashCode ^ notes.hashCode ^ createdAt.hashCode ^ updatedAt.hashCode;
}
