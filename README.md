<p align="center">
  <img src="assets/FLUI-logo.png" alt="FLUI Calendar 4D Logo" width="280">
</p>

<h1 align="center">FluiCalendar4D</h1>

<p align="center">
  <strong>Componente moderno de calendário de eventos com filtro por tags para Delphi VCL, inspirado no Shadcn Space Calendar 03, com renderização 100% GDI+, múltiplas visualizações, arrastar e soltar e diálogo rápido integrado.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Delphi-VCL-red.svg" alt="Delphi VCL">
  <img src="https://img.shields.io/badge/Render-GDI%2B%20Anti--Aliasing-blue.svg" alt="GDI+">
  <img src="https://img.shields.io/badge/Dependencies-Zero-brightgreen.svg" alt="Zero Dependencies">
  <img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License">
  <img src="https://img.shields.io/badge/Platform-Windows-lightgrey.svg" alt="Windows">
</p>

---

## 📸 Demonstração

Veja o **FluiCalendar4D** em ação no projeto de demonstração interativo:

<p align="center">
  <img src="assets/demo-preview.png" alt="Demonstração Interativa FluiCalendar4D" width="850">
</p>

---

## 🌟 Destaques e Recursos

- 📅 **4 Modos de Visualização (`ViewMode`):**
  - **Mês (`cvmMonth`):** Grade de 7 colunas (ou 5 sem fins de semana), início configurável no Domingo ou Segunda-feira, destaque em pílula para *Hoje*, seleção de dia, pílulas coloridas por tag e badge clicável `+N mais` para dias com muitos eventos.
  - **Semana (`cvmWeek`):** Grade horária configurável (`07:00`–`20:00`), faixa superior de *Dia todo*, linha de hora atual em destaque e cartões posicionados automaticamente com suporte a eventos sobrepostos.
  - **Dia (`cvmDay`):** Linha do tempo detalhada exibindo cartões completos com título, faixa horária, pílula da tag, local, descrição e avatar circular do organizador.
  - **Agenda (`cvmAgenda`):** Lista cronológica agrupada por data com chips coloridos de categoria, avatar circular com iniciais, horário, local e clique direto para edição.
- 🏷️ **Barra Lateral com Filtro por Tags e Busca (`ShowSidebar`):**
  - Botão primário `+ Novo Evento` no topo.
  - Chips clicáveis com indicador de cor e contagem mensal de eventos por categoria, além de atalho `Todos` para reativar todos os filtros.
  - Campo de busca integrado filtrando em tempo real por título, descrição, organizador ou local, acoplado a uma lista rolável de eventos do mês com avatar circular de iniciais.
- 🖱️ **Reagendamento por Arrastar e Soltar (`AllowDragDrop`):**
  - Arraste eventos entre dias (visão *Mês*) ou entre dias e faixas de 30 minutos (visões *Semana* e *Dia*), com cartão fantasma flutuante, destaque da célula/faixa de destino, preservação automática da duração e validação via evento `OnEventMove`.
- ✏️ **Diálogo Rápido de Adição e Edição (`AllowQuickDialog`):**
  - Modal VCL moderno embutido em `FluiCalendar4D.Dialog.pas`, acionado por `+ Novo Evento`, duplo clique em um dia/horário ou duplo clique em um evento, permitindo criar, editar e excluir eventos completos.
- 🧩 **Modelo de Dados Editável em Design-Time e Runtime:**
  - Coleções nativas `TFluiCalendarTags` (`TFluiCalendarTagItem`) e `TFluiCalendarEvents` (`TFluiCalendarEventItem`) configuráveis diretamente no Object Inspector ou via métodos auxiliares (`AddTag`, `AddEvent`, `RemoveEvent`, `FindTagById`, `ClearEvents`, `LoadSampleData`).
- ✨ **Pure VCL + GDI+ (Zero Dependências Externas):**
  - Double buffering completo contra flicker, tipografia limpa (compatível com **Google Sans**), zero vazamentos de recursos GDI/GDI+ e compatibilidade do **Delphi XE ao 12 Athens**.

---

## 📦 Instalação

1. Abra o Delphi IDE.
2. Abra o pacote `FluiCalendar4D.dpk` localizado na raiz do repositório.
3. No painel **Project Manager**, clique com o botão direito em `FluiCalendar4D.bpl`:
   - Selecione **Build** (ou `Shift + F9`).
   - Selecione **Install**.
4. O componente **`TFluiCalendar`** será registrado na paleta de componentes sob a categoria **FLUI**.
5. Adicione a pasta `src` ao **Library Path** do Delphi:
   - Acesse **Tools > Options > Language > Delphi > Library**.
   - Em **Selected Platform** (32-bit Windows / 64-bit Windows), adicione o caminho `...\FluiCalendar4D\src` ao campo **Library Path**.

---

## 📋 Propriedades do Componente

### 🎨 Visualização, Layout e Aparência

| Propriedade | Tipo | Padrão | Descrição |
| :--- | :--- | :--- | :--- |
| `ViewMode` | `TFluiCalendarViewMode` | `cvmMonth` | Modo de exibição ativo (`cvmMonth`, `cvmWeek`, `cvmDay`, `cvmAgenda`). |
| `FirstDayOfWeek` | `TFluiCalendarFirstDay` | `cfdSunday` | Primeiro dia da semana (`cfdSunday` ou `cfdMonday`). |
| `CurrentDate` | `TDateTime` | `Date` | Data de referência do mês/semana/dia exibido. |
| `SelectedDate` | `TDateTime` | `Date` | Data atualmente selecionada no calendário. |
| `ShowSidebar` | `Boolean` | `True` | Exibe ou oculta a barra lateral de tags e busca de eventos do mês. |
| `SidebarWidth` | `Integer` | `250` | Largura em pixels da barra lateral (`160` a `420`). |
| `ShowToolbar` | `Boolean` | `True` | Exibe ou oculta a barra superior de navegação e seletor de visualização. |
| `ShowWeekends` | `Boolean` | `True` | Exibe ou oculta colunas de Sábado e Domingo nas visões *Mês* e *Semana*. |
| `StartHour` | `Integer` | `7` | Hora inicial exibida nas grades *Semana* e *Dia* (`0` a `22`). |
| `EndHour` | `Integer` | `20` | Hora final exibida nas grades *Semana* e *Dia* (`1` a `23`). |
| `Rounding` | `Integer` | `12` | Raio de arredondamento da moldura externa desenhada em GDI+. |
| `AccentColor` | `TColor` | `$00EB6325` | Cor principal de destaque (botões, seleção e indicador de hoje). |
| `BackgroundColor` | `TColor` | `clWhite` | Cor de fundo da área principal do calendário. |
| `SidebarColor` | `TColor` | `$00FAFAFA` | Cor de fundo da barra lateral. |
| `BorderColor` | `TColor` | `$00E7E4E4` | Cor da borda externa e divisores de seção. |
| `TodayColor` | `TColor` | `$00EB6325` | Cor da pílula de destaque do dia atual. |
| `GridLineColor` | `TColor` | `$00E7E4E4` | Cor das linhas da grade mensal e horária. |

---

### ⚙️ Interação e Dados

| Propriedade | Tipo | Padrão | Descrição |
| :--- | :--- | :--- | :--- |
| `AllowDragDrop` | `Boolean` | `True` | Habilita o reagendamento de eventos via arrastar e soltar. |
| `AllowQuickDialog` | `Boolean` | `True` | Habilita o diálogo modal integrado para criar, editar e excluir eventos. |
| `SearchText` | `string` | `''` | Termo de busca sincronizado com o campo de pesquisa da barra lateral. |
| `Tags` | `TFluiCalendarTags` | *(vazio)* | Coleção de categorias/tags (`Id`, `Name`, `Color`, `BackgroundColor`, `Active`). |
| `Events` | `TFluiCalendarEvents` | *(vazio)* | Coleção de eventos (`Id`, `Title`, `Description`, `Location`, `OrganizerName`, `OrganizerInitials`, `OrganizerColor`, `TagId`, `StartDateTime`, `EndDateTime`, `AllDay`). |

---

### 🔔 Eventos

| Evento | Assinatura | Descrição |
| :--- | :--- | :--- |
| `OnDateSelect` | `(Sender: TObject; ADate: TDateTime)` | Disparado ao selecionar uma data ou clicar em *Hoje*. |
| `OnViewModeChange` | `(Sender: TObject; AViewMode: TFluiCalendarViewMode)` | Disparado ao alternar entre *Mês*, *Semana*, *Dia* e *Agenda*. |
| `OnEventClick` | `(Sender: TObject; AEvent: TFluiCalendarEventItem)` | Disparado ao clicar em um evento no calendário ou barra lateral. |
| `OnEventDblClick` | `(Sender: TObject; AEvent: TFluiCalendarEventItem)` | Disparado ao dar duplo clique em um evento. |
| `OnEventAdd` | `(Sender: TObject; AEvent: TFluiCalendarEventItem)` | Disparado após adicionar um novo evento pelo diálogo rápido. |
| `OnEventEdit` | `(Sender: TObject; AEvent: TFluiCalendarEventItem)` | Disparado após salvar alterações em um evento existente. |
| `OnEventDelete` | `(Sender: TObject; AEvent: TFluiCalendarEventItem)` | Disparado antes de excluir um evento pelo diálogo rápido. |
| `OnEventMove` | `(Sender: TObject; AEvent: TFluiCalendarEventItem; OldStart, NewStart: TDateTime; var Allow: Boolean)` | Disparado ao soltar um evento arrastado; defina `Allow := False` para cancelar o movimento. |
| `OnTagFilterChange` | `(Sender: TObject; ATag: TFluiCalendarTagItem)` | Disparado ao alternar uma tag (`ATag = nil` ao clicar em *Todos*). |

---

## 🧩 Tipos e Enumeradores

```pascal
type
  TFluiCalendarViewMode = (
    cvmMonth,   // Grade mensal de 6 semanas com pílulas e indicador "+N mais"
    cvmWeek,    // Grade semanal horária (07:00–20:00) com sobreposição inteligente
    cvmDay,     // Linha do tempo diária com cartões ricos e avatar
    cvmAgenda   // Feed cronológico agrupado por data com clique para editar
  );

  TFluiCalendarFirstDay = (
    cfdSunday,  // Semana iniciando no Domingo (padrão Brasil)
    cfdMonday   // Semana iniciando na Segunda-feira (padrão ISO)
  );
```

---

## 💻 Exemplo de Uso via Código

```pascal
uses
  System.SysUtils, FluiCalendar4D;

procedure TFormPrincipal.ConfigurarCalendario;
begin
  // Carrega tags e eventos realistas em PT-BR (ou crie manualmente abaixo)
  FluiCalendar.LoadSampleData;

  // Criação manual de tags personalizadas
  FluiCalendar.AddTag('sprint', 'Sprint', FLUI_BLUE_600, FLUI_BLUE_50, True);
  FluiCalendar.AddTag('design', 'Design', FLUI_EMERALD, FLUI_EMERALD_50, True);

  // Adição manual de evento
  FluiCalendar.AddEvent(
    'Revisão de Componentes FLUI',
    'design',
    Date + EncodeTime(10, 0, 0, 0),
    Date + EncodeTime(11, 30, 0, 0),
    'Marina Silva',
    'MS',
    FLUI_VIOLET_600,
    'Sala Google Meet',
    'Alinhamento visual do novo calendário VCL.'
  );

  // Personalização visual e interatividade
  FluiCalendar.ViewMode := cvmMonth;
  FluiCalendar.ShowSidebar := True;
  FluiCalendar.SidebarWidth := 250;
  FluiCalendar.AllowDragDrop := True;
  FluiCalendar.AllowQuickDialog := True;
  FluiCalendar.Rounding := 12;
end;
```

---

## 🖥️ Projeto Demo

O repositório inclui um projeto de demonstração interativo completo na pasta [`demo/`](demo/):

- **Painel de Configurações ao Vivo:** altere `ViewMode`, `FirstDayOfWeek`, `ShowSidebar`, `ShowToolbar`, `ShowWeekends`, `SidebarWidth`, `AllowDragDrop`, `AllowQuickDialog`, `AccentColor` e `Rounding` em tempo real.
- **Ações Rápidas e Log de Eventos:** crie novos eventos, navegue para *Hoje*, recarregue os dados de exemplo, limpe o calendário, teste o bloqueio via `OnEventMove` e acompanhe todos os eventos disparados ao vivo.
- **Fonte Google Sans & Logo FLUI Embutida:** registra privadamente `fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf` em runtime e carrega a logo FLUI diretamente dos recursos (`FLUI_LOGO` RCDATA).
- Para compilar e executar, abra `demo\DemoCalendar.dproj` no Delphi ou compile via linha de comando com `dcc32`.

---

## 🛠️ Tecnologias e Requisitos

- **Embarcadero Delphi:** Compatível com Delphi XE até Delphi 12 Athens (validado em Delphi 10.3 Rio `dcc32` com zero erros, zero warnings e zero hints).
- **Framework:** VCL (Visual Component Library).
- **Bibliotecas Requeridas:** `rtl`, `vcl`, `vclimg`, `Winapi.GDIPAPI`, `Winapi.GDIPOBJ` (GDI+ nativo do Windows).

---

## 📄 Licença

Este projeto é disponibilizado sob a licença **MIT**. Sinta-se livre para usar, estudar, modificar e distribuir em seus projetos pessoais e comerciais.
