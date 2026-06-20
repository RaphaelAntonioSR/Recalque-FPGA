# Sistema de Recalque d'Água (FPGA / VHDL)

Este repositório contém a implementação em VHDL de um Sistema de Recalque d'Água controlado por uma Máquina de Estados Finitos (FSM) do tipo Moore. O projeto foi desenvolvido para ser sintetizado em FPGAs da família Altera/Intel, garantindo automação segura, proteção contra funcionamento a seco da bomba e feedback visual através de um LED RGB nativo na placa.

Projeto desenvolvido para a disciplina de **Projeto Digital**.

---

## Tecnologias e Requisitos
* **Linguagem:** VHDL (IEEE 1164 e NUMERIC_STD)
* **Plataforma de Síntese:** Intel Quartus Prime Lite Edition (Testado na versão 16.1)
* **Simulador:** University Program VWF (ModelSim/Questa)
* **Hardware Alvo:** Kit de Desenvolvimento **Mercurio IV** (Macnica) - FPGA Cyclone IV EP4CE30F23C7

---

## Arquitetura do Projeto

O projeto segue a boa prática de design modular (Hierarquia Top-Down), separando o tratamento de sinais físicos da lógica de controle:

* `sistema_recalque_top.vhd`: **Top-Level Entity**. Instancia e interconecta os módulos internos com os pinos físicos da FPGA e gerencia as saídas de cor para o LED RGB.
* `fsm_recalque.vhd`: **FSM (Moore)**. Contém a lógica de controle combinacional e sequencial com 4 estados operacionais e acionamento dos LEDs de status.
* `debounce.vhd`: **Filtro Anti-ruído**. Módulo parametrizável que limpa o ruído mecânico (*bouncing*) dos botões e chaves físicas antes de enviá-los à FSM.

---

## Máquina de Estados Finitos (FSM) e Cores de Status

A lógica utiliza dois bits para codificar quatro estados distintos. O sistema fornece *feedback* visual imediato sobre a operação utilizando o LED RGB da placa Mercurio IV:

| Estado | Descrição | Status Visual | Saída Lógica (FSM) |
|---|---|:---:|:---:|
| **OCIOSO** (00) | Sistema em espera. Caixa d'água cheia ou não completamente vazia. | 🔵 **Azul** | `Led_B = Ativo` |
| **BOMBEANDO** (01) | Caixa d'água secou. A bomba é ativada para realizar o enchimento. | 🟢 **Verde** | `Led_G = Ativo` |
| **ERRO_CIST** (10) | *Segurança:* Falta de água na cisterna. Protege o motor. Requer Reset manual. | 🔴 **Vermelho** | `Led_R = Ativo` |
| **ERRO_SENS** (11) | *Segurança:* Incoerência de hardware (Sensores conflitantes). Requer Reset manual. | 🔴 **Vermelho** | `Led_R = Ativo` |

---

## Mapeamento de Pinos (Kit Mercurio IV)

Os sinais foram mapeados especificamente para a FPGA **Cyclone IV EP4CE30F23C7** utilizando o padrão de tensão **3.3-V LVTTL**.

| Sinal Top-Level | Tipo | Descrição Lógica | Pino FPGA | Periférico da Placa |
|---|---|---|---|---|
| `clk_50MHz` | Entrada | Clock de Sistema (50 MHz) | `PIN_T1` | CLOCK_50MHz |
| `btn_reset` | Entrada | Reset Síncrono (Ativo em 1) | `PIN_V22` | KEY[0] (Push Button) |
| `sw_bmax` | Entrada | Sensor Teto (0=Cheio; 1=Não cheio) | `PIN_Y22` | SW[0] (Slide Switch) |
| `sw_bmin` | Entrada | Sensor Fundo (0=Vazio; 1=Não Vazio) | `PIN_W21` | SW[1] (Slide Switch) |
| `sw_bcis` | Entrada | Sensor Cisterna (1=Água; 0=Seca) | `PIN_W22` | SW[2] (Slide Switch) |
| `led_vermelho`| Saída | Indicador de Erro / Falha | `PIN_D7` | LED_R (Elemento Vermelho) |
| `led_verde` | Saída | Indicador de Operação (Bombeando)| `PIN_D6` | LED_G (Elemento Verde) |
| `led_azul` | Saída | Indicador de Espera (Ocioso) | `PIN_E7` | LED_B (Elemento Azul) |

> **Nota de Hardware - LED RGB:** O LED RGB da placa Mercurio IV possui lógica invertida (ativo em baixo / active-low). Isso significa que enviar o nível lógico `'0'` acende o LED, e `'1'` apaga. Para que as cores funcionem corretamente, o código VHDL na FSM deve atribuir `'0'` ao pino correspondente quando desejar acendê-lo, e `'1'` para os demais.
>
> **Nota de Hardware - Botões:** Diferente de outras placas, os botões (KEY) da Mercurio IV enviam `0` quando soltos e pulso de `1` quando pressionados. Portanto, o sistema roda livremente e o operador só precisa dar um toque rápido no botão `KEY[0]` para acionar o Reset.

---

## Como Simular e Sintetizar

### Síntese e Gravação na FPGA
1. Clone este repositório.
2. Abra o Quartus Prime e crie um novo projeto importando os arquivos `.vhd`.
3. Certifique-se de selecionar a família **Cyclone IV E** e o dispositivo **EP4CE30F23C7**.
4. Defina `sistema_recalque_top.vhd` como *Top-Level Entity*.
5. Importe o arquivo `.qsf` ou utilize o *Pin Planner* com o mapeamento da tabela acima.
6. Compile o projeto (*Processing > Start Compilation*).
7. Utilize o *Programmer* via USB-Blaster para gravar o arquivo `.sof` gerado na placa.