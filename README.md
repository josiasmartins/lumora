<div align="center">

# ☀️ Lumora

**Um filtro de luz azul simples e bonito para noites mais confortáveis.**

Flutter · Android

<img src="docs/screenshot.png" width="260" alt="Tela do Lumora com o filtro ativo" />

</div>

## O que faz

- Aplica um filtro âmbar sobre **toda a tela** (por cima de qualquer app) para reduzir a luz azul.
- Controles de **redução de luz azul** e **escurecimento** da tela.
- Três ambientes prontos: *Entardecer*, *Leitura* e *Madrugada*.
- **Automático por horário**: liga e desliga sozinho (ex.: 20:00 às 07:00), mesmo com o app fechado e depois de reiniciar o celular.
- **Ajuste inteligente**: no automático, a intensidade sobe aos poucos ao entardecer (cerca de 20% de filtro), chega a no máximo 70% de filtro e 20% de escurecimento no meio da noite e desce na última hora. Cor e brilho caem juntos, que é o que a pesquisa sobre melatonina sustenta.
- Os controles aplicam **ao vivo** enquanto você arrasta.
- Lembra suas configurações e reativa o filtro ao abrir.
- Tela "O que a ciência diz?" com a evidência e as fontes.

## O que a ciência diz (resumo honesto)

| Tema | Evidência |
|------|-----------|
| **Sono** | Luz de telas à noite pode suprimir a melatonina e atrasar o relógio biológico. Reduzir luz azul e brilho à noite é razoável. | Mudar só a cor ajuda pouco; reduzir o brilho junto é o que pesa ([estudo](https://pubmed.ncbi.nlm.nih.gov/36854795/)). |
| **Olhos** | A revisão [Cochrane de 2022](https://www.cochrane.org/CD013244) não achou benefício claro de filtrar luz azul contra fadiga visual nem proteção da retina. Pausas (regra 20-20-20) ajudam mais. |
| **Pele** | Estudos de laboratório com luz visível *intensa* mostram pigmentação em peles mais escuras. Não há evidência de dano causado por telas. |
| **Olheiras** | Têm causas variadas (genética, pigmentação, vasos, inchaço). Nenhuma revisão encontrada aponta telas como causa; dormir bem é o que mais ajuda. [Revisão](https://pubmed.ncbi.nlm.nih.gov/26962392/) |

> O Lumora é uma ferramenta de conforto, não um dispositivo médico.

## Como rodar

Requisitos: [Flutter](https://docs.flutter.dev/get-started/install) e um aparelho Android (ou emulador).

```bash
flutter pub get
flutter run
```

Na primeira vez, o app pede a permissão **"Exibir sobre outros apps"**.

## Estrutura

```
lib/
├── main.dart            # ponto de entrada
├── app.dart             # MaterialApp
├── core/                # tema e cores
├── models/              # Preset
├── data/                # ponte nativa e armazenamento local
├── controllers/         # FilterController (estado e regras)
├── screens/             # telas
└── widgets/             # componentes reutilizáveis
android/.../             # OverlayService (Kotlin) que desenha o filtro
test/                    # testes do controlador
```

## Testes

```bash
flutter test
```
