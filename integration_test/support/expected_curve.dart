/// Intensidade esperada do "Ajuste inteligente" numa janela de horário.
///
/// É uma segunda implementação, independente do Kotlin (`Config.smartLevels`),
/// escrita a partir da especificação do README: se as duas divergirem, o teste
/// de ponta a ponta acusa.
///
/// Pontos-chave ao longo da janela de duração `L` (em minutos):
/// 0 → 20% / 0%; `min(120, L/3)` → 55% / 5%; `max(rampUp, L/2)` → 70% / 20%;
/// `L − min(60, L/6)` → 70% / 20%; `L` → 15% / 0%. Entre eles, interpolação linear.
({int filter, int dim}) expectedSmartLevels({
  required int startMinutes,
  required int endMinutes,
  required int nowMinutes,
}) {
  final length = (endMinutes - startMinutes + 1440) % 1440;
  final elapsed = ((nowMinutes - startMinutes + 1440) % 1440).clamp(0, length);
  final rampUp = length ~/ 3 < 120 ? length ~/ 3 : 120;
  final mid = rampUp > length ~/ 2 ? rampUp : length ~/ 2;
  final fadeStart = length - (length ~/ 6 < 60 ? length ~/ 6 : 60);
  final keys = [
    (0, 20, 0),
    (rampUp, 55, 5),
    (mid, 70, 20),
    (fadeStart, 70, 20),
    (length, 15, 0),
  ];
  for (var i = 1; i < keys.length; i++) {
    final (t0, f0, d0) = keys[i - 1];
    final (t1, f1, d1) = keys[i];
    if (elapsed <= t1) {
      if (t1 == t0) return (filter: f1, dim: d1);
      final k = (elapsed - t0) / (t1 - t0);
      return (
        filter: (f0 + (f1 - f0) * k).truncate(),
        dim: (d0 + (d1 - d0) * k).truncate(),
      );
    }
  }
  return (filter: keys.last.$2, dim: keys.last.$3);
}
