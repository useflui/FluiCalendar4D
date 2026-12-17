object FormDemo: TFormDemo
  Left = 0
  Top = 0
  Caption = 'FluiCalendar4D - Demonstra'#231#227'o Interativa'
  ClientHeight = 780
  ClientWidth = 1320
  Color = clWhite
  DoubleBuffered = True
  Font.Charset = DEFAULT_CHARSET
  Font.Color = 1775640
  Font.Height = -12
  Font.Name = 'Google Sans'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 96
  TextHeight = 15
  object imgFlui: TImage
    Left = 16
    Top = 10
    Width = 148
    Height = 64
    Center = True
    Proportional = True
  end
  object lbTitleSettings: TLabel
    Left = 172
    Top = 27
    Width = 186
    Height = 26
    Caption = 'Configura'#231#245'es | Props'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 1775640
    Font.Height = -18
    Font.Name = 'Google Sans'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object pnlPreviewContainer: TPanel
    Left = 370
    Top = 0
    Width = 950
    Height = 780
    Anchors = [akLeft, akTop, akRight, akBottom]
    BevelOuter = bvNone
    Color = 16119028
    ParentBackground = False
    TabOrder = 0
  end
  object ScrollBox1: TScrollBox
    Left = 0
    Top = 82
    Width = 368
    Height = 698
    Anchors = [akLeft, akTop, akBottom]
    BevelInner = bvNone
    BevelOuter = bvNone
    BorderStyle = bsNone
    Color = clWhite
    ParentColor = False
    TabOrder = 1
    object gbViewLayout: TGroupBox
      Left = 14
      Top = 6
      Width = 336
      Height = 228
      Caption = ' Visualiza'#231#227'o e Layout '
      TabOrder = 0
      object lbViewMode: TLabel
        Left = 14
        Top = 24
        Width = 114
        Height = 15
        Caption = 'Modo de Exibi'#231#227'o:'
      end
      object lbFirstDay: TLabel
        Left = 176
        Top = 24
        Width = 128
        Height = 15
        Caption = 'Primeiro Dia da Semana:'
      end
      object lbSidebarW: TLabel
        Left = 14
        Top = 164
        Width = 196
        Height = 15
        Caption = 'Largura da Barra Lateral: 250 px'
      end
      object cbbViewMode: TComboBox
        Left = 14
        Top = 42
        Width = 150
        Height = 23
        Style = csDropDownList
        TabOrder = 0
        OnChange = LiveConfigChange
        Items.Strings = (
          'M'#234's (cvmMonth)'
          'Semana (cvmWeek)'
          'Dia (cvmDay)'
          'Agenda (cvmAgenda)')
      end
      object cbbFirstDay: TComboBox
        Left = 176
        Top = 42
        Width = 146
        Height = 23
        Style = csDropDownList
        TabOrder = 1
        OnChange = LiveConfigChange
        Items.Strings = (
          'Domingo (cfdSunday)'
          'Segunda (cfdMonday)')
      end
      object chkShowSidebar: TCheckBox
        Left = 14
        Top = 78
        Width = 280
        Height = 17
        Caption = 'Exibir Barra Lateral (ShowSidebar)'
        Checked = True
        State = cbChecked
        TabOrder = 2
        OnClick = LiveConfigChange
      end
      object chkShowToolbar: TCheckBox
        Left = 14
        Top = 104
        Width = 280
        Height = 17
        Caption = 'Exibir Barra Superior (ShowToolbar)'
        Checked = True
        State = cbChecked
        TabOrder = 3
        OnClick = LiveConfigChange
      end
      object chkShowWeekends: TCheckBox
        Left = 14
        Top = 130
        Width = 280
        Height = 17
        Caption = 'Exibir Fins de Semana (ShowWeekends)'
        Checked = True
        State = cbChecked
        TabOrder = 4
        OnClick = LiveConfigChange
      end
      object tbarSidebarW: TTrackBar
        Left = 10
        Top = 182
        Width = 314
        Height = 30
        Frequency = 20
        Max = 340
        Min = 190
        Position = 250
        TabOrder = 5
        OnChange = LiveConfigChange
      end
    end
    object gbInteraction: TGroupBox
      Left = 14
      Top = 242
      Width = 336
      Height = 216
      Caption = ' Intera'#231#227'o e Apar'#234'ncia '
      TabOrder = 1
      object lbAccentColor: TLabel
        Left = 14
        Top = 104
        Width = 172
        Height = 15
        Caption = 'Cor de Destaque (AccentColor):'
      end
      object lbRounding: TLabel
        Left = 14
        Top = 156
        Width = 184
        Height = 15
        Caption = 'Arredondamento (Rounding): 12 px'
      end
      object chkAllowDragDrop: TCheckBox
        Left = 14
        Top = 24
        Width = 300
        Height = 17
        Caption = 'Reagendar por Arrastar e Soltar (AllowDragDrop)'
        Checked = True
        State = cbChecked
        TabOrder = 0
        OnClick = LiveConfigChange
      end
      object chkAllowQuickDialog: TCheckBox
        Left = 14
        Top = 50
        Width = 300
        Height = 17
        Caption = 'Di'#225'logo R'#225'pido de Evento (AllowQuickDialog)'
        Checked = True
        State = cbChecked
        TabOrder = 1
        OnClick = LiveConfigChange
      end
      object chkBlockMove: TCheckBox
        Left = 14
        Top = 76
        Width = 300
        Height = 17
        Caption = 'Bloquear movimenta'#231#227'o via OnEventMove'
        TabOrder = 2
      end
      object cbAccentColor: TColorBox
        Left = 14
        Top = 122
        Width = 308
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
        TabOrder = 3
        OnChange = ColorConfigChange
      end
      object tbarRounding: TTrackBar
        Left = 10
        Top = 174
        Width = 314
        Height = 30
        Frequency = 4
        Max = 24
        Min = 0
        Position = 12
        TabOrder = 4
        OnChange = LiveConfigChange
      end
    end
    object gbActions: TGroupBox
      Left = 14
      Top = 466
      Width = 336
      Height = 104
      Caption = ' A'#231#245'es R'#225'pidas '
      TabOrder = 2
      object btnNewEvent: TButton
        Left = 14
        Top = 24
        Width = 148
        Height = 30
        Caption = '+ Novo Evento'
        TabOrder = 0
        OnClick = btnNewEventClick
      end
      object btnGoToday: TButton
        Left = 174
        Top = 24
        Width = 148
        Height = 30
        Caption = 'Ir para Hoje'
        TabOrder = 1
        OnClick = btnGoTodayClick
      end
      object btnReloadSample: TButton
        Left = 14
        Top = 62
        Width = 148
        Height = 30
        Caption = 'Recarregar Exemplo'
        TabOrder = 2
        OnClick = btnReloadSampleClick
      end
      object btnClearEvents: TButton
        Left = 174
        Top = 62
        Width = 148
        Height = 30
        Caption = 'Limpar Eventos'
        TabOrder = 3
        OnClick = btnClearEventsClick
      end
    end
    object gbEventLog: TGroupBox
      Left = 14
      Top = 578
      Width = 336
      Height = 104
      Caption = ' Log de Eventos (Ao Vivo) '
      TabOrder = 3
      object lbEventStatus: TLabel
        Left = 14
        Top = 24
        Width = 308
        Height = 68
        AutoSize = False
        Caption = 'Aguardando intera'#231#227'o com o calend'#225'rio...'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 15426341
        Font.Height = -11
        Font.Name = 'Google Sans'
        Font.Style = [fsBold]
        ParentFont = False
        WordWrap = True
      end
    end
  end
end
