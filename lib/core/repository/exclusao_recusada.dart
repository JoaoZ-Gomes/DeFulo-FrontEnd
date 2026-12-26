/// O registro ainda tem outros ligados a ele. O servidor também recusa.
class ExclusaoRecusada implements Exception {
  final String mensagem;
  const ExclusaoRecusada(this.mensagem);

  @override
  String toString() => mensagem;
}
