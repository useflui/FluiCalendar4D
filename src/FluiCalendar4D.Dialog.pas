unit FluiCalendar4D.Dialog;

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  System.DateUtils,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.ComCtrls,
  FluiCalendar4D;

type
  TFluiCalendarDialogResult = (
    cdrCancel,
    cdrSave,
    cdrDelete
  );

function ShowFluiCalendarEventDialog(AOwner: TComponent;
  ATags: TFluiCalendarTags;
  AEvent: TFluiCalendarEventItem;
  AIsNew: Boolean;
  AAccentColor: TColor;
  const AFontName: string;
  var ATitle, ATagId, AOrganizerName, AOrganizerInitials, ALocation, ADescription: string;
  var AOrganizerColor: TColor;
  var AStartDateTime, AEndDateTime: TDateTime;
  var AAllDay: Boolean): TFluiCalendarDialogResult;

implementation

type
  TFluiEventEditorForm = class(TForm)
  private
    FTags: TFluiCalendarTags;
    FAccentColor: TColor;
    FDialogResult: TFluiCalendarDialogResult;
    FSelectedOrgColor: TColor;

    FpnlHeader: TPanel;
    FlbHeaderTitle: TLabel;
    FlbHeaderSub: TLabel;

    FedtTitle: TEdit;
    FcbbTag: TComboBox;
    FdtpDate: TDateTimePicker;
    FchkAllDay: TCheckBox;
    FdtpStart: TDateTimePicker;
    FdtpEnd: TDateTimePicker;
    FedtOrganizer: TEdit;
    FedtInitials: TEdit;
    FcbbOrgColor: TComboBox;
    FedtLocation: TEdit;
    FmemDesc: TMemo;

    FpnlFooter: TPanel;
    FbtnDelete: TButton;
    FbtnCancel: TButton;
    FbtnSave: TButton;

    procedure BuildUI(AIsNew: Boolean; const AFontName: string);
    procedure PopulateTags(const ASelectedTagId: string);
    procedure PopulateOrgColors(AColor: TColor);
    procedure chkAllDayClick(Sender: TObject);
    procedure btnSaveClick(Sender: TObject);
    procedure btnDeleteClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure cbbTagDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure cbbOrgColorDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
  public
    constructor CreateEditor(AOwner: TComponent; ATags: TFluiCalendarTags;
      AIsNew: Boolean; AAccentColor: TColor; const AFontName: string);
  end;

const
  ORG_COLOR_NAMES: array[0..5] of string = (
    'Azul', 'Violeta', 'Esmeralda', 'Âmbar', 'Rosa', 'Grafite'
  );
  ORG_COLORS: array[0..5] of TColor = (
    FLUI_BLUE_600,
    FLUI_VIOLET_600,
    FLUI_EMERALD,
    FLUI_AMBER_600,
    FLUI_ROSE_600,
    FLUI_ZINC_900
  );

{ TFluiEventEditorForm }

constructor TFluiEventEditorForm.CreateEditor(AOwner: TComponent;
  ATags: TFluiCalendarTags; AIsNew: Boolean; AAccentColor: TColor;
  const AFontName: string);
begin
  inherited CreateNew(AOwner);
  FTags := ATags;
  FAccentColor := AAccentColor;
  FDialogResult := cdrCancel;
  FSelectedOrgColor := FLUI_BLUE_600;
  BuildUI(AIsNew, AFontName);
end;

procedure TFluiEventEditorForm.BuildUI(AIsNew: Boolean; const AFontName: string);
var
  LTop: Integer;
  LDivider: TShape;
  function AddLabel(const ACaption: string; ALeft, ATopPos: Integer): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := Self;
    Result.Left := ALeft;
    Result.Top := ATopPos;
    Result.Caption := ACaption;
    Result.Font.Name := AFontName;
    Result.Font.Size := 8;
    Result.Font.Style := [fsBold];
    Result.Font.Color := FLUI_ZINC_700;
  end;
begin
  BorderStyle := bsDialog;
  Position := poOwnerFormCenter;
  ClientWidth := 480;
  ClientHeight := 516;
  Color := clWhite;
  DoubleBuffered := True;
  Font.Name := AFontName;
  Font.Size := 9;
  Font.Color := FLUI_ZINC_900;

  if AIsNew then
    Caption := 'Novo Evento — FluiCalendar4D'
  else
    Caption := 'Editar Evento — FluiCalendar4D';

  // Header
  FpnlHeader := TPanel.Create(Self);
  FpnlHeader.Parent := Self;
  FpnlHeader.Align := alTop;
  FpnlHeader.Height := 66;
  FpnlHeader.BevelOuter := bvNone;
  FpnlHeader.Color := FLUI_ZINC_50;
  FpnlHeader.ParentBackground := False;

  FlbHeaderTitle := TLabel.Create(Self);
  FlbHeaderTitle.Parent := FpnlHeader;
  FlbHeaderTitle.Left := 22;
  FlbHeaderTitle.Top := 13;
  FlbHeaderTitle.Font.Name := AFontName;
  FlbHeaderTitle.Font.Size := 13;
  FlbHeaderTitle.Font.Style := [fsBold];
  FlbHeaderTitle.Font.Color := FLUI_ZINC_900;
  if AIsNew then
    FlbHeaderTitle.Caption := 'Novo Evento'
  else
    FlbHeaderTitle.Caption := 'Detalhes do Evento';

  FlbHeaderSub := TLabel.Create(Self);
  FlbHeaderSub.Parent := FpnlHeader;
  FlbHeaderSub.Left := 22;
  FlbHeaderSub.Top := 38;
  FlbHeaderSub.Font.Name := AFontName;
  FlbHeaderSub.Font.Size := 8;
  FlbHeaderSub.Font.Color := FLUI_ZINC_500;
  FlbHeaderSub.Caption := 'Preencha as informações de agenda, categoria e organizador.';

  LDivider := TShape.Create(Self);
  LDivider.Parent := FpnlHeader;
  LDivider.Align := alBottom;
  LDivider.Height := 1;
  LDivider.Pen.Color := FLUI_ZINC_200;
  LDivider.Brush.Color := FLUI_ZINC_200;

  // Fields
  LTop := 82;
  AddLabel('Título do Evento *', 22, LTop);
  FedtTitle := TEdit.Create(Self);
  FedtTitle.Parent := Self;
  FedtTitle.SetBounds(22, LTop + 18, 436, 25);
  FedtTitle.TabOrder := 0;

  Inc(LTop, 54);
  AddLabel('Categoria / Tag', 22, LTop);
  AddLabel('Data', 252, LTop);

  FcbbTag := TComboBox.Create(Self);
  FcbbTag.Parent := Self;
  FcbbTag.SetBounds(22, LTop + 18, 214, 26);
  FcbbTag.Style := csOwnerDrawFixed;
  FcbbTag.ItemHeight := 20;
  FcbbTag.OnDrawItem := cbbTagDrawItem;
  FcbbTag.TabOrder := 1;

  FdtpDate := TDateTimePicker.Create(Self);
  FdtpDate.Parent := Self;
  FdtpDate.SetBounds(252, LTop + 18, 206, 25);
  FdtpDate.Kind := dtkDate;
  FdtpDate.TabOrder := 2;

  Inc(LTop, 54);
  AddLabel('Horário de Início', 22, LTop);
  AddLabel('Horário de Término', 176, LTop);

  FdtpStart := TDateTimePicker.Create(Self);
  FdtpStart.Parent := Self;
  FdtpStart.SetBounds(22, LTop + 18, 138, 25);
  FdtpStart.Kind := dtkTime;
  FdtpStart.Format := 'HH:mm';
  FdtpStart.TabOrder := 3;

  FdtpEnd := TDateTimePicker.Create(Self);
  FdtpEnd.Parent := Self;
  FdtpEnd.SetBounds(176, LTop + 18, 138, 25);
  FdtpEnd.Kind := dtkTime;
  FdtpEnd.Format := 'HH:mm';
  FdtpEnd.TabOrder := 4;

  FchkAllDay := TCheckBox.Create(Self);
  FchkAllDay.Parent := Self;
  FchkAllDay.SetBounds(330, LTop + 21, 130, 20);
  FchkAllDay.Caption := 'Dia inteiro';
  FchkAllDay.OnClick := chkAllDayClick;
  FchkAllDay.TabOrder := 5;

  Inc(LTop, 54);
  AddLabel('Organizador', 22, LTop);
  AddLabel('Iniciais', 252, LTop);
  AddLabel('Cor Avatar', 330, LTop);

  FedtOrganizer := TEdit.Create(Self);
  FedtOrganizer.Parent := Self;
  FedtOrganizer.SetBounds(22, LTop + 18, 214, 25);
  FedtOrganizer.TabOrder := 6;

  FedtInitials := TEdit.Create(Self);
  FedtInitials.Parent := Self;
  FedtInitials.SetBounds(252, LTop + 18, 64, 25);
  FedtInitials.MaxLength := 2;
  FedtInitials.CharCase := ecUpperCase;
  FedtInitials.TabOrder := 7;

  FcbbOrgColor := TComboBox.Create(Self);
  FcbbOrgColor.Parent := Self;
  FcbbOrgColor.SetBounds(330, LTop + 18, 128, 26);
  FcbbOrgColor.Style := csOwnerDrawFixed;
  FcbbOrgColor.ItemHeight := 20;
  FcbbOrgColor.OnDrawItem := cbbOrgColorDrawItem;
  FcbbOrgColor.TabOrder := 8;

  Inc(LTop, 54);
  AddLabel('Local / Link', 22, LTop);
  FedtLocation := TEdit.Create(Self);
  FedtLocation.Parent := Self;
  FedtLocation.SetBounds(22, LTop + 18, 436, 25);
  FedtLocation.TabOrder := 9;

  Inc(LTop, 54);
  AddLabel('Descrição', 22, LTop);
  FmemDesc := TMemo.Create(Self);
  FmemDesc.Parent := Self;
  FmemDesc.SetBounds(22, LTop + 18, 436, 76);
  FmemDesc.ScrollBars := ssVertical;
  FmemDesc.TabOrder := 10;

  // Footer
  FpnlFooter := TPanel.Create(Self);
  FpnlFooter.Parent := Self;
  FpnlFooter.Align := alBottom;
  FpnlFooter.Height := 58;
  FpnlFooter.BevelOuter := bvNone;
  FpnlFooter.Color := FLUI_ZINC_50;
  FpnlFooter.ParentBackground := False;

  LDivider := TShape.Create(Self);
  LDivider.Parent := FpnlFooter;
  LDivider.Align := alTop;
  LDivider.Height := 1;
  LDivider.Pen.Color := FLUI_ZINC_200;
  LDivider.Brush.Color := FLUI_ZINC_200;

  FbtnDelete := TButton.Create(Self);
  FbtnDelete.Parent := FpnlFooter;
  FbtnDelete.SetBounds(22, 14, 96, 31);
  FbtnDelete.Caption := 'Excluir';
  FbtnDelete.Visible := not AIsNew;
  FbtnDelete.OnClick := btnDeleteClick;
  FbtnDelete.TabOrder := 11;

  FbtnCancel := TButton.Create(Self);
  FbtnCancel.Parent := FpnlFooter;
  FbtnCancel.SetBounds(238, 14, 100, 31);
  FbtnCancel.Caption := 'Cancelar';
  FbtnCancel.Cancel := True;
  FbtnCancel.OnClick := btnCancelClick;
  FbtnCancel.TabOrder := 12;

  FbtnSave := TButton.Create(Self);
  FbtnSave.Parent := FpnlFooter;
  FbtnSave.SetBounds(346, 14, 112, 31);
  if AIsNew then
    FbtnSave.Caption := 'Adicionar'
  else
    FbtnSave.Caption := 'Salvar';
  FbtnSave.Default := True;
  FbtnSave.OnClick := btnSaveClick;
  FbtnSave.TabOrder := 13;

  ActiveControl := FedtTitle;
end;

procedure TFluiEventEditorForm.PopulateTags(const ASelectedTagId: string);
var
  I, LSelIdx: Integer;
begin
  FcbbTag.Items.Clear;
  LSelIdx := 0;
  if Assigned(FTags) then
  begin
    for I := 0 to FTags.Count - 1 do
    begin
      FcbbTag.Items.AddObject(FTags[I].Name, FTags[I]);
      if SameText(FTags[I].Id, ASelectedTagId) then
        LSelIdx := I;
    end;
  end;
  if FcbbTag.Items.Count > 0 then
    FcbbTag.ItemIndex := LSelIdx;
end;

procedure TFluiEventEditorForm.PopulateOrgColors(AColor: TColor);
var
  I, LSelIdx: Integer;
begin
  FcbbOrgColor.Items.Clear;
  LSelIdx := 0;
  for I := Low(ORG_COLOR_NAMES) to High(ORG_COLOR_NAMES) do
  begin
    FcbbOrgColor.Items.Add(ORG_COLOR_NAMES[I]);
    if ColorToRGB(ORG_COLORS[I]) = ColorToRGB(AColor) then
      LSelIdx := I;
  end;
  FcbbOrgColor.ItemIndex := LSelIdx;
  FSelectedOrgColor := ORG_COLORS[LSelIdx];
end;

procedure TFluiEventEditorForm.chkAllDayClick(Sender: TObject);
begin
  FdtpStart.Enabled := not FchkAllDay.Checked;
  FdtpEnd.Enabled := not FchkAllDay.Checked;
end;

procedure TFluiEventEditorForm.btnSaveClick(Sender: TObject);
begin
  if Trim(FedtTitle.Text) = '' then
  begin
    MessageDlg('Informe um título para o evento.', mtWarning, [mbOK], 0);
    if FedtTitle.CanFocus then
      FedtTitle.SetFocus;
    Exit;
  end;

  if (not FchkAllDay.Checked) and (Frac(FdtpEnd.Time) <= Frac(FdtpStart.Time)) then
    FdtpEnd.Time := FdtpStart.Time + EncodeTime(1, 0, 0, 0);

  if (FcbbOrgColor.ItemIndex >= Low(ORG_COLORS)) and
     (FcbbOrgColor.ItemIndex <= High(ORG_COLORS)) then
    FSelectedOrgColor := ORG_COLORS[FcbbOrgColor.ItemIndex];

  FDialogResult := cdrSave;
  ModalResult := mrOk;
end;

procedure TFluiEventEditorForm.btnDeleteClick(Sender: TObject);
begin
  if MessageDlg('Deseja realmente excluir este evento?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    FDialogResult := cdrDelete;
    ModalResult := mrAbort;
  end;
end;

procedure TFluiEventEditorForm.btnCancelClick(Sender: TObject);
begin
  FDialogResult := cdrCancel;
  ModalResult := mrCancel;
end;

procedure TFluiEventEditorForm.cbbTagDrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  LCanvas: TCanvas;
  LTag: TFluiCalendarTagItem;
  LDotColor: TColor;
  LDotRect: TRect;
begin
  LCanvas := FcbbTag.Canvas;
  if odSelected in State then
  begin
    LCanvas.Brush.Color := FLUI_BLUE_50;
    LCanvas.Font.Color := FLUI_ZINC_900;
  end
  else
  begin
    LCanvas.Brush.Color := clWhite;
    LCanvas.Font.Color := FLUI_ZINC_900;
  end;
  LCanvas.FillRect(Rect);

  LDotColor := FAccentColor;
  if (Index >= 0) and (Index < FcbbTag.Items.Count) then
  begin
    if FcbbTag.Items.Objects[Index] is TFluiCalendarTagItem then
    begin
      LTag := TFluiCalendarTagItem(FcbbTag.Items.Objects[Index]);
      LDotColor := LTag.Color;
    end;
  end;

  LDotRect := System.Types.Rect(Rect.Left + 6, Rect.Top + 5, Rect.Left + 16, Rect.Top + 15);
  LCanvas.Brush.Color := LDotColor;
  LCanvas.Pen.Color := LDotColor;
  LCanvas.Ellipse(LDotRect);

  LCanvas.Brush.Style := bsClear;
  if (Index >= 0) and (Index < FcbbTag.Items.Count) then
    LCanvas.TextOut(Rect.Left + 24, Rect.Top + 2, FcbbTag.Items[Index]);
end;

procedure TFluiEventEditorForm.cbbOrgColorDrawItem(Control: TWinControl;
  Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  LCanvas: TCanvas;
  LDotColor: TColor;
  LDotRect: TRect;
begin
  LCanvas := FcbbOrgColor.Canvas;
  if odSelected in State then
  begin
    LCanvas.Brush.Color := FLUI_BLUE_50;
    LCanvas.Font.Color := FLUI_ZINC_900;
  end
  else
  begin
    LCanvas.Brush.Color := clWhite;
    LCanvas.Font.Color := FLUI_ZINC_900;
  end;
  LCanvas.FillRect(Rect);

  if (Index >= Low(ORG_COLORS)) and (Index <= High(ORG_COLORS)) then
    LDotColor := ORG_COLORS[Index]
  else
    LDotColor := FLUI_BLUE_600;

  LDotRect := System.Types.Rect(Rect.Left + 6, Rect.Top + 5, Rect.Left + 16, Rect.Top + 15);
  LCanvas.Brush.Color := LDotColor;
  LCanvas.Pen.Color := LDotColor;
  LCanvas.Ellipse(LDotRect);

  LCanvas.Brush.Style := bsClear;
  if (Index >= 0) and (Index < FcbbOrgColor.Items.Count) then
    LCanvas.TextOut(Rect.Left + 24, Rect.Top + 2, FcbbOrgColor.Items[Index]);
end;

function ShowFluiCalendarEventDialog(AOwner: TComponent;
  ATags: TFluiCalendarTags;
  AEvent: TFluiCalendarEventItem;
  AIsNew: Boolean;
  AAccentColor: TColor;
  const AFontName: string;
  var ATitle, ATagId, AOrganizerName, AOrganizerInitials, ALocation, ADescription: string;
  var AOrganizerColor: TColor;
  var AStartDateTime, AEndDateTime: TDateTime;
  var AAllDay: Boolean): TFluiCalendarDialogResult;
var
  LForm: TFluiEventEditorForm;
  LBaseDate: TDateTime;
  LTag: TFluiCalendarTagItem;
begin
  LForm := TFluiEventEditorForm.CreateEditor(AOwner, ATags, AIsNew, AAccentColor, AFontName);
  try
    LForm.FedtTitle.Text := ATitle;
    LForm.PopulateTags(ATagId);
    LForm.FdtpDate.Date := Trunc(AStartDateTime);
    LForm.FdtpStart.Time := Frac(AStartDateTime);
    if Frac(AEndDateTime) <= Frac(AStartDateTime) then
      LForm.FdtpEnd.Time := Frac(AStartDateTime) + EncodeTime(1, 0, 0, 0)
    else
      LForm.FdtpEnd.Time := Frac(AEndDateTime);
    LForm.FchkAllDay.Checked := AAllDay;
    LForm.chkAllDayClick(nil);
    LForm.FedtOrganizer.Text := AOrganizerName;
    LForm.FedtInitials.Text := AOrganizerInitials;
    LForm.PopulateOrgColors(AOrganizerColor);
    LForm.FedtLocation.Text := ALocation;
    LForm.FmemDesc.Text := ADescription;

    LForm.ShowModal;
    Result := LForm.FDialogResult;

    if Result = cdrSave then
    begin
      ATitle := Trim(LForm.FedtTitle.Text);
      if (LForm.FcbbTag.ItemIndex >= 0) and
         (LForm.FcbbTag.Items.Objects[LForm.FcbbTag.ItemIndex] is TFluiCalendarTagItem) then
      begin
        LTag := TFluiCalendarTagItem(LForm.FcbbTag.Items.Objects[LForm.FcbbTag.ItemIndex]);
        ATagId := LTag.Id;
      end;

      LBaseDate := Trunc(LForm.FdtpDate.Date);
      AAllDay := LForm.FchkAllDay.Checked;
      if AAllDay then
      begin
        AStartDateTime := LBaseDate;
        AEndDateTime := LBaseDate;
      end
      else
      begin
        AStartDateTime := LBaseDate + Frac(LForm.FdtpStart.Time);
        AEndDateTime := LBaseDate + Frac(LForm.FdtpEnd.Time);
      end;

      AOrganizerName := Trim(LForm.FedtOrganizer.Text);
      AOrganizerInitials := Trim(LForm.FedtInitials.Text);
      AOrganizerColor := LForm.FSelectedOrgColor;
      ALocation := Trim(LForm.FedtLocation.Text);
      ADescription := Trim(LForm.FmemDesc.Text);
    end;
  finally
    LForm.Free;
  end;
end;

end.
