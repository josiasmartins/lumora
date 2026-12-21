import 'package:flutter/material.dart';

import '../core/keys.dart';
import '../core/theme.dart';

/// Folha com o resumo da evidência científica e as fontes.
Future<void> showScienceSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: LumoraColors.sheet,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .75,
      maxChildSize: .95,
      builder: (_, controller) => ListView(
        key: LumoraKeys.scienceSheet,
        controller: controller,
        padding: const EdgeInsets.all(24),
        children: const [
          Text(
            'O que a ciência diz',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 16),
          _Topic(
            icon: Icons.bedtime_rounded,
            title: 'Sono',
            text:
                'Luz de telas à noite, rica em comprimentos de onda curtos, pode suprimir a melatonina e atrasar o relógio biológico. Reduzir a luz azul e o brilho à noite é uma medida razoável; evitar telas perto da hora de dormir continua sendo mais eficaz.',
          ),
          _Topic(
            icon: Icons.visibility_rounded,
            title: 'Olhos',
            text:
                'Uma revisão Cochrane de 2022 (17 estudos) não encontrou evidência de que filtrar luz azul alivie a fadiga visual digital nem proteja a retina. O cansaço vem sobretudo do esforço prolongado: faça pausas (regra 20-20-20) e pisque com frequência.',
          ),
          _Topic(
            icon: Icons.brightness_4_rounded,
            title: 'Cor e brilho juntos',
            text:
                'Estudos sobre melatonina mostram que mudar só a cor da tela (modo noturno) ajuda pouco; reduzir também o brilho e o tempo de uso à noite é o que pesa. Por isso o ajuste inteligente combina os dois, com limites para não prejudicar a leitura.',
          ),
          _Topic(
            icon: Icons.face_retouching_natural_rounded,
            title: 'Pele',
            text:
                'Estudos de laboratório mostram que luz visível intensa e repetida pode causar pigmentação em peles mais escuras e agravar melasma. Eles usam fontes muito mais fortes que uma tela de celular; não há evidência de dano à pele causado por telas.',
          ),
          _Topic(
            icon: Icons.nightlight_round,
            title: 'Olheiras',
            text:
                'As olheiras têm várias causas: genética, pigmentação, vasos visíveis, inchaço e perda de volume da pele. Nenhuma revisão que encontrei aponta telas ou luz azul como causa. Dormir bem é o que mais ajuda, e é aí que o Lumora entra: menos luz forte à noite favorece pegar no sono.',
          ),
          SizedBox(height: 8),
          Text(
            'Fontes',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          SizedBox(height: 6),
          SelectableText(
            'Cochrane CD013244 — Blue-light filtering spectacle lenses\n'
            'cochrane.org/CD013244\n\n'
            'Evening light exposure to computer screens disrupts human sleep — pubmed.ncbi.nlm.nih.gov/28548897\n\n'
            'Visible light induces melanogenesis in human skin — pubmed.ncbi.nlm.nih.gov/26121474\n\n'
            'Cutaneous interaction with visible light — pubmed.ncbi.nlm.nih.gov/32289393\n\n'
            'Melanopic irradiance defines the impact of evening display light — pubmed.ncbi.nlm.nih.gov/36854795\n\n'
            'Periorbital hyperpigmentation: a comprehensive review — pubmed.ncbi.nlm.nih.gov/26962392',
            style: TextStyle(fontSize: 12.5, color: Colors.white60, height: 1.4),
          ),
          SizedBox(height: 12),
          Text(
            'O Lumora é uma ferramenta de conforto, não um dispositivo médico.',
            style: TextStyle(fontSize: 12, color: Colors.white38),
          ),
        ],
      ),
    ),
  );
}

class _Topic extends StatelessWidget {
  const _Topic({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: LumoraColors.amber, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: Colors.white70,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
