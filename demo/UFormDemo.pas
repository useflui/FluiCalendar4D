unit UFormDemo;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.UITypes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.ComCtrls,
  Vcl.Imaging.pngimage,
  FluiCalendar4D;

type
  TFormDemo = class(TForm)
    imgFlui: TImage;
    lbTitleSettings: TLabel;
    pnlPreviewContainer: TPanel;
    ScrollBox1: TScrollBox;
    gbViewLayout: TGroupBox;
    lbViewMode: TLabel;
    lbFirstDay: TLabel;
    lbSidebarW: TLabel;
    cbbViewMode: TComboBox;
    cbbFirstDay: TComboBox;
    chkShowSidebar: TCheckBox;
    chkShowToolbar: TCheckBox;
    chkShowWeekends: TCheckBox;
    tbarSidebarW: TTrackBar;
    gbInteraction: TGroupBox;
    lbAccentColor: TLabel;
    lbRounding: TLabel;
    chkAllowDragDrop: TCheckBox;
    chkAllowQuickDialog: TCheckBox;
    chkBlockMove: TCheckBox;
    cbAccentColor: TColorBox;
    tbarRounding: TTrackBar;
    gbActions: TGroupBox;
    btnNewEvent: TButton;
    btnGoToday: TButton;
    btnReloadSample: TButton;
    btnClearEvents: TButton;
    gbEventLog: TGroupBox;
    lbEventStatus: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure LiveConfigChange(Sender: TObject);
    procedure ColorConfigChange(Sender: TObject);
    procedure btnNewEventClick(Sender: TObject);
    procedure btnGoTodayClick(Sender: TObject);
    procedure btnReloadSampleClick(Sender: TObject);
    procedure btnClearEventsClick(Sender: TObject);
  private
    FLoadedFontPath: string;
    FUpdatingUI: Boolean;
    FCalendar: TFluiCalendar;
    procedure RegisterGoogleSansFont;
    procedure UnregisterGoogleSansFont;
    procedure LoadFluiLogo;
    procedure BuildCalendarPreview;
    procedure SyncControlsFromCalendar;
    procedure LogEvent(const AMessage: string);

    procedure HandleDateSelect(Sender: TObject; ADate: TDateTime);
    procedure HandleViewModeChange(Sender: TObject; AViewMode: TFluiCalendarViewMode);
    procedure HandleEventClick(Sender: TObject; AEvent: TFluiCalendarEventItem);
    procedure HandleEventDblClick(Sender: TObject; AEvent: TFluiCalendarEventItem);
    procedure HandleEventAdd(Sender: TObject; AEvent: TFluiCalendarEventItem);
    procedure HandleEventEdit(Sender: TObject; AEvent: TFluiCalendarEventItem);
    procedure HandleEventDelete(Sender: TObject; AEvent: TFluiCalendarEventItem);
    procedure HandleEventMove(Sender: TObject; AEvent: TFluiCalendarEventItem;
      OldStart, NewStart: TDateTime; var Allow: Boolean);
    procedure HandleTagFilterChange(Sender: TObject; ATag: TFluiCalendarTagItem);
  end;

var
  FormDemo: TFormDemo;

implementation

{$R *.dfm}

const
  FLUI_FR_PRIVATE = $10;

procedure TFormDemo.RegisterGoogleSansFont;
var
  LBaseDir: string;
  LCandidates: array[0..3] of string;
  I: Integer;
begin
  FLoadedFontPath := '';
  LBaseDir := ExtractFilePath(ParamStr(0));
  LCandidates[0] := LBaseDir + 'fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';
  LCandidates[1] := LBaseDir + '..\fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';
  LCandidates[2] := LBaseDir + '..\..\fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';
  LCandidates[3] := LBaseDir + '..\..\..\fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';

  for I := Low(LCandidates) to High(LCandidates) do
  begin
    if FileExists(LCandidates[I]) then
    begin
      if AddFontResourceEx(PChar(LCandidates[I]), FLUI_FR_PRIVATE, nil) > 0 then
      begin
        FLoadedFontPath := LCandidates[I];
        Font.Name := 'Google Sans';
        lbTitleSettings.Font.Name := 'Google Sans';
      end;
      Break;
    end;
  end;
end;

procedure TFormDemo.UnregisterGoogleSansFont;
begin
  if FLoadedFontPath <> '' then
  begin
    RemoveFontResourceEx(PChar(FLoadedFontPath), FLUI_FR_PRIVATE, nil);
    FLoadedFontPath := '';
  end;
end;

procedure TFormDemo.LoadFluiLogo;
var
  LStream: TResourceStream;
  LPng: TPngImage;
  LBaseDir: string;
  LCandidates: array[0..3] of string;
  I: Integer;
begin
  if FindResource(HInstance, 'FLUI_LOGO', RT_RCDATA) <> 0 then
  begin
    LStream := TResourceStream.Create(HInstance, 'FLUI_LOGO', RT_RCDATA);
    try
      LPng := TPngImage.Create;
      try
        LPng.LoadFromStream(LStream);
        imgFlui.Picture.Assign(LPng);
        Exit;
      finally
        LPng.Free;
      end;
    finally
      LStream.Free;
    end;
  end;

  LBaseDir := ExtractFilePath(ParamStr(0));
  LCandidates[0] := LBaseDir + 'assets\FLUI-logo.png';
  LCandidates[1] := LBaseDir + '..\assets\FLUI-logo.png';
  LCandidates[2] := LBaseDir + '..\..\assets\FLUI-logo.png';
  LCandidates[3] := LBaseDir + '..\..\..\assets\FLUI-logo.png';

  for I := Low(LCandidates) to High(LCandidates) do
  begin
    if FileExists(LCandidates[I]) then
    begin
      imgFlui.Picture.LoadFromFile(LCandidates[I]);
      Exit;
    end;
  end;
end;

procedure TFormDemo.FormCreate(Sender: TObject);
begin
  RegisterGoogleSansFont;
  LoadFluiLogo;

  FUpdatingUI := True;
  try
    BuildCalendarPreview;
    SyncControlsFromCalendar;
  finally
    FUpdatingUI := False;
  end;
end;

procedure TFormDemo.FormDestroy(Sender: TObject);
begin
  UnregisterGoogleSansFont;
end;

procedure TFormDemo.BuildCalendarPreview;
begin
  FCalendar := TFluiCalendar.Create(Self);
  FCalendar.Parent := pnlPreviewContainer;
  FCalendar.Align := alClient;
  FCalendar.AlignWithMargins := True;
  FCalendar.Margins.SetBounds(16, 16, 16, 16);
  FCalendar.Font.Name := 'Google Sans';
  FCalendar.Font.Size := 9;
  FCalendar.ViewMode := cvmMonth;
  FCalendar.FirstDayOfWeek := cfdSunday;
  FCalendar.ShowSidebar := True;
  FCalendar.SidebarWidth := 250;
  FCalendar.ShowToolbar := True;
  FCalendar.ShowWeekends := True;
  FCalendar.AllowDragDrop := True;
  FCalendar.AllowQuickDialog := True;
  FCalendar.Rounding := 12;
  FCalendar.AccentColor := FLUI_BLUE_600;

  FCalendar.OnDateSelect := HandleDateSelect;
  FCalendar.OnViewModeChange := HandleViewModeChange;
  FCalendar.OnEventClick := HandleEventClick;
  FCalendar.OnEventDblClick := HandleEventDblClick;
  FCalendar.OnEventAdd := HandleEventAdd;
  FCalendar.OnEventEdit := HandleEventEdit;
  FCalendar.OnEventDelete := HandleEventDelete;
  FCalendar.OnEventMove := HandleEventMove;
  FCalendar.OnTagFilterChange := HandleTagFilterChange;

  FCalendar.LoadSampleData;
  LogEvent(Format('Pronto! %d eventos e %d tags carregados. Clique, arraste ou dê duplo clique para interagir.',
    [FCalendar.Events.Count, FCalendar.Tags.Count]));
end;

procedure TFormDemo.SyncControlsFromCalendar;
begin
  if FCalendar = nil then
    Exit;

  cbbViewMode.ItemIndex := Ord(FCalendar.ViewMode);
  cbbFirstDay.ItemIndex := Ord(FCalendar.FirstDayOfWeek);
  chkShowSidebar.Checked := FCalendar.ShowSidebar;
  chkShowToolbar.Checked := FCalendar.ShowToolbar;
  chkShowWeekends.Checked := FCalendar.ShowWeekends;
  tbarSidebarW.Position := FCalendar.SidebarWidth;
  lbSidebarW.Caption := Format('Largura da Barra Lateral: %d px', [FCalendar.SidebarWidth]);

  chkAllowDragDrop.Checked := FCalendar.AllowDragDrop;
  chkAllowQuickDialog.Checked := FCalendar.AllowQuickDialog;
  cbAccentColor.Selected := FCalendar.AccentColor;
  tbarRounding.Position := FCalendar.Rounding;
  lbRounding.Caption := Format('Arredondamento (Rounding): %d px', [FCalendar.Rounding]);
end;

procedure TFormDemo.LogEvent(const AMessage: string);
begin
  lbEventStatus.Caption := Format('[%s] %s', [FormatDateTime('hh:nn:ss', Now), AMessage]);
end;

procedure TFormDemo.LiveConfigChange(Sender: TObject);
begin
  if FUpdatingUI or (FCalendar = nil) then
    Exit;

  FUpdatingUI := True;
  try
    if cbbViewMode.ItemIndex >= 0 then
      FCalendar.ViewMode := TFluiCalendarViewMode(cbbViewMode.ItemIndex);
    if cbbFirstDay.ItemIndex >= 0 then
      FCalendar.FirstDayOfWeek := TFluiCalendarFirstDay(cbbFirstDay.ItemIndex);

    FCalendar.ShowSidebar := chkShowSidebar.Checked;
    FCalendar.ShowToolbar := chkShowToolbar.Checked;
    FCalendar.ShowWeekends := chkShowWeekends.Checked;

    FCalendar.SidebarWidth := tbarSidebarW.Position;
    lbSidebarW.Caption := Format('Largura da Barra Lateral: %d px', [tbarSidebarW.Position]);

    FCalendar.AllowDragDrop := chkAllowDragDrop.Checked;
    FCalendar.AllowQuickDialog := chkAllowQuickDialog.Checked;

    FCalendar.Rounding := tbarRounding.Position;
    lbRounding.Caption := Format('Arredondamento (Rounding): %d px', [tbarRounding.Position]);
  finally
    FUpdatingUI := False;
  end;
end;

procedure TFormDemo.ColorConfigChange(Sender: TObject);
begin
  if FUpdatingUI or (FCalendar = nil) then
    Exit;

  FCalendar.AccentColor := cbAccentColor.Selected;
  LogEvent('AccentColor atualizado ao vivo.');
end;

procedure TFormDemo.btnNewEventClick(Sender: TObject);
begin
  if Assigned(FCalendar) then
    FCalendar.OpenNewEventDialog(Trunc(FCalendar.SelectedDate) + EncodeTime(10, 0, 0, 0));
end;

procedure TFormDemo.btnGoTodayClick(Sender: TObject);
begin
  if Assigned(FCalendar) then
    FCalendar.GoToToday;
end;

procedure TFormDemo.btnReloadSampleClick(Sender: TObject);
begin
  if Assigned(FCalendar) then
  begin
    FCalendar.LoadSampleData;
    LogEvent(Format('Dados de exemplo recarregados (%d eventos).', [FCalendar.Events.Count]));
  end;
end;

procedure TFormDemo.btnClearEventsClick(Sender: TObject);
begin
  if Assigned(FCalendar) then
  begin
    FCalendar.ClearEvents;
    LogEvent('Todos os eventos foram removidos (ClearEvents).');
  end;
end;

procedure TFormDemo.HandleDateSelect(Sender: TObject; ADate: TDateTime);
begin
  LogEvent(Format('OnDateSelect: %s', [FormatDateTime('dd/mm/yyyy', ADate)]));
end;

procedure TFormDemo.HandleViewModeChange(Sender: TObject; AViewMode: TFluiCalendarViewMode);
const
  VIEW_NAMES: array[TFluiCalendarViewMode] of string = (
    'Mês', 'Semana', 'Dia', 'Agenda'
  );
begin
  if not FUpdatingUI then
  begin
    FUpdatingUI := True;
    try
      cbbViewMode.ItemIndex := Ord(AViewMode);
    finally
      FUpdatingUI := False;
    end;
  end;
  LogEvent(Format('OnViewModeChange: %s', [VIEW_NAMES[AViewMode]]));
end;

procedure TFormDemo.HandleEventClick(Sender: TObject; AEvent: TFluiCalendarEventItem);
begin
  if Assigned(AEvent) then
    LogEvent(Format('OnEventClick: "%s" (%s)', [AEvent.Title, FormatDateTime('dd/mm hh:nn', AEvent.StartDateTime)]));
end;

procedure TFormDemo.HandleEventDblClick(Sender: TObject; AEvent: TFluiCalendarEventItem);
begin
  if Assigned(AEvent) then
    LogEvent(Format('OnEventDblClick: "%s"', [AEvent.Title]));
end;

procedure TFormDemo.HandleEventAdd(Sender: TObject; AEvent: TFluiCalendarEventItem);
begin
  if Assigned(AEvent) then
    LogEvent(Format('OnEventAdd: "%s" adicionado (%s).', [AEvent.Title, FormatDateTime('dd/mm hh:nn', AEvent.StartDateTime)]));
end;

procedure TFormDemo.HandleEventEdit(Sender: TObject; AEvent: TFluiCalendarEventItem);
begin
  if Assigned(AEvent) then
    LogEvent(Format('OnEventEdit: "%s" atualizado.', [AEvent.Title]));
end;

procedure TFormDemo.HandleEventDelete(Sender: TObject; AEvent: TFluiCalendarEventItem);
begin
  if Assigned(AEvent) then
    LogEvent(Format('OnEventDelete: "%s" excluído.', [AEvent.Title]));
end;

procedure TFormDemo.HandleEventMove(Sender: TObject; AEvent: TFluiCalendarEventItem;
  OldStart, NewStart: TDateTime; var Allow: Boolean);
begin
  if chkBlockMove.Checked then
  begin
    Allow := False;
    LogEvent(Format('OnEventMove bloqueado (Allow := False) para "%s".', [AEvent.Title]));
    Exit;
  end;

  LogEvent(Format('OnEventMove: "%s" movido de %s para %s.', [
    AEvent.Title,
    FormatDateTime('dd/mm hh:nn', OldStart),
    FormatDateTime('dd/mm hh:nn', NewStart)
  ]));
end;

procedure TFormDemo.HandleTagFilterChange(Sender: TObject; ATag: TFluiCalendarTagItem);
begin
  if ATag = nil then
    LogEvent('OnTagFilterChange: todas as tags ativadas (Todos).')
  else if ATag.Active then
    LogEvent(Format('OnTagFilterChange: tag "%s" ativada.', [ATag.Name]))
  else
    LogEvent(Format('OnTagFilterChange: tag "%s" ocultada.', [ATag.Name]));
end;

end.
