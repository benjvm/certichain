import '../domain/institution_repository.dart';

extension MembershipLabel on InstitutionMembership {
  String get displayLabel {
    final roleLabel = switch (role) {
      InstitutionalRole.owner => 'Propietario',
      InstitutionalRole.admin => 'Administrador',
      InstitutionalRole.issuer => 'Emisor',
    };
    return '$roleLabel · $statusLabel';
  }
}
