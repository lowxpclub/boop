/// Where the current person stands with the backend.
enum AuthStatus {
  /// This build has no usable Supabase config, or Supabase failed to start.
  unavailable,

  /// No session.
  signedOut,

  /// An anonymous session: can browse, sees approximate locations only and
  /// cannot write.
  guest,

  /// Signed in with email or Google.
  member,
}

class AuthSession {
  const AuthSession({required this.status, this.userId, this.email});

  const AuthSession.unavailable() : this(status: AuthStatus.unavailable);
  const AuthSession.signedOut() : this(status: AuthStatus.signedOut);

  final AuthStatus status;
  final String? userId;
  final String? email;

  bool get hasSession =>
      status == AuthStatus.guest || status == AuthStatus.member;

  @override
  bool operator ==(Object other) =>
      other is AuthSession &&
      other.status == status &&
      other.userId == userId &&
      other.email == email;

  @override
  int get hashCode => Object.hash(status, userId, email);
}

/// The signed-in person's own row in `public.profiles`.
class CaretakerProfile {
  const CaretakerProfile({
    required this.id,
    this.handle,
    this.displayName,
    this.verifiedAt,
    this.xp = 0,
  });

  factory CaretakerProfile.fromRow(Map<String, dynamic> row) =>
      CaretakerProfile(
        id: row['id'] as String,
        handle: row['handle'] as String?,
        displayName: row['display_name'] as String?,
        verifiedAt: switch (row['caretaker_verified_at']) {
          final String value => DateTime.parse(value),
          _ => null,
        },
        xp: (row['xp'] as num?)?.toInt() ?? 0,
      );

  final String id;
  final String? handle;
  final String? displayName;
  final DateTime? verifiedAt;
  final int xp;

  /// Verified caretakers see exact recent locations; everyone else sees
  /// approximate ones.
  bool get isVerified => verifiedAt != null;
}
