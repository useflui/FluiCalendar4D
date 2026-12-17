unit FluiCalendar4D;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  System.Math,
  System.DateUtils,
  System.Generics.Collections,
  System.Generics.Defaults,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.StdCtrls,
  Vcl.Forms,
  Winapi.GDIPAPI,
  Winapi.GDIPOBJ;

const
  FLUI_ZINC_900    = $001B1818; // #18181B
  FLUI_ZINC_700    = $00463F3F; // #3F3F46
  FLUI_ZINC_500    = $007A7171; // #71717A
  FLUI_ZINC_400    = $00AAA1A1; // #A1A1AA
  FLUI_ZINC_300    = $00D8D4D4; // #D4D4D8
  FLUI_ZINC_200    = $00E7E4E4; // #E4E4E7
  FLUI_ZINC_100    = $00F5F4F4; // #F4F4F5
  FLUI_ZINC_50     = $00FAFAFA; // #FAFAFA
  FLUI_BLUE_600    = $00EB6325; // #2563EB
  FLUI_BLUE_50     = $00FFF6EF; // #EFF6FF
  FLUI_EMERALD     = $00699605; // #059669
  FLUI_EMERALD_50  = $00F5FDEC; // #ECFDF5
  FLUI_VIOLET_600  = $00ED3A7C; // #7C3AED
  FLUI_VIOLET_50   = $00FFF3F5; // #F5F3FF
  FLUI_AMBER_600   = $000677D9; // #D97706
  FLUI_AMBER_50    = $00EBFBFF; // #FFFBEB
  FLUI_ROSE_600    = $00481DE1; // #E11D48
  FLUI_ROSE_50     = $00F2F1FF; // #FFF1F2

type
  TFluiCalendar = class;
  TFluiCalendarTags = class;
  TFluiCalendarEvents = class;

  TFluiCalendarViewMode = (
    cvmMonth,
    cvmWeek,
    cvmDay,
    cvmAgenda
  );

  TFluiCalendarFirstDay = (
    cfdSunday,
    cfdMonday
  );

  TFluiCalendarTagItem = class(TCollectionItem)
  private
    FId: string;
    FName: string;
    FColor: TColor;
    FBackgroundColor: TColor;
    FActive: Boolean;
    procedure SetId(const Value: string);
    procedure SetName(const Value: string);
    procedure SetColor(const Value: TColor);
    procedure SetBackgroundColor(const Value: TColor);
    procedure SetActive(const Value: Boolean);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(Collection: TCollection); override;
    procedure Assign(Source: TPersistent); override;
  published
    property Id: string read FId write SetId;
    property Name: string read FName write SetName;
    property Color: TColor read FColor write SetColor default FLUI_BLUE_600;
    property BackgroundColor: TColor read FBackgroundColor write SetBackgroundColor default FLUI_BLUE_50;
    property Active: Boolean read FActive write SetActive default True;
  end;

  TFluiCalendarTags = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TFluiCalendarTagItem;
    procedure SetItem(Index: Integer; const Value: TFluiCalendarTagItem);
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AOwner: TPersistent);
    function Add: TFluiCalendarTagItem;
    function FindById(const AId: string): TFluiCalendarTagItem;
    property Items[Index: Integer]: TFluiCalendarTagItem read GetItem write SetItem; default;
  end;

  TFluiCalendarEventItem = class(TCollectionItem)
  private
    FId: string;
    FTitle: string;
    FDescription: string;
    FLocation: string;
    FOrganizerName: string;
    FOrganizerInitials: string;
    FOrganizerColor: TColor;
    FTagId: string;
    FStartDateTime: TDateTime;
    FEndDateTime: TDateTime;
    FAllDay: Boolean;
    procedure SetId(const Value: string);
    procedure SetTitle(const Value: string);
    procedure SetDescription(const Value: string);
    procedure SetLocation(const Value: string);
    procedure SetOrganizerName(const Value: string);
    procedure SetOrganizerInitials(const Value: string);
    procedure SetOrganizerColor(const Value: TColor);
    procedure SetTagId(const Value: string);
    procedure SetStartDateTime(const Value: TDateTime);
    procedure SetEndDateTime(const Value: TDateTime);
    procedure SetAllDay(const Value: Boolean);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(Collection: TCollection); override;
    procedure Assign(Source: TPersistent); override;
    function EffectiveInitials: string;
  published
    property Id: string read FId write SetId;
    property Title: string read FTitle write SetTitle;
    property Description: string read FDescription write SetDescription;
    property Location: string read FLocation write SetLocation;
    property OrganizerName: string read FOrganizerName write SetOrganizerName;
    property OrganizerInitials: string read FOrganizerInitials write SetOrganizerInitials;
    property OrganizerColor: TColor read FOrganizerColor write SetOrganizerColor default FLUI_BLUE_600;
    property TagId: string read FTagId write SetTagId;
    property StartDateTime: TDateTime read FStartDateTime write SetStartDateTime;
    property EndDateTime: TDateTime read FEndDateTime write SetEndDateTime;
    property AllDay: Boolean read FAllDay write SetAllDay default False;
  end;

  TFluiCalendarEvents = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TFluiCalendarEventItem;
    procedure SetItem(Index: Integer; const Value: TFluiCalendarEventItem);
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AOwner: TPersistent);
    function Add: TFluiCalendarEventItem;
    function FindById(const AId: string): TFluiCalendarEventItem;
    property Items[Index: Integer]: TFluiCalendarEventItem read GetItem write SetItem; default;
  end;

  TFluiCalendarDateEvent = procedure(Sender: TObject; ADate: TDateTime) of object;
  TFluiCalendarViewModeEvent = procedure(Sender: TObject; AViewMode: TFluiCalendarViewMode) of object;
  TFluiCalendarEventNotify = procedure(Sender: TObject; AEvent: TFluiCalendarEventItem) of object;
  TFluiCalendarEventMoveEvent = procedure(Sender: TObject; AEvent: TFluiCalendarEventItem;
    OldStart, NewStart: TDateTime; var Allow: Boolean) of object;
  TFluiCalendarTagFilterEvent = procedure(Sender: TObject; ATag: TFluiCalendarTagItem) of object;

  TFluiTagHitRect = record
    Rect: TRect;
    TagIndex: Integer;
    TagId: string;
  end;

  TFluiEventHitRect = record
    Rect: TRect;
    Event: TFluiCalendarEventItem;
    IsSidebar: Boolean;
  end;

  TFluiMonthCellInfo = record
    Rect: TRect;
    Date: TDateTime;
    IsCurrentMonth: Boolean;
    Col: Integer;
    Row: Integer;
  end;

  TFluiMoreHitRect = record
    Rect: TRect;
    Date: TDateTime;
    OverflowCount: Integer;
  end;

  TFluiTimeLayoutItem = record
    Event: TFluiCalendarEventItem;
    ColIndex: Integer;
    SubCol: Integer;
    SubColCount: Integer;
    StartMin: Integer;
    EndMin: Integer;
  end;

  TFluiCalendar = class(TCustomControl)
  private
    FTags: TFluiCalendarTags;
    FEvents: TFluiCalendarEvents;
    FViewMode: TFluiCalendarViewMode;
    FFirstDayOfWeek: TFluiCalendarFirstDay;
    FCurrentDate: TDateTime;
    FSelectedDate: TDateTime;
    FShowSidebar: Boolean;
    FSidebarWidth: Integer;
    FShowToolbar: Boolean;
    FShowWeekends: Boolean;
    FAllowDragDrop: Boolean;
    FAllowQuickDialog: Boolean;
    FRounding: Integer;
    FAccentColor: TColor;
    FBackgroundColor: TColor;
    FSidebarColor: TColor;
    FBorderColor: TColor;
    FTodayColor: TColor;
    FGridLineColor: TColor;
    FStartHour: Integer;
    FEndHour: Integer;
    FSearchText: string;

    FSearchEdit: TEdit;
    FSyncingSearch: Boolean;
    FSelectedEvent: TFluiCalendarEventItem;
    FHoveredEvent: TFluiCalendarEventItem;
    FHoveredTagId: string;
    FHoveredButton: Integer; // 0=none,1=NewEvent,2=TagReset,3=SearchClear,4=Today,5=Prev,6=Next,10..13=Tabs
    FHoveredDate: TDateTime;

    FSidebarScrollY: Integer;
    FSidebarMaxScrollY: Integer;
    FTimeScrollY: Integer;
    FTimeMaxScrollY: Integer;
    FAgendaScrollY: Integer;
    FAgendaMaxScrollY: Integer;

    // Layout & Hit rects
    FSidebarRect: TRect;
    FNewEventBtnRect: TRect;
    FTagResetRect: TRect;
    FTagSectionTop: Integer;
    FTagChipRects: TArray<TFluiTagHitRect>;
    FSearchSectionTop: Integer;
    FSearchBoxRect: TRect;
    FSearchClearRect: TRect;
    FSidebarListRect: TRect;
    FSidebarEventHits: TArray<TFluiEventHitRect>;

    FToolbarRect: TRect;
    FTodayBtnRect: TRect;
    FPrevBtnRect: TRect;
    FNextBtnRect: TRect;
    FViewTabRects: array[TFluiCalendarViewMode] of TRect;
    FMainAreaRect: TRect;

    FMonthHeaderRect: TRect;
    FMonthGridRect: TRect;
    FMonthCells: TArray<TFluiMonthCellInfo>;
    FMonthEventHits: TArray<TFluiEventHitRect>;
    FMonthMoreHits: TArray<TFluiMoreHitRect>;

    FTimeHeaderRect: TRect;
    FTimeAllDayRect: TRect;
    FTimeGridRect: TRect;
    FTimeColDates: TArray<TDateTime>;
    FTimeColRects: TArray<TRect>;
    FTimeEventHits: TArray<TFluiEventHitRect>;
    FTimeHourHeight: Integer;

    FAgendaListRect: TRect;
    FAgendaEventHits: TArray<TFluiEventHitRect>;

    // Drag & Drop state
    FPendingDragEvent: TFluiCalendarEventItem;
    FDragOrigin: TPoint;
    FDragMousePos: TPoint;
    FDragActive: Boolean;
    FDragHasValidTarget: Boolean;
    FDragTargetDateTime: TDateTime;
    FDragTargetRect: TRect;

    FLastClickPos: TPoint;
    FNextEventSeq: Integer;

    // Events
    FOnDateSelect: TFluiCalendarDateEvent;
    FOnViewModeChange: TFluiCalendarViewModeEvent;
    FOnEventClick: TFluiCalendarEventNotify;
    FOnEventDblClick: TFluiCalendarEventNotify;
    FOnEventAdd: TFluiCalendarEventNotify;
    FOnEventEdit: TFluiCalendarEventNotify;
    FOnEventDelete: TFluiCalendarEventNotify;
    FOnEventMove: TFluiCalendarEventMoveEvent;
    FOnTagFilterChange: TFluiCalendarTagFilterEvent;

    procedure SetTags(const Value: TFluiCalendarTags);
    procedure SetEvents(const Value: TFluiCalendarEvents);
    procedure SetViewMode(const Value: TFluiCalendarViewMode);
    procedure SetFirstDayOfWeek(const Value: TFluiCalendarFirstDay);
    procedure SetCurrentDate(const Value: TDateTime);
    procedure SetSelectedDate(const Value: TDateTime);
    procedure SetShowSidebar(const Value: Boolean);
    procedure SetSidebarWidth(const Value: Integer);
    procedure SetShowToolbar(const Value: Boolean);
    procedure SetShowWeekends(const Value: Boolean);
    procedure SetAllowDragDrop(const Value: Boolean);
    procedure SetAllowQuickDialog(const Value: Boolean);
    procedure SetRounding(const Value: Integer);
    procedure SetAccentColor(const Value: TColor);
    procedure SetBackgroundColor(const Value: TColor);
    procedure SetSidebarColor(const Value: TColor);
    procedure SetBorderColor(const Value: TColor);
    procedure SetTodayColor(const Value: TColor);
    procedure SetGridLineColor(const Value: TColor);
    procedure SetStartHour(const Value: Integer);
    procedure SetEndHour(const Value: Integer);
    procedure SetSearchText(const Value: string);

    procedure SearchEditChange(Sender: TObject);
    procedure UpdateSearchEditBounds;
    procedure EnsureSearchEdit;

    // Helpers
    function ColorToGDIP(AColor: TColor; AAlpha: Byte = 255): TGPColor;
    function AdjustBrightness(AColor: TColor; ADelta: Integer): TColor;
    function CreateRoundRectPath(const ARect: TGPRectF; ARadius: Single): TGPGraphicsPath;
    function CreateFontFamilySafe(const AFontName: string): TGPFontFamily;
    function GetGDIPlusFontStyle(AStyle: TFontStyles): Integer;
    procedure DrawTextGDIP(AGraphics: TGPGraphics; const AText: string;
      const ARect: TGPRectF; const AFontName: string; AFontSize: Single;
      AFontStyle: TFontStyles; AColor: TColor; AAlpha: Byte = 255;
      AAlign: TStringAlignment = StringAlignmentNear;
      ALineAlign: TStringAlignment = StringAlignmentCenter;
      ANoWrap: Boolean = True);
    function MeasureTextWidthGDIP(AGraphics: TGPGraphics; const AText: string;
      const AFontName: string; AFontSize: Single; AFontStyle: TFontStyles): Single;

    function GetPTBRMonthName(AMonth: Word): string;
    function GetPTBRMonthShort(AMonth: Word): string;
    function GetPTBRWeekdayShort(ADayOfWeek: Word): string; // 1=Dom..7=Sab
    function GetPTBRWeekdayFull(ADayOfWeek: Word): string;
    function GetToolbarTitle: string;
    function GetWeekStartDate(ADate: TDateTime): TDateTime;
    function GetVisibleColCount: Integer;
    function IsDateWeekend(ADate: TDateTime): Boolean;
    function EventMatchesTagFilter(AEvent: TFluiCalendarEventItem): Boolean;
    function EventMatchesSearch(AEvent: TFluiCalendarEventItem): Boolean;
    function EventOccursOnDate(AEvent: TFluiCalendarEventItem; ADate: TDateTime): Boolean;
    function GetFilteredEventsForDate(ADate: TDateTime): TArray<TFluiCalendarEventItem>;
    function GetFilteredMonthEvents: TArray<TFluiCalendarEventItem>;
    function GetTagEventCountInMonth(const ATagId: string): Integer;
    procedure GetEventColors(AEvent: TFluiCalendarEventItem; out AColor, ABgColor: TColor);
    function HasAnyInactiveTag: Boolean;
    function GenerateEventId: string;

    // Layout & Drawing
    procedure ComputeLayout(AGraphics: TGPGraphics);
    procedure PaintSidebar(AGraphics: TGPGraphics);
    procedure PaintToolbar(AGraphics: TGPGraphics);
    procedure PaintMonthView(AGraphics: TGPGraphics);
    procedure PaintWeekOrDayView(AGraphics: TGPGraphics; AIsDay: Boolean);
    procedure PaintAgendaView(AGraphics: TGPGraphics);
    procedure PaintDragGhost(AGraphics: TGPGraphics);
    procedure PaintScrollbar(AGraphics: TGPGraphics; const AViewport: TRect;
      AScrollY, AMaxScrollY: Integer);
    procedure DrawOrganizerAvatar(AGraphics: TGPGraphics; CX, CY, ADiam: Single;
      AColor: TColor; const AInitials: string);

    // Hit Testing & Drag
    function HitTestEvent(X, Y: Integer; out AIsSidebar: Boolean): TFluiCalendarEventItem;
    function HitTestMonthCell(X, Y: Integer; out ADate: TDateTime; out ACellRect: TRect): Boolean;
    function HitTestTimeSlot(X, Y: Integer; out ADateTime: TDateTime; out ASlotRect: TRect): Boolean;
    procedure UpdateDragTarget(X, Y: Integer);
    procedure UpdateHoverState(X, Y: Integer);
    procedure CancelDrag;

    // Event dispatchers
    procedure DoDateSelect(ADate: TDateTime);
    procedure DoViewModeChange(AViewMode: TFluiCalendarViewMode);
    procedure DoEventClick(AEvent: TFluiCalendarEventItem);
    procedure DoEventDblClick(AEvent: TFluiCalendarEventItem);
    procedure DoEventAdd(AEvent: TFluiCalendarEventItem);
    procedure DoEventEdit(AEvent: TFluiCalendarEventItem);
    procedure DoEventDelete(AEvent: TFluiCalendarEventItem);
    procedure DoTagFilterChange(ATag: TFluiCalendarTagItem);
  protected
    procedure CollectionChanged;
    procedure CreateWnd; override;
    procedure Loaded; override;
    procedure Paint; override;
    procedure Resize; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure DblClick; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure CMFontChanged(var Message: TMessage); message CM_FONTCHANGED;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMGetDlgCode(var Message: TWMGetDlgCode); message WM_GETDLGCODE;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    function AddTag(const AId, AName: string; AColor, ABackgroundColor: TColor;
      AActive: Boolean = True): TFluiCalendarTagItem;
    function AddEvent(const ATitle, ATagId: string;
      AStartDateTime, AEndDateTime: TDateTime;
      const AOrganizerName: string = '';
      const AOrganizerInitials: string = '';
      AOrganizerColor: TColor = FLUI_BLUE_600;
      const ALocation: string = '';
      const ADescription: string = '';
      AAllDay: Boolean = False): TFluiCalendarEventItem;
    function RemoveEvent(AEvent: TFluiCalendarEventItem): Boolean;
    function RemoveEventById(const AId: string): Boolean;
    function FindTagById(const AId: string): TFluiCalendarTagItem;
    procedure ClearEvents;
    procedure LoadSampleData;

    procedure GoToToday;
    procedure NavigatePrev;
    procedure NavigateNext;
    procedure SelectAllTags;
    procedure ToggleTag(const ATagId: string);

    function OpenNewEventDialog(ADefaultDateTime: TDateTime = 0): Boolean;
    function OpenEditEventDialog(AEvent: TFluiCalendarEventItem): Boolean;

    property SelectedEvent: TFluiCalendarEventItem read FSelectedEvent;
  published
    property Align;
    property Anchors;
    property Constraints;
    property Cursor;
    property Enabled;
    property Font;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property Visible;

    property ViewMode: TFluiCalendarViewMode read FViewMode write SetViewMode default cvmMonth;
    property FirstDayOfWeek: TFluiCalendarFirstDay read FFirstDayOfWeek write SetFirstDayOfWeek default cfdSunday;
    property CurrentDate: TDateTime read FCurrentDate write SetCurrentDate;
    property SelectedDate: TDateTime read FSelectedDate write SetSelectedDate;
    property ShowSidebar: Boolean read FShowSidebar write SetShowSidebar default True;
    property SidebarWidth: Integer read FSidebarWidth write SetSidebarWidth default 250;
    property ShowToolbar: Boolean read FShowToolbar write SetShowToolbar default True;
    property ShowWeekends: Boolean read FShowWeekends write SetShowWeekends default True;
    property AllowDragDrop: Boolean read FAllowDragDrop write SetAllowDragDrop default True;
    property AllowQuickDialog: Boolean read FAllowQuickDialog write SetAllowQuickDialog default True;
    property Rounding: Integer read FRounding write SetRounding default 12;
    property AccentColor: TColor read FAccentColor write SetAccentColor default FLUI_BLUE_600;
    property BackgroundColor: TColor read FBackgroundColor write SetBackgroundColor default clWhite;
    property SidebarColor: TColor read FSidebarColor write SetSidebarColor default FLUI_ZINC_50;
    property BorderColor: TColor read FBorderColor write SetBorderColor default FLUI_ZINC_200;
    property TodayColor: TColor read FTodayColor write SetTodayColor default FLUI_BLUE_600;
    property GridLineColor: TColor read FGridLineColor write SetGridLineColor default FLUI_ZINC_200;
    property StartHour: Integer read FStartHour write SetStartHour default 7;
    property EndHour: Integer read FEndHour write SetEndHour default 20;
    property SearchText: string read FSearchText write SetSearchText;
    property Tags: TFluiCalendarTags read FTags write SetTags;
    property Events: TFluiCalendarEvents read FEvents write SetEvents;

    property OnDateSelect: TFluiCalendarDateEvent read FOnDateSelect write FOnDateSelect;
    property OnViewModeChange: TFluiCalendarViewModeEvent read FOnViewModeChange write FOnViewModeChange;
    property OnEventClick: TFluiCalendarEventNotify read FOnEventClick write FOnEventClick;
    property OnEventDblClick: TFluiCalendarEventNotify read FOnEventDblClick write FOnEventDblClick;
    property OnEventAdd: TFluiCalendarEventNotify read FOnEventAdd write FOnEventAdd;
    property OnEventEdit: TFluiCalendarEventNotify read FOnEventEdit write FOnEventEdit;
    property OnEventDelete: TFluiCalendarEventNotify read FOnEventDelete write FOnEventDelete;
    property OnEventMove: TFluiCalendarEventMoveEvent read FOnEventMove write FOnEventMove;
    property OnTagFilterChange: TFluiCalendarTagFilterEvent read FOnTagFilterChange write FOnTagFilterChange;
  end;

procedure Register;

implementation

uses
  FluiCalendar4D.Dialog;

const
  EM_SETCUEBANNER = $1501;
  TOOLBAR_HEIGHT  = 58;
  MONTH_HDR_H     = 32;
  TIME_GUTTER_W   = 58;
  TIME_HDR_H      = 54;
  SIDEBAR_ITEM_H  = 58;
  AGENDA_CARD_H   = 68;
  AGENDA_HDR_H    = 32;

  BTN_NONE        = 0;
  BTN_NEW_EVENT   = 1;
  BTN_TAG_RESET   = 2;
  BTN_SEARCH_CLR  = 3;
  BTN_TODAY       = 4;
  BTN_PREV        = 5;
  BTN_NEXT        = 6;
  BTN_TAB_BASE    = 10;

procedure Register;
begin
  RegisterComponents('FLUI', [TFluiCalendar]);
end;

function ComputeInitials(const AName: string): string;
var
  LTrimmed: string;
  LSpacePos: Integer;
  LSecondPart: string;
begin
  LTrimmed := Trim(AName);
  if LTrimmed = '' then
    Exit('FL');
  LSpacePos := Pos(' ', LTrimmed);
  if LSpacePos > 0 then
  begin
    LSecondPart := Trim(Copy(LTrimmed, LSpacePos + 1, Length(LTrimmed)));
    if LSecondPart <> '' then
      Result := AnsiUpperCase(LTrimmed[1] + LSecondPart[1])
    else
      Result := AnsiUpperCase(Copy(LTrimmed, 1, 2));
  end
  else
    Result := AnsiUpperCase(Copy(LTrimmed, 1, 2));
end;

{ TFluiCalendarTagItem }

constructor TFluiCalendarTagItem.Create(Collection: TCollection);
begin
  inherited Create(Collection);
  FColor := FLUI_BLUE_600;
  FBackgroundColor := FLUI_BLUE_50;
  FActive := True;
end;

procedure TFluiCalendarTagItem.Assign(Source: TPersistent);
var
  LSrc: TFluiCalendarTagItem;
begin
  if Source is TFluiCalendarTagItem then
  begin
    LSrc := TFluiCalendarTagItem(Source);
    FId := LSrc.FId;
    FName := LSrc.FName;
    FColor := LSrc.FColor;
    FBackgroundColor := LSrc.FBackgroundColor;
    FActive := LSrc.FActive;
    Changed(False);
  end
  else
    inherited Assign(Source);
end;

function TFluiCalendarTagItem.GetDisplayName: string;
begin
  if FName <> '' then
    Result := FName
  else
    Result := inherited GetDisplayName;
end;

procedure TFluiCalendarTagItem.SetId(const Value: string);
begin
  if FId <> Value then
  begin
    FId := Value;
    Changed(False);
  end;
end;

procedure TFluiCalendarTagItem.SetName(const Value: string);
begin
  if FName <> Value then
  begin
    FName := Value;
    Changed(False);
  end;
end;

procedure TFluiCalendarTagItem.SetColor(const Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    Changed(False);
  end;
end;

procedure TFluiCalendarTagItem.SetBackgroundColor(const Value: TColor);
begin
  if FBackgroundColor <> Value then
  begin
    FBackgroundColor := Value;
    Changed(False);
  end;
end;

procedure TFluiCalendarTagItem.SetActive(const Value: Boolean);
begin
  if FActive <> Value then
  begin
    FActive := Value;
    Changed(False);
  end;
end;

{ TFluiCalendarTags }

constructor TFluiCalendarTags.Create(AOwner: TPersistent);
begin
  inherited Create(AOwner, TFluiCalendarTagItem);
end;

function TFluiCalendarTags.Add: TFluiCalendarTagItem;
begin
  Result := TFluiCalendarTagItem(inherited Add);
end;

function TFluiCalendarTags.FindById(const AId: string): TFluiCalendarTagItem;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to Count - 1 do
  begin
    if SameText(Items[I].Id, AId) then
    begin
      Result := Items[I];
      Exit;
    end;
  end;
end;

function TFluiCalendarTags.GetItem(Index: Integer): TFluiCalendarTagItem;
begin
  Result := TFluiCalendarTagItem(inherited GetItem(Index));
end;

procedure TFluiCalendarTags.SetItem(Index: Integer; const Value: TFluiCalendarTagItem);
begin
  inherited SetItem(Index, Value);
end;

procedure TFluiCalendarTags.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if GetOwner is TFluiCalendar then
    TFluiCalendar(GetOwner).CollectionChanged;
end;

{ TFluiCalendarEventItem }

constructor TFluiCalendarEventItem.Create(Collection: TCollection);
var
  LNow: TDateTime;
begin
  inherited Create(Collection);
  LNow := Date;
  FStartDateTime := LNow + EncodeTime(9, 0, 0, 0);
  FEndDateTime := LNow + EncodeTime(10, 0, 0, 0);
  FOrganizerColor := FLUI_BLUE_600;
  FAllDay := False;
end;

procedure TFluiCalendarEventItem.Assign(Source: TPersistent);
var
  LSrc: TFluiCalendarEventItem;
begin
  if Source is TFluiCalendarEventItem then
  begin
    LSrc := TFluiCalendarEventItem(Source);
    FId := LSrc.FId;
    FTitle := LSrc.FTitle;
    FDescription := LSrc.FDescription;
    FLocation := LSrc.FLocation;
    FOrganizerName := LSrc.FOrganizerName;
    FOrganizerInitials := LSrc.FOrganizerInitials;
    FOrganizerColor := LSrc.FOrganizerColor;
    FTagId := LSrc.FTagId;
    FStartDateTime := LSrc.FStartDateTime;
    FEndDateTime := LSrc.FEndDateTime;
    FAllDay := LSrc.FAllDay;
    Changed(False);
  end
  else
    inherited Assign(Source);
end;

function TFluiCalendarEventItem.EffectiveInitials: string;
begin
  if Trim(FOrganizerInitials) <> '' then
    Result := AnsiUpperCase(Copy(Trim(FOrganizerInitials), 1, 2))
  else
    Result := ComputeInitials(FOrganizerName);
end;

function TFluiCalendarEventItem.GetDisplayName: string;
begin
  if FTitle <> '' then
    Result := FTitle
  else
    Result := inherited GetDisplayName;
end;

procedure TFluiCalendarEventItem.SetId(const Value: string);
begin
  if FId <> Value then
  begin
    FId := Value;
    Changed(False);
  end;
end;

procedure TFluiCalendarEventItem.SetTitle(const Value: string);
begin
  if FTitle <> Value then
  begin
    FTitle := Value;
    Changed(False);
  end;
end;

procedure TFluiCalendarEventItem.SetDescription(const Value: string);
begin
  if FDescription <> Value then
  begin
    FDescription := Value;
    Changed(False);
  end;
end;

procedure TFluiCalendarEventItem.SetLocation(const Value: string);
begin
  if FLocation <> Value then
  begin
    FLocation := Value;
    Changed(False);
  end;
end;

procedure TFluiCalendarEventItem.SetOrganizerName(const Value: string);
begin
  if FOrganizerName <> Value then
  begin
    FOrganizerName := Value;
    Changed(False);
  end;
end;

procedure TFluiCalendarEventItem.SetOrganizerInitials(const Value: string);
begin
  if FOrganizerInitials <> Value then
  begin
    FOrganizerInitials := Value;
    Changed(False);
  end;
end;

procedure TFluiCalendarEventItem.SetOrganizerColor(const Value: TColor);
begin
  if FOrganizerColor <> Value then
  begin
    FOrganizerColor := Value;
    Changed(False);
  end;
end;

procedure TFluiCalendarEventItem.SetTagId(const Value: string);
begin
  if FTagId <> Value then
  begin
    FTagId := Value;
    Changed(False);
  end;
end;

procedure TFluiCalendarEventItem.SetStartDateTime(const Value: TDateTime);
begin
  if FStartDateTime <> Value then
  begin
    FStartDateTime := Value;
    Changed(False);
  end;
end;

procedure TFluiCalendarEventItem.SetEndDateTime(const Value: TDateTime);
begin
  if FEndDateTime <> Value then
  begin
    FEndDateTime := Value;
    Changed(False);
  end;
end;

procedure TFluiCalendarEventItem.SetAllDay(const Value: Boolean);
begin
  if FAllDay <> Value then
  begin
    FAllDay := Value;
    Changed(False);
  end;
end;

{ TFluiCalendarEvents }

constructor TFluiCalendarEvents.Create(AOwner: TPersistent);
begin
  inherited Create(AOwner, TFluiCalendarEventItem);
end;

function TFluiCalendarEvents.Add: TFluiCalendarEventItem;
begin
  Result := TFluiCalendarEventItem(inherited Add);
end;

function TFluiCalendarEvents.FindById(const AId: string): TFluiCalendarEventItem;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to Count - 1 do
  begin
    if SameText(Items[I].Id, AId) then
    begin
      Result := Items[I];
      Exit;
    end;
  end;
end;

function TFluiCalendarEvents.GetItem(Index: Integer): TFluiCalendarEventItem;
begin
  Result := TFluiCalendarEventItem(inherited GetItem(Index));
end;

procedure TFluiCalendarEvents.SetItem(Index: Integer; const Value: TFluiCalendarEventItem);
begin
  inherited SetItem(Index, Value);
end;

procedure TFluiCalendarEvents.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if GetOwner is TFluiCalendar then
    TFluiCalendar(GetOwner).CollectionChanged;
end;

{ TFluiCalendar }

constructor TFluiCalendar.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque, csClickEvents, csDoubleClicks];
  DoubleBuffered := True;
  TabStop := True;
  Width := 920;
  Height := 640;

  Font.Name := 'Google Sans';
  Font.Size := 9;
  Font.Color := FLUI_ZINC_900;

  FTags := TFluiCalendarTags.Create(Self);
  FEvents := TFluiCalendarEvents.Create(Self);

  FViewMode := cvmMonth;
  FFirstDayOfWeek := cfdSunday;
  FCurrentDate := Date;
  FSelectedDate := Date;
  FShowSidebar := True;
  FSidebarWidth := 250;
  FShowToolbar := True;
  FShowWeekends := True;
  FAllowDragDrop := True;
  FAllowQuickDialog := True;
  FRounding := 12;
  FAccentColor := FLUI_BLUE_600;
  FBackgroundColor := clWhite;
  FSidebarColor := FLUI_ZINC_50;
  FBorderColor := FLUI_ZINC_200;
  FTodayColor := FLUI_BLUE_600;
  FGridLineColor := FLUI_ZINC_200;
  FStartHour := 7;
  FEndHour := 20;
  FTimeHourHeight := 58;
  FHoveredButton := BTN_NONE;
  FHoveredDate := 0;
  FNextEventSeq := 1;

  if not (csDesigning in ComponentState) then
    EnsureSearchEdit;
end;

destructor TFluiCalendar.Destroy;
begin
  FreeAndNil(FEvents);
  FreeAndNil(FTags);
  inherited Destroy;
end;

procedure TFluiCalendar.EnsureSearchEdit;
begin
  if (FSearchEdit = nil) and (not (csDesigning in ComponentState)) then
  begin
    FSearchEdit := TEdit.Create(Self);
    FSearchEdit.Parent := Self;
    FSearchEdit.BorderStyle := bsNone;
    FSearchEdit.Color := clWhite;
    FSearchEdit.Font.Name := Font.Name;
    FSearchEdit.Font.Size := 9;
    FSearchEdit.Font.Color := FLUI_ZINC_900;
    FSearchEdit.OnChange := SearchEditChange;
    FSearchEdit.Visible := FShowSidebar;
  end;
end;

procedure TFluiCalendar.CreateWnd;
begin
  inherited CreateWnd;
  if not (csDesigning in ComponentState) then
  begin
    EnsureSearchEdit;
    if Assigned(FSearchEdit) and FSearchEdit.HandleAllocated then
      SendMessage(FSearchEdit.Handle, EM_SETCUEBANNER, 1, LPARAM(PChar('Buscar eventos...')));
    UpdateSearchEditBounds;
  end;
end;

procedure TFluiCalendar.Loaded;
begin
  inherited Loaded;
  if not (csDesigning in ComponentState) then
  begin
    EnsureSearchEdit;
    UpdateSearchEditBounds;
  end;
  Invalidate;
end;

procedure TFluiCalendar.CollectionChanged;
begin
  if Assigned(FSelectedEvent) and (FEvents.FindById(FSelectedEvent.Id) = nil) then
    FSelectedEvent := nil;
  if Assigned(FHoveredEvent) and (FEvents.FindById(FHoveredEvent.Id) = nil) then
    FHoveredEvent := nil;
  if Assigned(FPendingDragEvent) and (FEvents.FindById(FPendingDragEvent.Id) = nil) then
    CancelDrag;
  Invalidate;
end;

procedure TFluiCalendar.SearchEditChange(Sender: TObject);
begin
  if FSyncingSearch then
    Exit;
  FSearchText := FSearchEdit.Text;
  FSidebarScrollY := 0;
  Invalidate;
end;

procedure TFluiCalendar.UpdateSearchEditBounds;
var
  LEditLeft, LEditTop, LEditW, LEditH: Integer;
begin
  if (FSearchEdit = nil) or (csDesigning in ComponentState) then
    Exit;

  if (not FShowSidebar) or (FSidebarWidth < 130) or IsRectEmpty(FSearchBoxRect) then
  begin
    FSearchEdit.Visible := False;
    Exit;
  end;

  LEditLeft := FSearchBoxRect.Left + 28;
  LEditW := FSearchBoxRect.Right - LEditLeft - 24;
  LEditH := 18;
  LEditTop := FSearchBoxRect.Top + ((FSearchBoxRect.Height - LEditH) div 2) + 1;

  if LEditW < 20 then
  begin
    FSearchEdit.Visible := False;
    Exit;
  end;

  if (FSearchEdit.Left <> LEditLeft) or (FSearchEdit.Top <> LEditTop) or
     (FSearchEdit.Width <> LEditW) or (FSearchEdit.Height <> LEditH) then
    FSearchEdit.SetBounds(LEditLeft, LEditTop, LEditW, LEditH);

  if not FSearchEdit.Visible then
    FSearchEdit.Visible := True;

  if FSearchEdit.HandleAllocated then
    SendMessage(FSearchEdit.Handle, EM_SETCUEBANNER, 1, LPARAM(PChar('Buscar eventos...')));
end;

function TFluiCalendar.ColorToGDIP(AColor: TColor; AAlpha: Byte): TGPColor;
var
  LRGB: LongInt;
begin
  LRGB := ColorToRGB(AColor);
  Result := MakeColor(AAlpha, GetRValue(LRGB), GetGValue(LRGB), GetBValue(LRGB));
end;

function TFluiCalendar.AdjustBrightness(AColor: TColor; ADelta: Integer): TColor;
var
  LRGB: LongInt;
  R, G, B: Integer;
begin
  LRGB := ColorToRGB(AColor);
  R := EnsureRange(GetRValue(LRGB) + ADelta, 0, 255);
  G := EnsureRange(GetGValue(LRGB) + ADelta, 0, 255);
  B := EnsureRange(GetBValue(LRGB) + ADelta, 0, 255);
  Result := RGB(R, G, B);
end;

function TFluiCalendar.CreateRoundRectPath(const ARect: TGPRectF; ARadius: Single): TGPGraphicsPath;
var
  LPath: TGPGraphicsPath;
  LDiam: Single;
  LMaxR: Single;
begin
  LPath := TGPGraphicsPath.Create;
  LMaxR := Min(ARect.Width, ARect.Height) * 0.5;
  if ARadius > LMaxR then
    ARadius := LMaxR;
  if ARadius <= 0.5 then
  begin
    LPath.AddRectangle(ARect);
    Result := LPath;
    Exit;
  end;

  LDiam := ARadius * 2.0;
  LPath.AddArc(ARect.X, ARect.Y, LDiam, LDiam, 180, 90);
  LPath.AddArc(ARect.X + ARect.Width - LDiam, ARect.Y, LDiam, LDiam, 270, 90);
  LPath.AddArc(ARect.X + ARect.Width - LDiam, ARect.Y + ARect.Height - LDiam, LDiam, LDiam, 0, 90);
  LPath.AddArc(ARect.X, ARect.Y + ARect.Height - LDiam, LDiam, LDiam, 90, 90);
  LPath.CloseFigure;
  Result := LPath;
end;

function TFluiCalendar.CreateFontFamilySafe(const AFontName: string): TGPFontFamily;
begin
  Result := TGPFontFamily.Create(AFontName);
  if Result.GetLastStatus <> Ok then
  begin
    Result.Free;
    Result := TGPFontFamily.Create('Segoe UI');
    if Result.GetLastStatus <> Ok then
    begin
      Result.Free;
      Result := TGPFontFamily.GenericSansSerif.Clone;
    end;
  end;
end;

function TFluiCalendar.GetGDIPlusFontStyle(AStyle: TFontStyles): Integer;
begin
  Result := FontStyleRegular;
  if fsBold in AStyle then
    Result := Result or FontStyleBold;
  if fsItalic in AStyle then
    Result := Result or FontStyleItalic;
  if fsUnderline in AStyle then
    Result := Result or FontStyleUnderline;
  if fsStrikeOut in AStyle then
    Result := Result or FontStyleStrikeout;
end;

procedure TFluiCalendar.DrawTextGDIP(AGraphics: TGPGraphics; const AText: string;
  const ARect: TGPRectF; const AFontName: string; AFontSize: Single;
  AFontStyle: TFontStyles; AColor: TColor; AAlpha: Byte;
  AAlign, ALineAlign: TStringAlignment; ANoWrap: Boolean);
var
  LFamily: TGPFontFamily;
  LFont: TGPFont;
  LBrush: TGPSolidBrush;
  LFormat: TGPStringFormat;
  LFlags: Integer;
begin
  if (AText = '') or (ARect.Width <= 1) or (ARect.Height <= 1) then
    Exit;

  LFamily := CreateFontFamilySafe(AFontName);
  try
    LFont := TGPFont.Create(LFamily, AFontSize, GetGDIPlusFontStyle(AFontStyle), UnitPoint);
    try
      LBrush := TGPSolidBrush.Create(ColorToGDIP(AColor, AAlpha));
      try
        LFormat := TGPStringFormat.Create;
        try
          LFlags := 0;
          if ANoWrap then
            LFlags := StringFormatFlagsNoWrap;
          LFormat.SetFormatFlags(LFlags);
          LFormat.SetAlignment(AAlign);
          LFormat.SetLineAlignment(ALineAlign);
          LFormat.SetTrimming(StringTrimmingEllipsisCharacter);
          AGraphics.DrawString(AText, Length(AText), LFont, ARect, LFormat, LBrush);
        finally
          LFormat.Free;
        end;
      finally
        LBrush.Free;
      end;
    finally
      LFont.Free;
    end;
  finally
    LFamily.Free;
  end;
end;

function TFluiCalendar.MeasureTextWidthGDIP(AGraphics: TGPGraphics; const AText: string;
  const AFontName: string; AFontSize: Single; AFontStyle: TFontStyles): Single;
var
  LFamily: TGPFontFamily;
  LFont: TGPFont;
  LFormat: TGPStringFormat;
  LBound: TGPRectF;
  LLayout: TGPRectF;
begin
  Result := 0;
  if AText = '' then
    Exit;

  LFamily := CreateFontFamilySafe(AFontName);
  try
    LFont := TGPFont.Create(LFamily, AFontSize, GetGDIPlusFontStyle(AFontStyle), UnitPoint);
    try
      LFormat := TGPStringFormat.Create;
      try
        LFormat.SetFormatFlags(StringFormatFlagsNoWrap or StringFormatFlagsMeasureTrailingSpaces);
        LLayout := MakeRect(0.0, 0.0, 2000.0, 100.0);
        AGraphics.MeasureString(AText, Length(AText), LFont, LLayout, LFormat, LBound);
        Result := LBound.Width;
      finally
        LFormat.Free;
      end;
    finally
      LFont.Free;
    end;
  finally
    LFamily.Free;
  end;
end;

function TFluiCalendar.GetPTBRMonthName(AMonth: Word): string;
const
  MONTHS: array[1..12] of string = (
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
  );
begin
  if (AMonth >= 1) and (AMonth <= 12) then
    Result := MONTHS[AMonth]
  else
    Result := '';
end;

function TFluiCalendar.GetPTBRMonthShort(AMonth: Word): string;
const
  MONTHS_SHORT: array[1..12] of string = (
    'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
    'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'
  );
begin
  if (AMonth >= 1) and (AMonth <= 12) then
    Result := MONTHS_SHORT[AMonth]
  else
    Result := '';
end;

function TFluiCalendar.GetPTBRWeekdayShort(ADayOfWeek: Word): string;
const
  DAYS_SHORT: array[1..7] of string = (
    'Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'
  );
begin
  if (ADayOfWeek >= 1) and (ADayOfWeek <= 7) then
    Result := DAYS_SHORT[ADayOfWeek]
  else
    Result := '';
end;

function TFluiCalendar.GetPTBRWeekdayFull(ADayOfWeek: Word): string;
const
  DAYS_FULL: array[1..7] of string = (
    'Domingo', 'Segunda-feira', 'Terça-feira', 'Quarta-feira',
    'Quinta-feira', 'Sexta-feira', 'Sábado'
  );
begin
  if (ADayOfWeek >= 1) and (ADayOfWeek <= 7) then
    Result := DAYS_FULL[ADayOfWeek]
  else
    Result := '';
end;

function TFluiCalendar.GetWeekStartDate(ADate: TDateTime): TDateTime;
var
  LDow: Word;
  LOffset: Integer;
begin
  LDow := DayOfWeek(Trunc(ADate)); // 1=Sun .. 7=Sat
  if FFirstDayOfWeek = cfdMonday then
  begin
    if LDow = 1 then
      LOffset := 6
    else
      LOffset := LDow - 2;
  end
  else
    LOffset := LDow - 1;
  Result := Trunc(ADate) - LOffset;
end;

function TFluiCalendar.GetVisibleColCount: Integer;
begin
  if FShowWeekends then
    Result := 7
  else
    Result := 5;
end;

function TFluiCalendar.IsDateWeekend(ADate: TDateTime): Boolean;
var
  LDow: Word;
begin
  LDow := DayOfWeek(Trunc(ADate));
  Result := (LDow = 1) or (LDow = 7);
end;

function TFluiCalendar.GetToolbarTitle: string;
var
  LStart, LEnd: TDateTime;
  Y1, M1, D1, Y2, M2, D2: Word;
begin
  case FViewMode of
    cvmMonth, cvmAgenda:
      begin
        DecodeDate(FCurrentDate, Y1, M1, D1);
        Result := Format('%s %d', [GetPTBRMonthName(M1), Y1]);
      end;
    cvmWeek:
      begin
        LStart := GetWeekStartDate(FCurrentDate);
        if not FShowWeekends then
        begin
          while IsDateWeekend(LStart) do
            LStart := LStart + 1;
          LEnd := LStart + 4;
        end
        else
          LEnd := LStart + 6;
        DecodeDate(LStart, Y1, M1, D1);
        DecodeDate(LEnd, Y2, M2, D2);
        if (M1 = M2) and (Y1 = Y2) then
          Result := Format('%d – %d de %s %d', [D1, D2, GetPTBRMonthName(M1), Y1])
        else if Y1 = Y2 then
          Result := Format('%d %s – %d %s %d', [D1, GetPTBRMonthShort(M1), D2, GetPTBRMonthShort(M2), Y1])
        else
          Result := Format('%d %s %d – %d %s %d', [D1, GetPTBRMonthShort(M1), Y1, D2, GetPTBRMonthShort(M2), Y2]);
      end;
    cvmDay:
      begin
        DecodeDate(FSelectedDate, Y1, M1, D1);
        Result := Format('%s, %d de %s %d', [
          GetPTBRWeekdayFull(DayOfWeek(FSelectedDate)),
          D1,
          GetPTBRMonthName(M1),
          Y1
        ]);
      end;
  end;
end;

function TFluiCalendar.EventMatchesTagFilter(AEvent: TFluiCalendarEventItem): Boolean;
var
  LTag: TFluiCalendarTagItem;
begin
  if AEvent = nil then
    Exit(False);
  if FTags.Count = 0 then
    Exit(True);
  LTag := FTags.FindById(AEvent.TagId);
  if LTag = nil then
    Result := True
  else
    Result := LTag.Active;
end;

function TFluiCalendar.EventMatchesSearch(AEvent: TFluiCalendarEventItem): Boolean;
var
  LQuery: string;
begin
  LQuery := AnsiLowerCase(Trim(FSearchText));
  if LQuery = '' then
    Exit(True);
  Result :=
    (Pos(LQuery, AnsiLowerCase(AEvent.Title)) > 0) or
    (Pos(LQuery, AnsiLowerCase(AEvent.Description)) > 0) or
    (Pos(LQuery, AnsiLowerCase(AEvent.OrganizerName)) > 0) or
    (Pos(LQuery, AnsiLowerCase(AEvent.Location)) > 0);
end;

function TFluiCalendar.EventOccursOnDate(AEvent: TFluiCalendarEventItem; ADate: TDateTime): Boolean;
var
  LDay, LStartDay, LEndDay: TDateTime;
begin
  LDay := Trunc(ADate);
  LStartDay := Trunc(AEvent.StartDateTime);
  LEndDay := Trunc(AEvent.EndDateTime);
  if LEndDay < LStartDay then
    LEndDay := LStartDay;
  Result := (LDay >= LStartDay) and (LDay <= LEndDay);
end;

function TFluiCalendar.GetFilteredEventsForDate(ADate: TDateTime): TArray<TFluiCalendarEventItem>;
var
  LList: TList<TFluiCalendarEventItem>;
  I: Integer;
  LEv: TFluiCalendarEventItem;
begin
  LList := TList<TFluiCalendarEventItem>.Create;
  try
    for I := 0 to FEvents.Count - 1 do
    begin
      LEv := FEvents[I];
      if EventMatchesTagFilter(LEv) and EventOccursOnDate(LEv, ADate) then
        LList.Add(LEv);
    end;
    LList.Sort(TComparer<TFluiCalendarEventItem>.Construct(
      function(const Left, Right: TFluiCalendarEventItem): Integer
      begin
        if Left.AllDay and (not Right.AllDay) then
          Exit(-1);
        if (not Left.AllDay) and Right.AllDay then
          Exit(1);
        if Left.StartDateTime < Right.StartDateTime then
          Result := -1
        else if Left.StartDateTime > Right.StartDateTime then
          Result := 1
        else
          Result := CompareText(Left.Title, Right.Title);
      end));
    Result := LList.ToArray;
  finally
    LList.Free;
  end;
end;

function TFluiCalendar.GetFilteredMonthEvents: TArray<TFluiCalendarEventItem>;
var
  LList: TList<TFluiCalendarEventItem>;
  Y, M, D: Word;
  LMonthStart, LMonthEnd: TDateTime;
  I: Integer;
  LEv: TFluiCalendarEventItem;
begin
  DecodeDate(FCurrentDate, Y, M, D);
  LMonthStart := EncodeDate(Y, M, 1);
  LMonthEnd := EndOfAMonth(Y, M);

  LList := TList<TFluiCalendarEventItem>.Create;
  try
    for I := 0 to FEvents.Count - 1 do
    begin
      LEv := FEvents[I];
      if EventMatchesTagFilter(LEv) and EventMatchesSearch(LEv) then
      begin
        if (Trunc(LEv.StartDateTime) <= Trunc(LMonthEnd)) and
           (Trunc(Max(LEv.EndDateTime, LEv.StartDateTime)) >= Trunc(LMonthStart)) then
          LList.Add(LEv);
      end;
    end;
    LList.Sort(TComparer<TFluiCalendarEventItem>.Construct(
      function(const Left, Right: TFluiCalendarEventItem): Integer
      begin
        if Left.StartDateTime < Right.StartDateTime then
          Result := -1
        else if Left.StartDateTime > Right.StartDateTime then
          Result := 1
        else
          Result := CompareText(Left.Title, Right.Title);
      end));
    Result := LList.ToArray;
  finally
    LList.Free;
  end;
end;

function TFluiCalendar.GetTagEventCountInMonth(const ATagId: string): Integer;
var
  Y, M, D: Word;
  LMonthStart, LMonthEnd: TDateTime;
  I: Integer;
  LEv: TFluiCalendarEventItem;
begin
  Result := 0;
  DecodeDate(FCurrentDate, Y, M, D);
  LMonthStart := EncodeDate(Y, M, 1);
  LMonthEnd := EndOfAMonth(Y, M);

  for I := 0 to FEvents.Count - 1 do
  begin
    LEv := FEvents[I];
    if SameText(LEv.TagId, ATagId) and
       (Trunc(LEv.StartDateTime) <= Trunc(LMonthEnd)) and
       (Trunc(Max(LEv.EndDateTime, LEv.StartDateTime)) >= Trunc(LMonthStart)) then
      Inc(Result);
  end;
end;

procedure TFluiCalendar.GetEventColors(AEvent: TFluiCalendarEventItem; out AColor, ABgColor: TColor);
var
  LTag: TFluiCalendarTagItem;
begin
  LTag := nil;
  if Assigned(AEvent) then
    LTag := FTags.FindById(AEvent.TagId);
  if Assigned(LTag) then
  begin
    AColor := LTag.Color;
    ABgColor := LTag.BackgroundColor;
  end
  else
  begin
    AColor := FAccentColor;
    ABgColor := FLUI_BLUE_50;
  end;
end;

function TFluiCalendar.HasAnyInactiveTag: Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to FTags.Count - 1 do
    if not FTags[I].Active then
      Exit(True);
end;

function TFluiCalendar.GenerateEventId: string;
begin
  Inc(FNextEventSeq);
  Result := Format('evt_%d_%d', [FNextEventSeq, GetTickCount]);
end;

procedure TFluiCalendar.ComputeLayout(AGraphics: TGPGraphics);
var
  LMainLeft, LMainTop: Integer;
  LPad, LX, LY, LChipH, LChipGap, LChipW, LMaxX: Integer;
  I: Integer;
  LCountText, LChipLabel: string;
  LTabW, LTabX, LTabY: Integer;
  LMode: TFluiCalendarViewMode;
  LToolbarRight: Integer;
begin
  // Sidebar layout
  if FShowSidebar and (FSidebarWidth >= 140) and (ClientWidth > FSidebarWidth + 240) then
  begin
    FSidebarRect := Rect(1, 1, FSidebarWidth, ClientHeight - 1);
    LMainLeft := FSidebarWidth;
  end
  else
  begin
    FSidebarRect := Rect(0, 0, 0, 0);
    LMainLeft := 1;
  end;

  if not IsRectEmpty(FSidebarRect) then
  begin
    LPad := 16;
    FNewEventBtnRect := Rect(
      FSidebarRect.Left + LPad,
      FSidebarRect.Top + 14,
      FSidebarRect.Right - LPad,
      FSidebarRect.Top + 50
    );

    FTagSectionTop := FNewEventBtnRect.Bottom + 18;
    FTagResetRect := Rect(
      FSidebarRect.Right - LPad - 46,
      FTagSectionTop - 2,
      FSidebarRect.Right - LPad,
      FTagSectionTop + 18
    );

    LX := FSidebarRect.Left + LPad;
    LY := FTagSectionTop + 24;
    LMaxX := FSidebarRect.Right - LPad;
    LChipH := 26;
    LChipGap := 6;
    SetLength(FTagChipRects, FTags.Count);

    for I := 0 to FTags.Count - 1 do
    begin
      LCountText := IntToStr(GetTagEventCountInMonth(FTags[I].Id));
      LChipLabel := FTags[I].Name + ' ' + LCountText;
      LChipW := Round(MeasureTextWidthGDIP(AGraphics, LChipLabel, Font.Name, 8.5, [fsBold])) + 32;
      if LChipW > (LMaxX - FSidebarRect.Left - LPad) then
        LChipW := LMaxX - FSidebarRect.Left - LPad;

      if (LX > FSidebarRect.Left + LPad) and (LX + LChipW > LMaxX) then
      begin
        LX := FSidebarRect.Left + LPad;
        LY := LY + LChipH + LChipGap;
      end;

      FTagChipRects[I].Rect := Rect(LX, LY, LX + LChipW, LY + LChipH);
      FTagChipRects[I].TagIndex := I;
      FTagChipRects[I].TagId := FTags[I].Id;
      LX := LX + LChipW + LChipGap;
    end;

    if FTags.Count > 0 then
      FSearchSectionTop := LY + LChipH + 18
    else
      FSearchSectionTop := FTagSectionTop + 24;

    FSearchBoxRect := Rect(
      FSidebarRect.Left + LPad,
      FSearchSectionTop + 24,
      FSidebarRect.Right - LPad,
      FSearchSectionTop + 56
    );
    FSearchClearRect := Rect(
      FSearchBoxRect.Right - 22,
      FSearchBoxRect.Top + 4,
      FSearchBoxRect.Right - 2,
      FSearchBoxRect.Bottom - 4
    );
    FSidebarListRect := Rect(
      FSidebarRect.Left + 10,
      FSearchBoxRect.Bottom + 10,
      FSidebarRect.Right - 10,
      FSidebarRect.Bottom - 10
    );
  end
  else
  begin
    FNewEventBtnRect := Rect(0, 0, 0, 0);
    FTagResetRect := Rect(0, 0, 0, 0);
    SetLength(FTagChipRects, 0);
    FSearchBoxRect := Rect(0, 0, 0, 0);
    FSearchClearRect := Rect(0, 0, 0, 0);
    FSidebarListRect := Rect(0, 0, 0, 0);
  end;

  // Toolbar layout
  if FShowToolbar then
  begin
    FToolbarRect := Rect(LMainLeft, 1, ClientWidth - 1, TOOLBAR_HEIGHT);
    LMainTop := TOOLBAR_HEIGHT;

    FTodayBtnRect := Rect(LMainLeft + 16, 13, LMainLeft + 76, 45);
    FPrevBtnRect := Rect(FTodayBtnRect.Right + 10, 13, FTodayBtnRect.Right + 42, 45);
    FNextBtnRect := Rect(FPrevBtnRect.Right + 4, 13, FPrevBtnRect.Right + 36, 45);

    LToolbarRight := FToolbarRect.Right - 16;
    LTabW := 66;
    LTabY := 13;
    LTabX := LToolbarRight - (LTabW * 4) - 8;
    for LMode := Low(TFluiCalendarViewMode) to High(TFluiCalendarViewMode) do
    begin
      FViewTabRects[LMode] := Rect(
        LTabX + 4 + (Ord(LMode) * LTabW),
        LTabY + 4,
        LTabX + 4 + ((Ord(LMode) + 1) * LTabW),
        LTabY + 28
      );
    end;
  end
  else
  begin
    FToolbarRect := Rect(0, 0, 0, 0);
    FTodayBtnRect := Rect(0, 0, 0, 0);
    FPrevBtnRect := Rect(0, 0, 0, 0);
    FNextBtnRect := Rect(0, 0, 0, 0);
    for LMode := Low(TFluiCalendarViewMode) to High(TFluiCalendarViewMode) do
      FViewTabRects[LMode] := Rect(0, 0, 0, 0);
    LMainTop := 1;
  end;

  FMainAreaRect := Rect(LMainLeft, LMainTop, ClientWidth - 1, ClientHeight - 1);
  UpdateSearchEditBounds;
end;

procedure TFluiCalendar.DrawOrganizerAvatar(AGraphics: TGPGraphics; CX, CY, ADiam: Single;
  AColor: TColor; const AInitials: string);
var
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
  LRect: TGPRectF;
begin
  LRect := MakeRect(CX - ADiam * 0.5, CY - ADiam * 0.5, ADiam, ADiam);
  LBrush := TGPSolidBrush.Create(ColorToGDIP(AColor));
  try
    AGraphics.FillEllipse(LBrush, LRect);
  finally
    LBrush.Free;
  end;

  LPen := TGPPen.Create(ColorToGDIP(clWhite, 220), 1.2);
  try
    AGraphics.DrawEllipse(LPen, LRect);
  finally
    LPen.Free;
  end;

  DrawTextGDIP(AGraphics, AInitials, LRect, Font.Name, Max(6.5, ADiam * 0.34),
    [fsBold], clWhite, 255, StringAlignmentCenter, StringAlignmentCenter, True);
end;

procedure TFluiCalendar.PaintScrollbar(AGraphics: TGPGraphics; const AViewport: TRect;
  AScrollY, AMaxScrollY: Integer);
var
  LTrackH, LThumbH, LThumbY: Single;
  LThumbRect: TGPRectF;
  LPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
begin
  if (AMaxScrollY <= 0) or (AViewport.Height <= 24) then
    Exit;

  LTrackH := AViewport.Height - 8;
  LThumbH := Max(28.0, LTrackH * (AViewport.Height / (AViewport.Height + AMaxScrollY)));
  LThumbY := AViewport.Top + 4 + (LTrackH - LThumbH) * (AScrollY / AMaxScrollY);
  LThumbRect := MakeRect(AViewport.Right - 6.0, LThumbY, 4.0, LThumbH);

  LPath := CreateRoundRectPath(LThumbRect, 2.0);
  try
    LBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_ZINC_400, 140));
    try
      AGraphics.FillPath(LBrush, LPath);
    finally
      LBrush.Free;
    end;
  finally
    LPath.Free;
  end;
end;

procedure TFluiCalendar.PaintSidebar(AGraphics: TGPGraphics);
var
  LBgBrush: TGPSolidBrush;
  LBorderPen: TGPPen;
  LPath: TGPGraphicsPath;
  LBtnColor, LChipBg, LChipBorder, LChipText, LDotColor: TColor;
  LBtnRectF, LRectF, LDotRectF: TGPRectF;
  I, LY, LTotalH: Integer;
  LTag: TFluiCalendarTagItem;
  LCount: Integer;
  LMonthEvents: TArray<TFluiCalendarEventItem>;
  LEv: TFluiCalendarEventItem;
  LEvColor, LEvBg: TColor;
  LCardRect: TRect;
  LTimeStr, LDateBadge: string;
  Y, M, D: Word;
  LState: GraphicsState;
  LPlusPen: TGPPen;
  LSearchIconPen: TGPPen;
  LIsHovered, LIsSelected: Boolean;
begin
  if IsRectEmpty(FSidebarRect) then
  begin
    SetLength(FSidebarEventHits, 0);
    Exit;
  end;

  // Sidebar background
  LBgBrush := TGPSolidBrush.Create(ColorToGDIP(FSidebarColor));
  try
    AGraphics.FillRectangle(LBgBrush, FSidebarRect.Left, FSidebarRect.Top,
      FSidebarRect.Width, FSidebarRect.Height);
  finally
    LBgBrush.Free;
  end;

  // Right divider line
  LBorderPen := TGPPen.Create(ColorToGDIP(FBorderColor), 1.0);
  try
    AGraphics.DrawLine(LBorderPen, FSidebarRect.Right - 0.5, FSidebarRect.Top,
      FSidebarRect.Right - 0.5, FSidebarRect.Bottom);
  finally
    LBorderPen.Free;
  end;

  // 1. Primary "+ Novo Evento" Button
  LBtnColor := FAccentColor;
  if FHoveredButton = BTN_NEW_EVENT then
    LBtnColor := AdjustBrightness(FAccentColor, -18);

  LBtnRectF := MakeRect(FNewEventBtnRect.Left * 1.0, FNewEventBtnRect.Top * 1.0,
    FNewEventBtnRect.Width * 1.0, FNewEventBtnRect.Height * 1.0);
  LPath := CreateRoundRectPath(LBtnRectF, 8.0);
  try
    LBgBrush := TGPSolidBrush.Create(ColorToGDIP(LBtnColor));
    try
      AGraphics.FillPath(LBgBrush, LPath);
    finally
      LBgBrush.Free;
    end;
  finally
    LPath.Free;
  end;

  // Draw crisp "+" icon + label centered
  LPlusPen := TGPPen.Create(ColorToGDIP(clWhite), 1.8);
  try
    LPlusPen.SetStartCap(LineCapRound);
    LPlusPen.SetEndCap(LineCapRound);
    AGraphics.DrawLine(LPlusPen,
      FNewEventBtnRect.Left + (FNewEventBtnRect.Width * 0.5) - 52,
      FNewEventBtnRect.Top + (FNewEventBtnRect.Height * 0.5),
      FNewEventBtnRect.Left + (FNewEventBtnRect.Width * 0.5) - 42,
      FNewEventBtnRect.Top + (FNewEventBtnRect.Height * 0.5));
    AGraphics.DrawLine(LPlusPen,
      FNewEventBtnRect.Left + (FNewEventBtnRect.Width * 0.5) - 47,
      FNewEventBtnRect.Top + (FNewEventBtnRect.Height * 0.5) - 5,
      FNewEventBtnRect.Left + (FNewEventBtnRect.Width * 0.5) - 47,
      FNewEventBtnRect.Top + (FNewEventBtnRect.Height * 0.5) + 5);
  finally
    LPlusPen.Free;
  end;

  LRectF := MakeRect(FNewEventBtnRect.Left + 14.0, FNewEventBtnRect.Top * 1.0,
    FNewEventBtnRect.Width - 14.0, FNewEventBtnRect.Height * 1.0);
  DrawTextGDIP(AGraphics, 'Novo Evento', LRectF, Font.Name, 9.5, [fsBold],
    clWhite, 255, StringAlignmentCenter, StringAlignmentCenter, True);

  // 2. Tag Filter Header
  LRectF := MakeRect(FSidebarRect.Left + 16.0, FTagSectionTop * 1.0,
    FSidebarRect.Width - 80.0, 18.0);
  DrawTextGDIP(AGraphics, 'FILTRAR POR TAGS', LRectF, Font.Name, 7.5, [fsBold],
    FLUI_ZINC_500, 255, StringAlignmentNear, StringAlignmentCenter, True);

  LRectF := MakeRect(FTagResetRect.Left * 1.0, FTagResetRect.Top * 1.0,
    FTagResetRect.Width * 1.0, FTagResetRect.Height * 1.0);
  if HasAnyInactiveTag or (FHoveredButton = BTN_TAG_RESET) then
    DrawTextGDIP(AGraphics, 'Todos', LRectF, Font.Name, 8.0, [fsBold],
      FAccentColor, 255, StringAlignmentFar, StringAlignmentCenter, True)
  else
    DrawTextGDIP(AGraphics, 'Todos', LRectF, Font.Name, 8.0, [],
      FLUI_ZINC_400, 255, StringAlignmentFar, StringAlignmentCenter, True);

  // Tag Filter Chips
  for I := 0 to High(FTagChipRects) do
  begin
    LTag := FTags[FTagChipRects[I].TagIndex];
    LCount := GetTagEventCountInMonth(LTag.Id);
    LRectF := MakeRect(FTagChipRects[I].Rect.Left * 1.0, FTagChipRects[I].Rect.Top * 1.0,
      FTagChipRects[I].Rect.Width * 1.0, FTagChipRects[I].Rect.Height * 1.0);

    if LTag.Active then
    begin
      LChipBg := LTag.BackgroundColor;
      LChipBorder := LTag.Color;
      LChipText := FLUI_ZINC_900;
      LDotColor := LTag.Color;
    end
    else
    begin
      LChipBg := clWhite;
      LChipBorder := FLUI_ZINC_200;
      LChipText := FLUI_ZINC_400;
      LDotColor := FLUI_ZINC_300;
    end;

    if SameText(FHoveredTagId, LTag.Id) then
      LChipBg := AdjustBrightness(LChipBg, -8);

    LPath := CreateRoundRectPath(LRectF, 13.0);
    try
      LBgBrush := TGPSolidBrush.Create(ColorToGDIP(LChipBg));
      try
        AGraphics.FillPath(LBgBrush, LPath);
      finally
        LBgBrush.Free;
      end;

      if LTag.Active then
        LBorderPen := TGPPen.Create(ColorToGDIP(LChipBorder, 130), 1.0)
      else
        LBorderPen := TGPPen.Create(ColorToGDIP(LChipBorder, 255), 1.0);
      try
        AGraphics.DrawPath(LBorderPen, LPath);
      finally
        LBorderPen.Free;
      end;
    finally
      LPath.Free;
    end;

    // Color dot
    LDotRectF := MakeRect(LRectF.X + 8.0, LRectF.Y + (LRectF.Height - 7.0) * 0.5, 7.0, 7.0);
    LBgBrush := TGPSolidBrush.Create(ColorToGDIP(LDotColor));
    try
      AGraphics.FillEllipse(LBgBrush, LDotRectF);
    finally
      LBgBrush.Free;
    end;

    // Name + count
    LRectF := MakeRect(LRectF.X + 18.0, LRectF.Y, LRectF.Width - 24.0, LRectF.Height);
    DrawTextGDIP(AGraphics, Format('%s  %d', [LTag.Name, LCount]), LRectF,
      Font.Name, 8.2, [fsBold], LChipText, 255, StringAlignmentNear, StringAlignmentCenter, True);
  end;

  // Horizontal divider before Month Events section
  LBorderPen := TGPPen.Create(ColorToGDIP(FBorderColor), 1.0);
  try
    AGraphics.DrawLine(LBorderPen, FSidebarRect.Left + 16.0, FSearchSectionTop - 8.0,
      FSidebarRect.Right - 16.0, FSearchSectionTop - 8.0);
  finally
    LBorderPen.Free;
  end;

  // 3. Searchable Month Events Section
  LMonthEvents := GetFilteredMonthEvents;

  LRectF := MakeRect(FSidebarRect.Left + 16.0, FSearchSectionTop * 1.0,
    FSidebarRect.Width - 64.0, 18.0);
  DrawTextGDIP(AGraphics, 'EVENTOS DO MÊS', LRectF, Font.Name, 7.5, [fsBold],
    FLUI_ZINC_500, 255, StringAlignmentNear, StringAlignmentCenter, True);

  // Count badge
  LRectF := MakeRect(FSidebarRect.Right - 44.0, FSearchSectionTop - 1.0, 28.0, 18.0);
  LPath := CreateRoundRectPath(LRectF, 9.0);
  try
    LBgBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_ZINC_200));
    try
      AGraphics.FillPath(LBgBrush, LPath);
    finally
      LBgBrush.Free;
    end;
  finally
    LPath.Free;
  end;
  DrawTextGDIP(AGraphics, IntToStr(Length(LMonthEvents)), LRectF, Font.Name, 7.5,
    [fsBold], FLUI_ZINC_700, 255, StringAlignmentCenter, StringAlignmentCenter, True);

  // Search box container
  LRectF := MakeRect(FSearchBoxRect.Left * 1.0, FSearchBoxRect.Top * 1.0,
    FSearchBoxRect.Width * 1.0, FSearchBoxRect.Height * 1.0);
  LPath := CreateRoundRectPath(LRectF, 8.0);
  try
    LBgBrush := TGPSolidBrush.Create(ColorToGDIP(clWhite));
    try
      AGraphics.FillPath(LBgBrush, LPath);
    finally
      LBgBrush.Free;
    end;

    if Assigned(FSearchEdit) and FSearchEdit.Focused then
      LBorderPen := TGPPen.Create(ColorToGDIP(FAccentColor), 1.4)
    else
      LBorderPen := TGPPen.Create(ColorToGDIP(FBorderColor), 1.0);
    try
      AGraphics.DrawPath(LBorderPen, LPath);
    finally
      LBorderPen.Free;
    end;
  finally
    LPath.Free;
  end;

  // Magnifying glass icon inside search box
  LSearchIconPen := TGPPen.Create(ColorToGDIP(FLUI_ZINC_400), 1.5);
  try
    LSearchIconPen.SetStartCap(LineCapRound);
    LSearchIconPen.SetEndCap(LineCapRound);
    AGraphics.DrawEllipse(LSearchIconPen, FSearchBoxRect.Left + 9.0,
      FSearchBoxRect.Top + 10.0, 9.0, 9.0);
    AGraphics.DrawLine(LSearchIconPen, FSearchBoxRect.Left + 17.0,
      FSearchBoxRect.Top + 18.0, FSearchBoxRect.Left + 20.5,
      FSearchBoxRect.Top + 21.5);
  finally
    LSearchIconPen.Free;
  end;

  // Design-time placeholder preview
  if (csDesigning in ComponentState) then
  begin
    LRectF := MakeRect(FSearchBoxRect.Left + 28.0, FSearchBoxRect.Top * 1.0,
      FSearchBoxRect.Width - 34.0, FSearchBoxRect.Height * 1.0);
    DrawTextGDIP(AGraphics, 'Buscar eventos...', LRectF, Font.Name, 8.5, [],
      FLUI_ZINC_400, 255, StringAlignmentNear, StringAlignmentCenter, True);
  end;

  // Search clear "x" button
  if FSearchText <> '' then
  begin
    LRectF := MakeRect(FSearchClearRect.Left * 1.0, FSearchClearRect.Top * 1.0,
      FSearchClearRect.Width * 1.0, FSearchClearRect.Height * 1.0);
    if FHoveredButton = BTN_SEARCH_CLR then
      DrawTextGDIP(AGraphics, '×', LRectF, Font.Name, 11.0, [fsBold],
        FLUI_ZINC_900, 255, StringAlignmentCenter, StringAlignmentCenter, True)
    else
      DrawTextGDIP(AGraphics, '×', LRectF, Font.Name, 11.0, [fsBold],
        FLUI_ZINC_400, 255, StringAlignmentCenter, StringAlignmentCenter, True);
  end;

  // Scrollable Month Events List
  LTotalH := Length(LMonthEvents) * (SIDEBAR_ITEM_H + 6);
  FSidebarMaxScrollY := Max(0, LTotalH - FSidebarListRect.Height);
  FSidebarScrollY := EnsureRange(FSidebarScrollY, 0, FSidebarMaxScrollY);

  SetLength(FSidebarEventHits, 0);

  LState := AGraphics.Save;
  try
    AGraphics.SetClip(MakeRect(FSidebarListRect.Left * 1.0, FSidebarListRect.Top * 1.0,
      FSidebarListRect.Width * 1.0, FSidebarListRect.Height * 1.0));

    if Length(LMonthEvents) = 0 then
    begin
      LRectF := MakeRect(FSidebarListRect.Left + 8.0, FSidebarListRect.Top + 20.0,
        FSidebarListRect.Width - 16.0, 48.0);
      DrawTextGDIP(AGraphics, 'Nenhum evento encontrado neste mês.', LRectF,
        Font.Name, 8.5, [], FLUI_ZINC_400, 255, StringAlignmentCenter,
        StringAlignmentCenter, False);
    end
    else
    begin
      SetLength(FSidebarEventHits, Length(LMonthEvents));
      LY := FSidebarListRect.Top - FSidebarScrollY;

      for I := 0 to High(LMonthEvents) do
      begin
        LEv := LMonthEvents[I];
        LCardRect := Rect(
          FSidebarListRect.Left + 4,
          LY,
          FSidebarListRect.Right - 10,
          LY + SIDEBAR_ITEM_H
        );
        FSidebarEventHits[I].Rect := LCardRect;
        FSidebarEventHits[I].Event := LEv;
        FSidebarEventHits[I].IsSidebar := True;

        if (LCardRect.Bottom >= FSidebarListRect.Top) and (LCardRect.Top <= FSidebarListRect.Bottom) then
        begin
          GetEventColors(LEv, LEvColor, LEvBg);
          LIsHovered := (FHoveredEvent = LEv);
          LIsSelected := (FSelectedEvent = LEv);

          LRectF := MakeRect(LCardRect.Left * 1.0, LCardRect.Top * 1.0,
            LCardRect.Width * 1.0, LCardRect.Height * 1.0);
          LPath := CreateRoundRectPath(LRectF, 8.0);
          try
            if LIsSelected then
              LBgBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_BLUE_50))
            else if LIsHovered then
              LBgBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_ZINC_100))
            else
              LBgBrush := TGPSolidBrush.Create(ColorToGDIP(clWhite));
            try
              AGraphics.FillPath(LBgBrush, LPath);
            finally
              LBgBrush.Free;
            end;

            if LIsSelected then
              LBorderPen := TGPPen.Create(ColorToGDIP(FAccentColor, 180), 1.2)
            else
              LBorderPen := TGPPen.Create(ColorToGDIP(FBorderColor), 1.0);
            try
              AGraphics.DrawPath(LBorderPen, LPath);
            finally
              LBorderPen.Free;
            end;
          finally
            LPath.Free;
          end;

          // Left tag dot
          LDotRectF := MakeRect(LCardRect.Left + 10.0, LCardRect.Top + 14.0, 8.0, 8.0);
          LBgBrush := TGPSolidBrush.Create(ColorToGDIP(LEvColor));
          try
            AGraphics.FillEllipse(LBgBrush, LDotRectF);
          finally
            LBgBrush.Free;
          end;

          // Title
          LRectF := MakeRect(LCardRect.Left + 24.0, LCardRect.Top + 8.0,
            LCardRect.Width - 62.0, 20.0);
          DrawTextGDIP(AGraphics, LEv.Title, LRectF, Font.Name, 8.8, [fsBold],
            FLUI_ZINC_900, 255, StringAlignmentNear, StringAlignmentCenter, True);

          // Date & Time subtitle
          DecodeDate(LEv.StartDateTime, Y, M, D);
          LDateBadge := Format('%d %s', [D, GetPTBRMonthShort(M)]);
          if LEv.AllDay then
            LTimeStr := LDateBadge + ' • Dia todo'
          else
            LTimeStr := Format('%s • %s', [LDateBadge, FormatDateTime('hh:nn', LEv.StartDateTime)]);

          LRectF := MakeRect(LCardRect.Left + 24.0, LCardRect.Top + 30.0,
            LCardRect.Width - 62.0, 18.0);
          DrawTextGDIP(AGraphics, LTimeStr, LRectF, Font.Name, 7.8, [],
            FLUI_ZINC_500, 255, StringAlignmentNear, StringAlignmentCenter, True);

          // Circular organizer avatar
          DrawOrganizerAvatar(AGraphics,
            LCardRect.Right - 20.0,
            LCardRect.Top + (LCardRect.Height * 0.5),
            24.0,
            LEv.OrganizerColor,
            LEv.EffectiveInitials);
        end;

        LY := LY + SIDEBAR_ITEM_H + 6;
      end;
    end;
  finally
    AGraphics.Restore(LState);
  end;

  PaintScrollbar(AGraphics, FSidebarListRect, FSidebarScrollY, FSidebarMaxScrollY);
end;

procedure TFluiCalendar.PaintToolbar(AGraphics: TGPGraphics);
const
  TAB_LABELS: array[TFluiCalendarViewMode] of string = (
    'Mês', 'Semana', 'Dia', 'Agenda'
  );
var
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
  LPath: TGPGraphicsPath;
  LRectF, LSegRectF: TGPRectF;
  LMode: TFluiCalendarViewMode;
  LBtnBg: TColor;
  LCX, LCY: Single;
  LTitleLeft, LTitleRight: Integer;
begin
  if IsRectEmpty(FToolbarRect) then
    Exit;

  // Toolbar background
  LBrush := TGPSolidBrush.Create(ColorToGDIP(FBackgroundColor));
  try
    AGraphics.FillRectangle(LBrush, FToolbarRect.Left, FToolbarRect.Top,
      FToolbarRect.Width, FToolbarRect.Height);
  finally
    LBrush.Free;
  end;

  // Bottom border
  LPen := TGPPen.Create(ColorToGDIP(FBorderColor), 1.0);
  try
    AGraphics.DrawLine(LPen, FToolbarRect.Left, FToolbarRect.Bottom - 0.5,
      FToolbarRect.Right, FToolbarRect.Bottom - 0.5);
  finally
    LPen.Free;
  end;

  // "Hoje" button
  if FHoveredButton = BTN_TODAY then
    LBtnBg := FLUI_ZINC_100
  else
    LBtnBg := clWhite;
  LRectF := MakeRect(FTodayBtnRect.Left * 1.0, FTodayBtnRect.Top * 1.0,
    FTodayBtnRect.Width * 1.0, FTodayBtnRect.Height * 1.0);
  LPath := CreateRoundRectPath(LRectF, 7.0);
  try
    LBrush := TGPSolidBrush.Create(ColorToGDIP(LBtnBg));
    try
      AGraphics.FillPath(LBrush, LPath);
    finally
      LBrush.Free;
    end;
    LPen := TGPPen.Create(ColorToGDIP(FBorderColor), 1.0);
    try
      AGraphics.DrawPath(LPen, LPath);
    finally
      LPen.Free;
    end;
  finally
    LPath.Free;
  end;
  DrawTextGDIP(AGraphics, 'Hoje', LRectF, Font.Name, 9.0, [fsBold],
    FLUI_ZINC_900, 255, StringAlignmentCenter, StringAlignmentCenter, True);

  // Prev (<) button
  if FHoveredButton = BTN_PREV then
    LBtnBg := FLUI_ZINC_100
  else
    LBtnBg := clWhite;
  LRectF := MakeRect(FPrevBtnRect.Left * 1.0, FPrevBtnRect.Top * 1.0,
    FPrevBtnRect.Width * 1.0, FPrevBtnRect.Height * 1.0);
  LPath := CreateRoundRectPath(LRectF, 7.0);
  try
    LBrush := TGPSolidBrush.Create(ColorToGDIP(LBtnBg));
    try
      AGraphics.FillPath(LBrush, LPath);
    finally
      LBrush.Free;
    end;
    LPen := TGPPen.Create(ColorToGDIP(FBorderColor), 1.0);
    try
      AGraphics.DrawPath(LPen, LPath);
    finally
      LPen.Free;
    end;
  finally
    LPath.Free;
  end;

  LCX := FPrevBtnRect.Left + FPrevBtnRect.Width * 0.5;
  LCY := FPrevBtnRect.Top + FPrevBtnRect.Height * 0.5;
  LPen := TGPPen.Create(ColorToGDIP(FLUI_ZINC_700), 1.7);
  try
    LPen.SetStartCap(LineCapRound);
    LPen.SetEndCap(LineCapRound);
    AGraphics.DrawLine(LPen, LCX + 2.5, LCY - 4.5, LCX - 2.5, LCY);
    AGraphics.DrawLine(LPen, LCX - 2.5, LCY, LCX + 2.5, LCY + 4.5);
  finally
    LPen.Free;
  end;

  // Next (>) button
  if FHoveredButton = BTN_NEXT then
    LBtnBg := FLUI_ZINC_100
  else
    LBtnBg := clWhite;
  LRectF := MakeRect(FNextBtnRect.Left * 1.0, FNextBtnRect.Top * 1.0,
    FNextBtnRect.Width * 1.0, FNextBtnRect.Height * 1.0);
  LPath := CreateRoundRectPath(LRectF, 7.0);
  try
    LBrush := TGPSolidBrush.Create(ColorToGDIP(LBtnBg));
    try
      AGraphics.FillPath(LBrush, LPath);
    finally
      LBrush.Free;
    end;
    LPen := TGPPen.Create(ColorToGDIP(FBorderColor), 1.0);
    try
      AGraphics.DrawPath(LPen, LPath);
    finally
      LPen.Free;
    end;
  finally
    LPath.Free;
  end;

  LCX := FNextBtnRect.Left + FNextBtnRect.Width * 0.5;
  LCY := FNextBtnRect.Top + FNextBtnRect.Height * 0.5;
  LPen := TGPPen.Create(ColorToGDIP(FLUI_ZINC_700), 1.7);
  try
    LPen.SetStartCap(LineCapRound);
    LPen.SetEndCap(LineCapRound);
    AGraphics.DrawLine(LPen, LCX - 2.5, LCY - 4.5, LCX + 2.5, LCY);
    AGraphics.DrawLine(LPen, LCX + 2.5, LCY, LCX - 2.5, LCY + 4.5);
  finally
    LPen.Free;
  end;

  // Segmented View Switcher container
  LSegRectF := MakeRect(
    FViewTabRects[cvmMonth].Left - 4.0,
    FViewTabRects[cvmMonth].Top - 4.0,
    (FViewTabRects[cvmAgenda].Right - FViewTabRects[cvmMonth].Left) + 8.0,
    (FViewTabRects[cvmMonth].Height) + 8.0
  );
  LPath := CreateRoundRectPath(LSegRectF, 9.0);
  try
    LBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_ZINC_100));
    try
      AGraphics.FillPath(LBrush, LPath);
    finally
      LBrush.Free;
    end;
  finally
    LPath.Free;
  end;

  for LMode := Low(TFluiCalendarViewMode) to High(TFluiCalendarViewMode) do
  begin
    LRectF := MakeRect(FViewTabRects[LMode].Left * 1.0, FViewTabRects[LMode].Top * 1.0,
      FViewTabRects[LMode].Width * 1.0, FViewTabRects[LMode].Height * 1.0);

    if FViewMode = LMode then
    begin
      LPath := CreateRoundRectPath(LRectF, 6.5);
      try
        LBrush := TGPSolidBrush.Create(ColorToGDIP(clWhite));
        try
          AGraphics.FillPath(LBrush, LPath);
        finally
          LBrush.Free;
        end;
        LPen := TGPPen.Create(ColorToGDIP(FLUI_ZINC_200), 1.0);
        try
          AGraphics.DrawPath(LPen, LPath);
        finally
          LPen.Free;
        end;
      finally
        LPath.Free;
      end;

      DrawTextGDIP(AGraphics, TAB_LABELS[LMode], LRectF, Font.Name, 8.8, [fsBold],
        FLUI_ZINC_900, 255, StringAlignmentCenter, StringAlignmentCenter, True);
    end
    else
    begin
      if FHoveredButton = (BTN_TAB_BASE + Ord(LMode)) then
      begin
        LPath := CreateRoundRectPath(LRectF, 6.5);
        try
          LBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_ZINC_200, 110));
          try
            AGraphics.FillPath(LBrush, LPath);
          finally
            LBrush.Free;
          end;
        finally
          LPath.Free;
        end;
      end;

      DrawTextGDIP(AGraphics, TAB_LABELS[LMode], LRectF, Font.Name, 8.8, [],
        FLUI_ZINC_500, 255, StringAlignmentCenter, StringAlignmentCenter, True);
    end;
  end;

  // Month/Year Title
  LTitleLeft := FNextBtnRect.Right + 16;
  LTitleRight := Round(LSegRectF.X) - 12;
  if LTitleRight > LTitleLeft + 40 then
  begin
    LRectF := MakeRect(LTitleLeft * 1.0, FToolbarRect.Top * 1.0,
      (LTitleRight - LTitleLeft) * 1.0, FToolbarRect.Height * 1.0);
    DrawTextGDIP(AGraphics, GetToolbarTitle, LRectF, Font.Name, 13.0, [fsBold],
      FLUI_ZINC_900, 255, StringAlignmentNear, StringAlignmentCenter, True);
  end;
end;

procedure TFluiCalendar.PaintMonthView(AGraphics: TGPGraphics);
var
  LColCount, LRow, LCol, LIdx: Integer;
  Y, M, D: Word;
  LFirstOfMonth, LGridStart, LCellDate: TDateTime;
  LColW, LRowH: Single;
  LCellRect, LPillRect, LMoreRect: TRect;
  LRectF, LBadgeRectF: TGPRectF;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
  LPath: TGPGraphicsPath;
  LDayDow: Word;
  LIsToday, LIsSelected, LIsCurrentMonth, LIsDragTarget: Boolean;
  LDayEvents: TArray<TFluiCalendarEventItem>;
  LMaxVisible, LVisibleCount, LEvIdx, LOverflow: Integer;
  LEv: TFluiCalendarEventItem;
  LEvColor, LEvBg: TColor;
  LPillH, LPillGap, LPillY: Integer;
  LPillText: string;
  LEvHits: TList<TFluiEventHitRect>;
  LMoreHits: TList<TFluiMoreHitRect>;
  LHit: TFluiEventHitRect;
  LMoreHit: TFluiMoreHitRect;
  LAlpha: Byte;
begin
  FMonthHeaderRect := Rect(FMainAreaRect.Left, FMainAreaRect.Top,
    FMainAreaRect.Right, FMainAreaRect.Top + MONTH_HDR_H);
  FMonthGridRect := Rect(FMainAreaRect.Left, FMonthHeaderRect.Bottom,
    FMainAreaRect.Right, FMainAreaRect.Bottom);

  LColCount := GetVisibleColCount;
  if (LColCount <= 0) or (FMonthGridRect.Width <= 0) or (FMonthGridRect.Height <= 0) then
    Exit;

  LColW := FMonthGridRect.Width / LColCount;
  LRowH := FMonthGridRect.Height / 6.0;

  // Header background
  LBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_ZINC_50));
  try
    AGraphics.FillRectangle(LBrush, FMonthHeaderRect.Left, FMonthHeaderRect.Top,
      FMonthHeaderRect.Width, FMonthHeaderRect.Height);
  finally
    LBrush.Free;
  end;

  // Header day labels
  for LCol := 0 to LColCount - 1 do
  begin
    if FShowWeekends then
    begin
      if FFirstDayOfWeek = cfdMonday then
        LDayDow := ((LCol + 1) mod 7) + 1 // Mon=2..Sat=7,Sun=1
      else
        LDayDow := LCol + 1;              // Sun=1..Sat=7
    end
    else
      LDayDow := LCol + 2;                // Mon=2..Fri=6

    LRectF := MakeRect(FMonthHeaderRect.Left + LCol * LColW, FMonthHeaderRect.Top * 1.0,
      LColW, FMonthHeaderRect.Height * 1.0);
    DrawTextGDIP(AGraphics, AnsiUpperCase(GetPTBRWeekdayShort(LDayDow)), LRectF,
      Font.Name, 7.8, [fsBold], FLUI_ZINC_500, 255, StringAlignmentCenter,
      StringAlignmentCenter, True);
  end;

  // Header bottom divider
  LPen := TGPPen.Create(ColorToGDIP(FGridLineColor), 1.0);
  try
    AGraphics.DrawLine(LPen, FMonthHeaderRect.Left, FMonthHeaderRect.Bottom - 0.5,
      FMonthHeaderRect.Right, FMonthHeaderRect.Bottom - 0.5);
  finally
    LPen.Free;
  end;

  DecodeDate(FCurrentDate, Y, M, D);
  LFirstOfMonth := EncodeDate(Y, M, 1);
  LGridStart := GetWeekStartDate(LFirstOfMonth);

  SetLength(FMonthCells, 6 * LColCount);
  LEvHits := TList<TFluiEventHitRect>.Create;
  LMoreHits := TList<TFluiMoreHitRect>.Create;
  try
    LPillH := 20;
    LPillGap := 3;

    for LRow := 0 to 5 do
    begin
      for LCol := 0 to LColCount - 1 do
      begin
        if FShowWeekends then
          LCellDate := LGridStart + (LRow * 7) + LCol
        else
        begin
          // Skip Sunday & Saturday cleanly
          if FFirstDayOfWeek = cfdMonday then
            LCellDate := LGridStart + (LRow * 7) + LCol
          else
            LCellDate := LGridStart + (LRow * 7) + LCol + 1;
        end;

        LCellRect := Rect(
          FMonthGridRect.Left + Round(LCol * LColW),
          FMonthGridRect.Top + Round(LRow * LRowH),
          FMonthGridRect.Left + Round((LCol + 1) * LColW),
          FMonthGridRect.Top + Round((LRow + 1) * LRowH)
        );

        LIdx := LRow * LColCount + LCol;
        FMonthCells[LIdx].Rect := LCellRect;
        FMonthCells[LIdx].Date := LCellDate;
        FMonthCells[LIdx].Col := LCol;
        FMonthCells[LIdx].Row := LRow;

        LIsCurrentMonth := (MonthOf(LCellDate) = M) and (YearOf(LCellDate) = Y);
        FMonthCells[LIdx].IsCurrentMonth := LIsCurrentMonth;
        LIsToday := SameDate(LCellDate, Date);
        LIsSelected := SameDate(LCellDate, FSelectedDate);
        LIsDragTarget := FDragActive and FDragHasValidTarget and SameDate(LCellDate, FDragTargetDateTime);

        // Cell background fill
        if LIsDragTarget then
          LBrush := TGPSolidBrush.Create(ColorToGDIP(FAccentColor, 28))
        else if LIsSelected then
          LBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_BLUE_50, 180))
        else if not LIsCurrentMonth then
          LBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_ZINC_50))
        else if SameDate(LCellDate, FHoveredDate) and (not FDragActive) then
          LBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_ZINC_50, 160))
        else
          LBrush := TGPSolidBrush.Create(ColorToGDIP(FBackgroundColor));
        try
          AGraphics.FillRectangle(LBrush, LCellRect.Left, LCellRect.Top,
            LCellRect.Width, LCellRect.Height);
        finally
          LBrush.Free;
        end;

        // Grid lines
        LPen := TGPPen.Create(ColorToGDIP(FGridLineColor), 1.0);
        try
          if LCol < LColCount - 1 then
            AGraphics.DrawLine(LPen, LCellRect.Right - 0.5, LCellRect.Top,
              LCellRect.Right - 0.5, LCellRect.Bottom);
          if LRow < 5 then
            AGraphics.DrawLine(LPen, LCellRect.Left, LCellRect.Bottom - 0.5,
              LCellRect.Right, LCellRect.Bottom - 0.5);
        finally
          LPen.Free;
        end;

        // Selected or Drag Target border inset
        if LIsDragTarget then
        begin
          LPen := TGPPen.Create(ColorToGDIP(FAccentColor, 220), 2.0);
          try
            LPen.SetDashStyle(DashStyleDash);
            AGraphics.DrawRectangle(LPen, LCellRect.Left + 1.5, LCellRect.Top + 1.5,
              LCellRect.Width - 3.0, LCellRect.Height - 3.0);
          finally
            LPen.Free;
          end;
        end
        else if LIsSelected then
        begin
          LPen := TGPPen.Create(ColorToGDIP(FAccentColor, 170), 1.5);
          try
            AGraphics.DrawRectangle(LPen, LCellRect.Left + 1.0, LCellRect.Top + 1.0,
              LCellRect.Width - 2.5, LCellRect.Height - 2.5);
          finally
            LPen.Free;
          end;
        end;

        // Day number badge
        LBadgeRectF := MakeRect(LCellRect.Left + 6.0, LCellRect.Top + 5.0, 24.0, 22.0);
        if LIsToday then
        begin
          LPath := CreateRoundRectPath(LBadgeRectF, 11.0);
          try
            LBrush := TGPSolidBrush.Create(ColorToGDIP(FTodayColor));
            try
              AGraphics.FillPath(LBrush, LPath);
            finally
              LBrush.Free;
            end;
          finally
            LPath.Free;
          end;
          DrawTextGDIP(AGraphics, IntToStr(DayOf(LCellDate)), LBadgeRectF,
            Font.Name, 8.5, [fsBold], clWhite, 255, StringAlignmentCenter,
            StringAlignmentCenter, True);
        end
        else if LIsCurrentMonth then
          DrawTextGDIP(AGraphics, IntToStr(DayOf(LCellDate)), LBadgeRectF,
            Font.Name, 8.5, [fsBold], FLUI_ZINC_900, 255, StringAlignmentCenter,
            StringAlignmentCenter, True)
        else
          DrawTextGDIP(AGraphics, IntToStr(DayOf(LCellDate)), LBadgeRectF,
            Font.Name, 8.5, [], FLUI_ZINC_400, 255, StringAlignmentCenter,
            StringAlignmentCenter, True);

        // Events inside cell
        LDayEvents := GetFilteredEventsForDate(LCellDate);
        if Length(LDayEvents) > 0 then
        begin
          LPillY := LCellRect.Top + 30;
          LMaxVisible := Max(1, (LCellRect.Bottom - LPillY - 4) div (LPillH + LPillGap));

          if Length(LDayEvents) > LMaxVisible then
          begin
            LVisibleCount := Max(0, LMaxVisible - 1);
            LOverflow := Length(LDayEvents) - LVisibleCount;
          end
          else
          begin
            LVisibleCount := Length(LDayEvents);
            LOverflow := 0;
          end;

          for LEvIdx := 0 to LVisibleCount - 1 do
          begin
            LEv := LDayEvents[LEvIdx];
            GetEventColors(LEv, LEvColor, LEvBg);
            LPillRect := Rect(
              LCellRect.Left + 5,
              LPillY,
              LCellRect.Right - 5,
              LPillY + LPillH
            );

            LHit.Rect := LPillRect;
            LHit.Event := LEv;
            LHit.IsSidebar := False;
            LEvHits.Add(LHit);

            if FDragActive and (FPendingDragEvent = LEv) then
              LAlpha := 95
            else
              LAlpha := 255;

            LRectF := MakeRect(LPillRect.Left * 1.0, LPillRect.Top * 1.0,
              LPillRect.Width * 1.0, LPillRect.Height * 1.0);
            LPath := CreateRoundRectPath(LRectF, 5.0);
            try
              if FHoveredEvent = LEv then
                LBrush := TGPSolidBrush.Create(ColorToGDIP(AdjustBrightness(LEvBg, -10), LAlpha))
              else
                LBrush := TGPSolidBrush.Create(ColorToGDIP(LEvBg, LAlpha));
              try
                AGraphics.FillPath(LBrush, LPath);
              finally
                LBrush.Free;
              end;

              if FSelectedEvent = LEv then
              begin
                LPen := TGPPen.Create(ColorToGDIP(LEvColor, LAlpha), 1.2);
                try
                  AGraphics.DrawPath(LPen, LPath);
                finally
                  LPen.Free;
                end;
              end;
            finally
              LPath.Free;
            end;

            // Left color accent bar inside pill
            LRectF := MakeRect(LPillRect.Left + 3.0, LPillRect.Top + 3.0, 3.0, LPillRect.Height - 6.0);
            LPath := CreateRoundRectPath(LRectF, 1.5);
            try
              LBrush := TGPSolidBrush.Create(ColorToGDIP(LEvColor, LAlpha));
              try
                AGraphics.FillPath(LBrush, LPath);
              finally
                LBrush.Free;
              end;
            finally
              LPath.Free;
            end;

            if LEv.AllDay then
              LPillText := LEv.Title
            else
              LPillText := Format('%s %s', [FormatDateTime('hh:nn', LEv.StartDateTime), LEv.Title]);

            LRectF := MakeRect(LPillRect.Left + 9.0, LPillRect.Top * 1.0,
              LPillRect.Width - 12.0, LPillRect.Height * 1.0);
            DrawTextGDIP(AGraphics, LPillText, LRectF, Font.Name, 7.6, [fsBold],
              FLUI_ZINC_900, LAlpha, StringAlignmentNear, StringAlignmentCenter, True);

            LPillY := LPillY + LPillH + LPillGap;
          end;

          // "+N mais" overflow badge
          if LOverflow > 0 then
          begin
            LMoreRect := Rect(
              LCellRect.Left + 5,
              LPillY,
              LCellRect.Right - 5,
              Min(LCellRect.Bottom - 3, LPillY + 18)
            );
            LMoreHit.Rect := LMoreRect;
            LMoreHit.Date := LCellDate;
            LMoreHit.OverflowCount := LOverflow;
            LMoreHits.Add(LMoreHit);

            LRectF := MakeRect(LMoreRect.Left * 1.0, LMoreRect.Top * 1.0,
              LMoreRect.Width * 1.0, LMoreRect.Height * 1.0);
            LPath := CreateRoundRectPath(LRectF, 4.0);
            try
              LBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_ZINC_100));
              try
                AGraphics.FillPath(LBrush, LPath);
              finally
                LBrush.Free;
              end;
            finally
              LPath.Free;
            end;

            DrawTextGDIP(AGraphics, Format('+%d mais', [LOverflow]), LRectF,
              Font.Name, 7.5, [fsBold], FAccentColor, 255,
              StringAlignmentCenter, StringAlignmentCenter, True);
          end;
        end;
      end;
    end;

    FMonthEventHits := LEvHits.ToArray;
    FMonthMoreHits := LMoreHits.ToArray;
  finally
    LMoreHits.Free;
    LEvHits.Free;
  end;
end;

procedure TFluiCalendar.PaintWeekOrDayView(AGraphics: TGPGraphics; AIsDay: Boolean);
var
  LColCount, LCol, LHour, LTotalHours, LTotalGridH: Integer;
  LWeekStart, LColDate: TDateTime;
  LColW: Single;
  LBrush: TGPSolidBrush;
  LPen, LDashPen: TGPPen;
  LPath: TGPGraphicsPath;
  LRectF, LNumRectF: TGPRectF;
  LHasAllDay: Boolean;
  LAllDayH: Integer;
  I, J, K: Integer;
  LDayEvents: TArray<TFluiCalendarEventItem>;
  LEv: TFluiCalendarEventItem;
  LEvColor, LEvBg: TColor;
  LState: GraphicsState;
  LY, LTopY, LBotY: Single;
  LStartMin, LEndMin, LGridStartMin, LGridEndMin: Integer;
  LColItems: TList<TFluiTimeLayoutItem>;
  LItem: TFluiTimeLayoutItem;
  LEndTimes: TList<Integer>;
  LPlaced: Boolean;
  LCardRect: TRect;
  LSubW, LSubLeft: Single;
  LEvHits: TList<TFluiEventHitRect>;
  LHit: TFluiEventHitRect;
  LNowTime: TDateTime;
  LNowMin: Integer;
  LNowY: Single;
  LTag: TFluiCalendarTagItem;
  LTimeRange: string;
  LAlpha: Byte;
  LAllDaySlotY: Integer;
  LPillW: Single;
begin
  if AIsDay then
  begin
    FTimeHourHeight := 68;
    LColCount := 1;
    SetLength(FTimeColDates, 1);
    FTimeColDates[0] := Trunc(FSelectedDate);
  end
  else
  begin
    FTimeHourHeight := 56;
    LColCount := GetVisibleColCount;
    LWeekStart := GetWeekStartDate(FCurrentDate);
    SetLength(FTimeColDates, LColCount);
    for LCol := 0 to LColCount - 1 do
    begin
      if FShowWeekends then
        FTimeColDates[LCol] := LWeekStart + LCol
      else
      begin
        if FFirstDayOfWeek = cfdMonday then
          FTimeColDates[LCol] := LWeekStart + LCol
        else
          FTimeColDates[LCol] := LWeekStart + LCol + 1;
      end;
    end;
  end;

  // Check if any all-day events exist in visible columns
  LHasAllDay := False;
  for LCol := 0 to LColCount - 1 do
  begin
    LDayEvents := GetFilteredEventsForDate(FTimeColDates[LCol]);
    for I := 0 to High(LDayEvents) do
      if LDayEvents[I].AllDay then
      begin
        LHasAllDay := True;
        Break;
      end;
    if LHasAllDay then
      Break;
  end;

  if LHasAllDay then
    LAllDayH := 30
  else
    LAllDayH := 0;

  FTimeHeaderRect := Rect(FMainAreaRect.Left, FMainAreaRect.Top,
    FMainAreaRect.Right, FMainAreaRect.Top + TIME_HDR_H);
  FTimeAllDayRect := Rect(FMainAreaRect.Left, FTimeHeaderRect.Bottom,
    FMainAreaRect.Right, FTimeHeaderRect.Bottom + LAllDayH);
  FTimeGridRect := Rect(FMainAreaRect.Left + TIME_GUTTER_W, FTimeAllDayRect.Bottom,
    FMainAreaRect.Right, FMainAreaRect.Bottom);

  if (FTimeGridRect.Width <= 20) or (FTimeGridRect.Height <= 20) then
    Exit;

  LColW := (FTimeGridRect.Width - 8) / LColCount;
  SetLength(FTimeColRects, LColCount);
  for LCol := 0 to LColCount - 1 do
  begin
    FTimeColRects[LCol] := Rect(
      FTimeGridRect.Left + Round(LCol * LColW),
      FTimeGridRect.Top,
      FTimeGridRect.Left + Round((LCol + 1) * LColW),
      FTimeGridRect.Bottom
    );
  end;

  // Header background
  LBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_ZINC_50));
  try
    AGraphics.FillRectangle(LBrush, FTimeHeaderRect.Left, FTimeHeaderRect.Top,
      FTimeHeaderRect.Width, FTimeHeaderRect.Height);
  finally
    LBrush.Free;
  end;

  // Column headers
  for LCol := 0 to LColCount - 1 do
  begin
    LColDate := FTimeColDates[LCol];
    LRectF := MakeRect(FTimeColRects[LCol].Left * 1.0, FTimeHeaderRect.Top + 4.0,
      FTimeColRects[LCol].Width * 1.0, 18.0);
    if AIsDay then
      DrawTextGDIP(AGraphics, AnsiUpperCase(GetPTBRWeekdayFull(DayOfWeek(LColDate))), LRectF,
        Font.Name, 8.2, [fsBold], FLUI_ZINC_500, 255, StringAlignmentCenter, StringAlignmentCenter, True)
    else
      DrawTextGDIP(AGraphics, AnsiUpperCase(GetPTBRWeekdayShort(DayOfWeek(LColDate))), LRectF,
        Font.Name, 7.8, [fsBold], FLUI_ZINC_500, 255, StringAlignmentCenter, StringAlignmentCenter, True);

    LNumRectF := MakeRect(
      FTimeColRects[LCol].Left + (FTimeColRects[LCol].Width - 28.0) * 0.5,
      FTimeHeaderRect.Top + 23.0,
      28.0, 26.0
    );
    if SameDate(LColDate, Date) then
    begin
      LPath := CreateRoundRectPath(LNumRectF, 13.0);
      try
        LBrush := TGPSolidBrush.Create(ColorToGDIP(FTodayColor));
        try
          AGraphics.FillPath(LBrush, LPath);
        finally
          LBrush.Free;
        end;
      finally
        LPath.Free;
      end;
      DrawTextGDIP(AGraphics, IntToStr(DayOf(LColDate)), LNumRectF, Font.Name, 10.0,
        [fsBold], clWhite, 255, StringAlignmentCenter, StringAlignmentCenter, True);
    end
    else
      DrawTextGDIP(AGraphics, IntToStr(DayOf(LColDate)), LNumRectF, Font.Name, 10.5,
        [fsBold], FLUI_ZINC_900, 255, StringAlignmentCenter, StringAlignmentCenter, True);
  end;

  // Header bottom border
  LPen := TGPPen.Create(ColorToGDIP(FGridLineColor), 1.0);
  try
    AGraphics.DrawLine(LPen, FTimeHeaderRect.Left, FTimeHeaderRect.Bottom - 0.5,
      FTimeHeaderRect.Right, FTimeHeaderRect.Bottom - 0.5);
  finally
    LPen.Free;
  end;

  LEvHits := TList<TFluiEventHitRect>.Create;
  try
    // All-day strip
    if LHasAllDay then
    begin
      LBrush := TGPSolidBrush.Create(ColorToGDIP(clWhite));
      try
        AGraphics.FillRectangle(LBrush, FTimeAllDayRect.Left, FTimeAllDayRect.Top,
          FTimeAllDayRect.Width, FTimeAllDayRect.Height);
      finally
        LBrush.Free;
      end;

      LRectF := MakeRect(FTimeAllDayRect.Left + 4.0, FTimeAllDayRect.Top * 1.0,
        TIME_GUTTER_W - 8.0, FTimeAllDayRect.Height * 1.0);
      DrawTextGDIP(AGraphics, 'Dia todo', LRectF, Font.Name, 7.3, [fsBold],
        FLUI_ZINC_400, 255, StringAlignmentFar, StringAlignmentCenter, True);

      for LCol := 0 to LColCount - 1 do
      begin
        LDayEvents := GetFilteredEventsForDate(FTimeColDates[LCol]);
        LAllDaySlotY := FTimeAllDayRect.Top + 4;
        for I := 0 to High(LDayEvents) do
        begin
          LEv := LDayEvents[I];
          if not LEv.AllDay then
            Continue;
          GetEventColors(LEv, LEvColor, LEvBg);
          LPillW := FTimeColRects[LCol].Width - 8.0;
          LCardRect := Rect(FTimeColRects[LCol].Left + 4, LAllDaySlotY,
            FTimeColRects[LCol].Left + 4 + Round(LPillW), LAllDaySlotY + 21);

          LHit.Rect := LCardRect;
          LHit.Event := LEv;
          LHit.IsSidebar := False;
          LEvHits.Add(LHit);

          LRectF := MakeRect(LCardRect.Left * 1.0, LCardRect.Top * 1.0,
            LCardRect.Width * 1.0, LCardRect.Height * 1.0);
          LPath := CreateRoundRectPath(LRectF, 5.0);
          try
            LBrush := TGPSolidBrush.Create(ColorToGDIP(LEvBg));
            try
              AGraphics.FillPath(LBrush, LPath);
            finally
              LBrush.Free;
            end;
            LPen := TGPPen.Create(ColorToGDIP(LEvColor, 160), 1.0);
            try
              AGraphics.DrawPath(LPen, LPath);
            finally
              LPen.Free;
            end;
          finally
            LPath.Free;
          end;

          LRectF := MakeRect(LCardRect.Left + 7.0, LCardRect.Top * 1.0,
            LCardRect.Width - 10.0, LCardRect.Height * 1.0);
          DrawTextGDIP(AGraphics, LEv.Title, LRectF, Font.Name, 7.8, [fsBold],
            FLUI_ZINC_900, 255, StringAlignmentNear, StringAlignmentCenter, True);
          Break;
        end;
      end;

      LPen := TGPPen.Create(ColorToGDIP(FGridLineColor), 1.0);
      try
        AGraphics.DrawLine(LPen, FTimeAllDayRect.Left, FTimeAllDayRect.Bottom - 0.5,
          FTimeAllDayRect.Right, FTimeAllDayRect.Bottom - 0.5);
      finally
        LPen.Free;
      end;
    end;

    // Scroll calculation
    LTotalHours := Max(1, FEndHour - FStartHour + 1);
    LTotalGridH := LTotalHours * FTimeHourHeight;
    FTimeMaxScrollY := Max(0, LTotalGridH - FTimeGridRect.Height);
    FTimeScrollY := EnsureRange(FTimeScrollY, 0, FTimeMaxScrollY);

    // Clip to hourly viewport (including left gutter)
    LState := AGraphics.Save;
    try
      AGraphics.SetClip(MakeRect(FMainAreaRect.Left * 1.0, FTimeGridRect.Top * 1.0,
        FMainAreaRect.Width * 1.0, FTimeGridRect.Height * 1.0));

      // Background
      LBrush := TGPSolidBrush.Create(ColorToGDIP(FBackgroundColor));
      try
        AGraphics.FillRectangle(LBrush, FMainAreaRect.Left, FTimeGridRect.Top,
          FMainAreaRect.Width, FTimeGridRect.Height);
      finally
        LBrush.Free;
      end;

      // Subtle Today column tint in Week view
      if not AIsDay then
      begin
        for LCol := 0 to LColCount - 1 do
          if SameDate(FTimeColDates[LCol], Date) then
          begin
            LBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_BLUE_50, 90));
            try
              AGraphics.FillRectangle(LBrush, FTimeColRects[LCol].Left, FTimeGridRect.Top,
                FTimeColRects[LCol].Width, FTimeGridRect.Height);
            finally
              LBrush.Free;
            end;
          end;
      end;

      // Hour & Half-hour lines + Gutter labels
      LPen := TGPPen.Create(ColorToGDIP(FGridLineColor), 1.0);
      LDashPen := TGPPen.Create(ColorToGDIP(FLUI_ZINC_100), 1.0);
      try
        LDashPen.SetDashStyle(DashStyleDot);
        for LHour := FStartHour to FEndHour do
        begin
          LY := FTimeGridRect.Top + ((LHour - FStartHour) * FTimeHourHeight) - FTimeScrollY;
          if (LY >= FTimeGridRect.Top - FTimeHourHeight) and (LY <= FTimeGridRect.Bottom + 20) then
          begin
            LRectF := MakeRect(FMainAreaRect.Left + 4.0, LY - 8.0, TIME_GUTTER_W - 12.0, 16.0);
            DrawTextGDIP(AGraphics, Format('%.2d:00', [LHour]), LRectF, Font.Name, 7.8,
              [], FLUI_ZINC_400, 255, StringAlignmentFar, StringAlignmentCenter, True);

            AGraphics.DrawLine(LPen, FTimeGridRect.Left, LY, FTimeGridRect.Right - 8, LY);
            AGraphics.DrawLine(LDashPen, FTimeGridRect.Left, LY + FTimeHourHeight * 0.5,
              FTimeGridRect.Right - 8, LY + FTimeHourHeight * 0.5);
          end;
        end;

        // Vertical column lines
        for LCol := 0 to LColCount - 1 do
          AGraphics.DrawLine(LPen, FTimeColRects[LCol].Left - 0.5, FTimeGridRect.Top,
            FTimeColRects[LCol].Left - 0.5, FTimeGridRect.Bottom);
      finally
        LDashPen.Free;
        LPen.Free;
      end;

      // Drag drop slot highlight
      if FDragActive and FDragHasValidTarget and (not IsRectEmpty(FDragTargetRect)) then
      begin
        LRectF := MakeRect(FDragTargetRect.Left + 2.0, FDragTargetRect.Top + 1.0,
          FDragTargetRect.Width - 4.0, FDragTargetRect.Height - 2.0);
        LPath := CreateRoundRectPath(LRectF, 6.0);
        try
          LBrush := TGPSolidBrush.Create(ColorToGDIP(FAccentColor, 34));
          try
            AGraphics.FillPath(LBrush, LPath);
          finally
            LBrush.Free;
          end;
          LPen := TGPPen.Create(ColorToGDIP(FAccentColor, 200), 1.6);
          try
            LPen.SetDashStyle(DashStyleDash);
            AGraphics.DrawPath(LPen, LPath);
          finally
            LPen.Free;
          end;
        finally
          LPath.Free;
        end;
      end;

      // Positioned Event Cards per column with overlap layout
      LGridStartMin := FStartHour * 60;
      LGridEndMin := (FEndHour + 1) * 60;

      LColItems := TList<TFluiTimeLayoutItem>.Create;
      LEndTimes := TList<Integer>.Create;
      try
        for LCol := 0 to LColCount - 1 do
        begin
          LColItems.Clear;
          LEndTimes.Clear;
          LDayEvents := GetFilteredEventsForDate(FTimeColDates[LCol]);

          for I := 0 to High(LDayEvents) do
          begin
            LEv := LDayEvents[I];
            if LEv.AllDay then
              Continue;

            LStartMin := HourOf(LEv.StartDateTime) * 60 + MinuteOf(LEv.StartDateTime);
            LEndMin := HourOf(LEv.EndDateTime) * 60 + MinuteOf(LEv.EndDateTime);
            if LEndMin <= LStartMin then
              LEndMin := LStartMin + 45;
            if (LEndMin <= LGridStartMin) or (LStartMin >= LGridEndMin) then
              Continue;

            LStartMin := Max(LStartMin, LGridStartMin);
            LEndMin := Min(LEndMin, LGridEndMin);

            LPlaced := False;
            LItem.Event := LEv;
            LItem.ColIndex := LCol;
            LItem.StartMin := LStartMin;
            LItem.EndMin := LEndMin;
            LItem.SubCol := 0;
            LItem.SubColCount := 1;

            for J := 0 to LEndTimes.Count - 1 do
            begin
              if LStartMin >= LEndTimes[J] then
              begin
                LItem.SubCol := J;
                LEndTimes[J] := LEndMin;
                LPlaced := True;
                Break;
              end;
            end;
            if not LPlaced then
            begin
              LItem.SubCol := LEndTimes.Count;
              LEndTimes.Add(LEndMin);
            end;
            LColItems.Add(LItem);
          end;

          // Compute SubColCount per overlapping cluster
          for I := 0 to LColItems.Count - 1 do
          begin
            LItem := LColItems[I];
            K := LItem.SubCol + 1;
            for J := 0 to LColItems.Count - 1 do
            begin
              if (LColItems[J].StartMin < LItem.EndMin) and
                 (LColItems[J].EndMin > LItem.StartMin) then
                K := Max(K, LColItems[J].SubCol + 1);
            end;
            LItem.SubColCount := Max(1, K);
            LColItems[I] := LItem;
          end;

          // Render cards
          for I := 0 to LColItems.Count - 1 do
          begin
            LItem := LColItems[I];
            LEv := LItem.Event;
            GetEventColors(LEv, LEvColor, LEvBg);

            LTopY := FTimeGridRect.Top + ((LItem.StartMin - LGridStartMin) / 60.0) * FTimeHourHeight - FTimeScrollY;
            LBotY := FTimeGridRect.Top + ((LItem.EndMin - LGridStartMin) / 60.0) * FTimeHourHeight - FTimeScrollY;
            if LBotY - LTopY < 26 then
              LBotY := LTopY + 26;

            LSubW := (FTimeColRects[LCol].Width - 8) / LItem.SubColCount;
            LSubLeft := FTimeColRects[LCol].Left + 4 + (LItem.SubCol * LSubW);
            LCardRect := Rect(Round(LSubLeft), Round(LTopY) + 1,
              Round(LSubLeft + LSubW - 3), Round(LBotY) - 1);

            LHit.Rect := LCardRect;
            LHit.Event := LEv;
            LHit.IsSidebar := False;
            LEvHits.Add(LHit);

            if FDragActive and (FPendingDragEvent = LEv) then
              LAlpha := 90
            else
              LAlpha := 245;

            LRectF := MakeRect(LCardRect.Left * 1.0, LCardRect.Top * 1.0,
              LCardRect.Width * 1.0, LCardRect.Height * 1.0);
            LPath := CreateRoundRectPath(LRectF, 7.0);
            try
              if FHoveredEvent = LEv then
                LBrush := TGPSolidBrush.Create(ColorToGDIP(AdjustBrightness(LEvBg, -10), LAlpha))
              else
                LBrush := TGPSolidBrush.Create(ColorToGDIP(LEvBg, LAlpha));
              try
                AGraphics.FillPath(LBrush, LPath);
              finally
                LBrush.Free;
              end;

              LPen := TGPPen.Create(ColorToGDIP(LEvColor, IfThen(FSelectedEvent = LEv, 240, 110)),
                IfThen(FSelectedEvent = LEv, 1.5, 1.0));
              try
                AGraphics.DrawPath(LPen, LPath);
              finally
                LPen.Free;
              end;
            finally
              LPath.Free;
            end;

            // Left solid accent bar
            LRectF := MakeRect(LCardRect.Left + 3.0, LCardRect.Top + 4.0, 3.5,
              Max(8.0, LCardRect.Height - 8.0));
            LPath := CreateRoundRectPath(LRectF, 1.8);
            try
              LBrush := TGPSolidBrush.Create(ColorToGDIP(LEvColor, LAlpha));
              try
                AGraphics.FillPath(LBrush, LPath);
              finally
                LBrush.Free;
              end;
            finally
              LPath.Free;
            end;

            LTimeRange := Format('%s – %s', [
              FormatDateTime('hh:nn', LEv.StartDateTime),
              FormatDateTime('hh:nn', LEv.EndDateTime)
            ]);

            if AIsDay then
            begin
              // Rich Day View Event Card
              LRectF := MakeRect(LCardRect.Left + 12.0, LCardRect.Top + 6.0,
                LCardRect.Width - 130.0, 20.0);
              DrawTextGDIP(AGraphics, LEv.Title, LRectF, Font.Name, 9.5, [fsBold],
                FLUI_ZINC_900, LAlpha, StringAlignmentNear, StringAlignmentCenter, True);

              if LCardRect.Height >= 44 then
              begin
                LRectF := MakeRect(LCardRect.Left + 12.0, LCardRect.Top + 26.0,
                  LCardRect.Width - 130.0, 17.0);
                if LEv.Location <> '' then
                  DrawTextGDIP(AGraphics, LTimeRange + '  •  ' + LEv.Location, LRectF,
                    Font.Name, 8.0, [], FLUI_ZINC_500, LAlpha, StringAlignmentNear,
                    StringAlignmentCenter, True)
                else
                  DrawTextGDIP(AGraphics, LTimeRange, LRectF, Font.Name, 8.0, [],
                    FLUI_ZINC_500, LAlpha, StringAlignmentNear, StringAlignmentCenter, True);
              end;

              if (LCardRect.Height >= 68) and (LEv.Description <> '') then
              begin
                LRectF := MakeRect(LCardRect.Left + 12.0, LCardRect.Top + 45.0,
                  LCardRect.Width - 130.0, LCardRect.Height - 50.0);
                DrawTextGDIP(AGraphics, LEv.Description, LRectF, Font.Name, 8.0, [],
                  FLUI_ZINC_700, LAlpha, StringAlignmentNear, StringAlignmentNear, True);
              end;

              // Tag pill + organizer avatar on right
              LTag := FTags.FindById(LEv.TagId);
              if Assigned(LTag) and (LCardRect.Width > 220) then
              begin
                LRectF := MakeRect(LCardRect.Right - 118.0, LCardRect.Top + 7.0, 74.0, 20.0);
                LPath := CreateRoundRectPath(LRectF, 10.0);
                try
                  LBrush := TGPSolidBrush.Create(ColorToGDIP(clWhite, 210));
                  try
                    AGraphics.FillPath(LBrush, LPath);
                  finally
                    LBrush.Free;
                  end;
                finally
                  LPath.Free;
                end;
                DrawTextGDIP(AGraphics, LTag.Name, LRectF, Font.Name, 7.5, [fsBold],
                  LTag.Color, LAlpha, StringAlignmentCenter, StringAlignmentCenter, True);
              end;

              if LCardRect.Height >= 34 then
                DrawOrganizerAvatar(AGraphics, LCardRect.Right - 22.0, LCardRect.Top + 18.0,
                  24.0, LEv.OrganizerColor, LEv.EffectiveInitials);
            end
            else
            begin
              // Week View compact card
              LRectF := MakeRect(LCardRect.Left + 10.0, LCardRect.Top + 4.0,
                LCardRect.Width - 14.0, 17.0);
              DrawTextGDIP(AGraphics, LEv.Title, LRectF, Font.Name, 8.0, [fsBold],
                FLUI_ZINC_900, LAlpha, StringAlignmentNear, StringAlignmentCenter, True);

              if LCardRect.Height >= 38 then
              begin
                LRectF := MakeRect(LCardRect.Left + 10.0, LCardRect.Top + 21.0,
                  LCardRect.Width - 14.0, 15.0);
                DrawTextGDIP(AGraphics, LTimeRange, LRectF, Font.Name, 7.3, [],
                  FLUI_ZINC_500, LAlpha, StringAlignmentNear, StringAlignmentCenter, True);
              end;
            end;
          end;
        end;
      finally
        LEndTimes.Free;
        LColItems.Free;
      end;

      // Current-time accent line
      LNowTime := Now;
      LNowMin := HourOf(LNowTime) * 60 + MinuteOf(LNowTime);
      if (LNowMin >= LGridStartMin) and (LNowMin <= LGridEndMin) then
      begin
        LNowY := FTimeGridRect.Top + ((LNowMin - LGridStartMin) / 60.0) * FTimeHourHeight - FTimeScrollY;
        for LCol := 0 to LColCount - 1 do
        begin
          if SameDate(FTimeColDates[LCol], Date) then
          begin
            LPen := TGPPen.Create(ColorToGDIP(FLUI_ROSE_600), 1.8);
            try
              AGraphics.DrawLine(LPen, FTimeColRects[LCol].Left, LNowY,
                FTimeColRects[LCol].Right, LNowY);
            finally
              LPen.Free;
            end;
            LBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_ROSE_600));
            try
              AGraphics.FillEllipse(LBrush, FTimeColRects[LCol].Left - 4.0, LNowY - 4.0, 8.0, 8.0);
            finally
              LBrush.Free;
            end;
            Break;
          end;
        end;
      end;
    finally
      AGraphics.Restore(LState);
    end;

    FTimeEventHits := LEvHits.ToArray;
  finally
    LEvHits.Free;
  end;

  PaintScrollbar(AGraphics, FTimeGridRect, FTimeScrollY, FTimeMaxScrollY);
end;

procedure TFluiCalendar.PaintAgendaView(AGraphics: TGPGraphics);
var
  LEvents: TArray<TFluiCalendarEventItem>;
  I, LY, LTotalH: Integer;
  LLastDate, LEvDate: TDateTime;
  LEv: TFluiCalendarEventItem;
  LEvColor, LEvBg: TColor;
  LTag: TFluiCalendarTagItem;
  LCardRect: TRect;
  LRectF: TGPRectF;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
  LPath: TGPGraphicsPath;
  LState: GraphicsState;
  Y, M, D: Word;
  LHeaderStr, LTimeStr, LSubStr: string;
  LEvHits: TList<TFluiEventHitRect>;
  LHit: TFluiEventHitRect;
  LTagW: Single;
begin
  FAgendaListRect := Rect(FMainAreaRect.Left + 16, FMainAreaRect.Top + 12,
    FMainAreaRect.Right - 16, FMainAreaRect.Bottom - 12);

  LBrush := TGPSolidBrush.Create(ColorToGDIP(FBackgroundColor));
  try
    AGraphics.FillRectangle(LBrush, FMainAreaRect.Left, FMainAreaRect.Top,
      FMainAreaRect.Width, FMainAreaRect.Height);
  finally
    LBrush.Free;
  end;

  LEvents := GetFilteredMonthEvents;
  SetLength(FAgendaEventHits, 0);

  if Length(LEvents) = 0 then
  begin
    LRectF := MakeRect(FAgendaListRect.Left * 1.0, FAgendaListRect.Top + 40.0,
      FAgendaListRect.Width * 1.0, 60.0);
    DrawTextGDIP(AGraphics, 'Nenhum evento encontrado para os filtros selecionados neste mês.',
      LRectF, Font.Name, 10.0, [], FLUI_ZINC_400, 255,
      StringAlignmentCenter, StringAlignmentCenter, False);
    FAgendaMaxScrollY := 0;
    FAgendaScrollY := 0;
    Exit;
  end;

  // Compute total height
  LTotalH := 0;
  LLastDate := 0;
  for I := 0 to High(LEvents) do
  begin
    LEvDate := Trunc(LEvents[I].StartDateTime);
    if LEvDate <> LLastDate then
    begin
      if LLastDate <> 0 then
        Inc(LTotalH, 10);
      Inc(LTotalH, AGENDA_HDR_H);
      LLastDate := LEvDate;
    end;
    Inc(LTotalH, AGENDA_CARD_H + 8);
  end;

  FAgendaMaxScrollY := Max(0, LTotalH - FAgendaListRect.Height);
  FAgendaScrollY := EnsureRange(FAgendaScrollY, 0, FAgendaMaxScrollY);

  LEvHits := TList<TFluiEventHitRect>.Create;
  try
    LState := AGraphics.Save;
    try
      AGraphics.SetClip(MakeRect(FAgendaListRect.Left * 1.0, FAgendaListRect.Top * 1.0,
        FAgendaListRect.Width * 1.0, FAgendaListRect.Height * 1.0));

      LY := FAgendaListRect.Top - FAgendaScrollY;
      LLastDate := 0;

      for I := 0 to High(LEvents) do
      begin
        LEv := LEvents[I];
        LEvDate := Trunc(LEv.StartDateTime);

        if LEvDate <> LLastDate then
        begin
          if LLastDate <> 0 then
            Inc(LY, 10);

          if (LY + AGENDA_HDR_H >= FAgendaListRect.Top) and (LY <= FAgendaListRect.Bottom) then
          begin
            DecodeDate(LEvDate, Y, M, D);
            LHeaderStr := Format('%s, %d de %s', [
              GetPTBRWeekdayFull(DayOfWeek(LEvDate)), D, GetPTBRMonthName(M)
            ]);
            LRectF := MakeRect(FAgendaListRect.Left + 4.0, LY * 1.0,
              FAgendaListRect.Width - 90.0, AGENDA_HDR_H * 1.0);
            DrawTextGDIP(AGraphics, LHeaderStr, LRectF, Font.Name, 9.5, [fsBold],
              FLUI_ZINC_700, 255, StringAlignmentNear, StringAlignmentCenter, True);

            if SameDate(LEvDate, Date) then
            begin
              LRectF := MakeRect(FAgendaListRect.Left + 4.0 +
                MeasureTextWidthGDIP(AGraphics, LHeaderStr, Font.Name, 9.5, [fsBold]) + 10.0,
                LY + 6.0, 44.0, 20.0);
              LPath := CreateRoundRectPath(LRectF, 10.0);
              try
                LBrush := TGPSolidBrush.Create(ColorToGDIP(FTodayColor));
                try
                  AGraphics.FillPath(LBrush, LPath);
                finally
                  LBrush.Free;
                end;
              finally
                LPath.Free;
              end;
              DrawTextGDIP(AGraphics, 'Hoje', LRectF, Font.Name, 7.5, [fsBold],
                clWhite, 255, StringAlignmentCenter, StringAlignmentCenter, True);
            end;
          end;

          Inc(LY, AGENDA_HDR_H);
          LLastDate := LEvDate;
        end;

        LCardRect := Rect(
          FAgendaListRect.Left + 4,
          LY,
          FAgendaListRect.Right - 14,
          LY + AGENDA_CARD_H
        );
        LHit.Rect := LCardRect;
        LHit.Event := LEv;
        LHit.IsSidebar := False;
        LEvHits.Add(LHit);

        if (LCardRect.Bottom >= FAgendaListRect.Top) and (LCardRect.Top <= FAgendaListRect.Bottom) then
        begin
          GetEventColors(LEv, LEvColor, LEvBg);
          LRectF := MakeRect(LCardRect.Left * 1.0, LCardRect.Top * 1.0,
            LCardRect.Width * 1.0, LCardRect.Height * 1.0);
          LPath := CreateRoundRectPath(LRectF, 10.0);
          try
            if FHoveredEvent = LEv then
              LBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_ZINC_50))
            else
              LBrush := TGPSolidBrush.Create(ColorToGDIP(clWhite));
            try
              AGraphics.FillPath(LBrush, LPath);
            finally
              LBrush.Free;
            end;

            if FSelectedEvent = LEv then
              LPen := TGPPen.Create(ColorToGDIP(FAccentColor), 1.4)
            else
              LPen := TGPPen.Create(ColorToGDIP(FBorderColor), 1.0);
            try
              AGraphics.DrawPath(LPen, LPath);
            finally
              LPen.Free;
            end;
          finally
            LPath.Free;
          end;

          // Left accent bar
          LRectF := MakeRect(LCardRect.Left + 10.0, LCardRect.Top + 12.0, 4.0, LCardRect.Height - 24.0);
          LPath := CreateRoundRectPath(LRectF, 2.0);
          try
            LBrush := TGPSolidBrush.Create(ColorToGDIP(LEvColor));
            try
              AGraphics.FillPath(LBrush, LPath);
            finally
              LBrush.Free;
            end;
          finally
            LPath.Free;
          end;

          // Time column
          if LEv.AllDay then
            LTimeStr := 'Dia todo'
          else
            LTimeStr := Format('%s – %s', [
              FormatDateTime('hh:nn', LEv.StartDateTime),
              FormatDateTime('hh:nn', LEv.EndDateTime)
            ]);
          LRectF := MakeRect(LCardRect.Left + 22.0, LCardRect.Top * 1.0, 96.0, LCardRect.Height * 1.0);
          DrawTextGDIP(AGraphics, LTimeStr, LRectF, Font.Name, 8.6, [fsBold],
            FLUI_ZINC_500, 255, StringAlignmentNear, StringAlignmentCenter, True);

          // Title & Location/Description
          LRectF := MakeRect(LCardRect.Left + 124.0, LCardRect.Top + 12.0,
            Max(80.0, LCardRect.Width - 330.0), 22.0);
          DrawTextGDIP(AGraphics, LEv.Title, LRectF, Font.Name, 9.6, [fsBold],
            FLUI_ZINC_900, 255, StringAlignmentNear, StringAlignmentCenter, True);

          LSubStr := LEv.Location;
          if (LSubStr <> '') and (LEv.Description <> '') then
            LSubStr := LSubStr + '  •  ' + LEv.Description
          else if LSubStr = '' then
            LSubStr := LEv.Description;
          if LSubStr = '' then
            LSubStr := 'Clique para visualizar ou editar';

          LRectF := MakeRect(LCardRect.Left + 124.0, LCardRect.Top + 36.0,
            Max(80.0, LCardRect.Width - 330.0), 20.0);
          DrawTextGDIP(AGraphics, LSubStr, LRectF, Font.Name, 8.2, [],
            FLUI_ZINC_500, 255, StringAlignmentNear, StringAlignmentCenter, True);

          // Tag chip pill
          LTag := FTags.FindById(LEv.TagId);
          if Assigned(LTag) and (LCardRect.Width > 360) then
          begin
            LTagW := MeasureTextWidthGDIP(AGraphics, LTag.Name, Font.Name, 7.8, [fsBold]) + 24.0;
            LRectF := MakeRect(LCardRect.Right - 146.0 - LTagW, LCardRect.Top + 22.0, LTagW, 24.0);
            LPath := CreateRoundRectPath(LRectF, 12.0);
            try
              LBrush := TGPSolidBrush.Create(ColorToGDIP(LTag.BackgroundColor));
              try
                AGraphics.FillPath(LBrush, LPath);
              finally
                LBrush.Free;
              end;
              LPen := TGPPen.Create(ColorToGDIP(LTag.Color, 120), 1.0);
              try
                AGraphics.DrawPath(LPen, LPath);
              finally
                LPen.Free;
              end;
            finally
              LPath.Free;
            end;
            DrawTextGDIP(AGraphics, LTag.Name, LRectF, Font.Name, 7.8, [fsBold],
              LTag.Color, 255, StringAlignmentCenter, StringAlignmentCenter, True);
          end;

          // Organizer avatar + name
          if LCardRect.Width > 260 then
          begin
            DrawOrganizerAvatar(AGraphics, LCardRect.Right - 118.0,
              LCardRect.Top + LCardRect.Height * 0.5, 28.0,
              LEv.OrganizerColor, LEv.EffectiveInitials);

            LRectF := MakeRect(LCardRect.Right - 98.0, LCardRect.Top * 1.0,
              88.0, LCardRect.Height * 1.0);
            DrawTextGDIP(AGraphics, LEv.OrganizerName, LRectF, Font.Name, 8.2, [],
              FLUI_ZINC_700, 255, StringAlignmentNear, StringAlignmentCenter, True);
          end;
        end;

        Inc(LY, AGENDA_CARD_H + 8);
      end;
    finally
      AGraphics.Restore(LState);
    end;

    FAgendaEventHits := LEvHits.ToArray;
  finally
    LEvHits.Free;
  end;

  PaintScrollbar(AGraphics, FAgendaListRect, FAgendaScrollY, FAgendaMaxScrollY);
end;

procedure TFluiCalendar.PaintDragGhost(AGraphics: TGPGraphics);
var
  LEvColor, LEvBg: TColor;
  LGhostRect, LShadowRect: TGPRectF;
  LPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
  LPreviewText: string;
begin
  if (not FDragActive) or (FPendingDragEvent = nil) then
    Exit;

  GetEventColors(FPendingDragEvent, LEvColor, LEvBg);
  LGhostRect := MakeRect(FDragMousePos.X + 12.0, FDragMousePos.Y - 14.0, 192.0, 32.0);
  LShadowRect := MakeRect(LGhostRect.X + 2.0, LGhostRect.Y + 4.0, LGhostRect.Width, LGhostRect.Height);

  // Drop shadow
  LPath := CreateRoundRectPath(LShadowRect, 8.0);
  try
    LBrush := TGPSolidBrush.Create(MakeColor(42, 0, 0, 0));
    try
      AGraphics.FillPath(LBrush, LPath);
    finally
      LBrush.Free;
    end;
  finally
    LPath.Free;
  end;

  // Ghost pill
  LPath := CreateRoundRectPath(LGhostRect, 8.0);
  try
    LBrush := TGPSolidBrush.Create(ColorToGDIP(LEvBg, 240));
    try
      AGraphics.FillPath(LBrush, LPath);
    finally
      LBrush.Free;
    end;
    LPen := TGPPen.Create(ColorToGDIP(LEvColor), 1.6);
    try
      AGraphics.DrawPath(LPen, LPath);
    finally
      LPen.Free;
    end;
  finally
    LPath.Free;
  end;

  if FDragHasValidTarget then
  begin
    if FViewMode = cvmMonth then
      LPreviewText := Format('%s  (%s)', [FPendingDragEvent.Title, FormatDateTime('dd/mm', FDragTargetDateTime)])
    else
      LPreviewText := Format('%s  (%s)', [FPendingDragEvent.Title, FormatDateTime('dd/mm hh:nn', FDragTargetDateTime)]);
  end
  else
    LPreviewText := FPendingDragEvent.Title;

  LGhostRect := MakeRect(LGhostRect.X + 10.0, LGhostRect.Y, LGhostRect.Width - 16.0, LGhostRect.Height);
  DrawTextGDIP(AGraphics, LPreviewText, LGhostRect, Font.Name, 8.4, [fsBold],
    FLUI_ZINC_900, 255, StringAlignmentNear, StringAlignmentCenter, True);
end;

procedure TFluiCalendar.Paint;
var
  LBuffer: TBitmap;
  LGraphics: TGPGraphics;
  LOuterRect: TGPRectF;
  LClipPath, LBorderPath: TGPGraphicsPath;
  LBgBrush: TGPSolidBrush;
  LBorderPen: TGPPen;
begin
  if (ClientWidth <= 2) or (ClientHeight <= 2) then
    Exit;

  LBuffer := TBitmap.Create;
  try
    LBuffer.PixelFormat := pf32bit;
    LBuffer.SetSize(ClientWidth, ClientHeight);

    LGraphics := TGPGraphics.Create(LBuffer.Canvas.Handle);
    try
      LGraphics.SetSmoothingMode(SmoothingModeAntiAlias);
      LGraphics.SetTextRenderingHint(TextRenderingHintClearTypeGridFit);

      // Fill outer corners with parent background color if available
      if Assigned(Parent) then
        LBgBrush := TGPSolidBrush.Create(ColorToGDIP(TWinControl(Parent).Brush.Color))
      else
        LBgBrush := TGPSolidBrush.Create(ColorToGDIP(clWhite));
      try
        LGraphics.FillRectangle(LBgBrush, 0, 0, ClientWidth, ClientHeight);
      finally
        LBgBrush.Free;
      end;

      ComputeLayout(LGraphics);

      LOuterRect := MakeRect(0.5, 0.5, ClientWidth - 1.0, ClientHeight - 1.0);
      LClipPath := CreateRoundRectPath(LOuterRect, FRounding * 1.0);
      try
        LGraphics.SetClip(LClipPath);

        LBgBrush := TGPSolidBrush.Create(ColorToGDIP(FBackgroundColor));
        try
          LGraphics.FillPath(LBgBrush, LClipPath);
        finally
          LBgBrush.Free;
        end;

        PaintSidebar(LGraphics);
        PaintToolbar(LGraphics);

        case FViewMode of
          cvmMonth:
            PaintMonthView(LGraphics);
          cvmWeek:
            PaintWeekOrDayView(LGraphics, False);
          cvmDay:
            PaintWeekOrDayView(LGraphics, True);
          cvmAgenda:
            PaintAgendaView(LGraphics);
        end;

        PaintDragGhost(LGraphics);
        LGraphics.ResetClip;
      finally
        LClipPath.Free;
      end;

      // Crisp outer rounded border
      LBorderPath := CreateRoundRectPath(LOuterRect, FRounding * 1.0);
      try
        LBorderPen := TGPPen.Create(ColorToGDIP(FBorderColor), 1.0);
        try
          LGraphics.DrawPath(LBorderPen, LBorderPath);
        finally
          LBorderPen.Free;
        end;
      finally
        LBorderPath.Free;
      end;
    finally
      LGraphics.Free;
    end;

    Canvas.Draw(0, 0, LBuffer);
  finally
    LBuffer.Free;
  end;
end;

procedure TFluiCalendar.Resize;
begin
  inherited Resize;
  Invalidate;
end;

function TFluiCalendar.HitTestEvent(X, Y: Integer; out AIsSidebar: Boolean): TFluiCalendarEventItem;
var
  I: Integer;
  LPt: TPoint;
begin
  Result := nil;
  AIsSidebar := False;
  LPt := Point(X, Y);

  if PtInRect(FSidebarListRect, LPt) then
  begin
    for I := High(FSidebarEventHits) downto 0 do
      if PtInRect(FSidebarEventHits[I].Rect, LPt) then
      begin
        AIsSidebar := True;
        Exit(FSidebarEventHits[I].Event);
      end;
  end;

  case FViewMode of
    cvmMonth:
      for I := High(FMonthEventHits) downto 0 do
        if PtInRect(FMonthEventHits[I].Rect, LPt) then
          Exit(FMonthEventHits[I].Event);
    cvmWeek, cvmDay:
      for I := High(FTimeEventHits) downto 0 do
        if PtInRect(FTimeEventHits[I].Rect, LPt) then
          Exit(FTimeEventHits[I].Event);
    cvmAgenda:
      if PtInRect(FAgendaListRect, LPt) then
        for I := High(FAgendaEventHits) downto 0 do
          if PtInRect(FAgendaEventHits[I].Rect, LPt) then
            Exit(FAgendaEventHits[I].Event);
  end;
end;

function TFluiCalendar.HitTestMonthCell(X, Y: Integer; out ADate: TDateTime;
  out ACellRect: TRect): Boolean;
var
  I: Integer;
  LPt: TPoint;
begin
  Result := False;
  ADate := 0;
  ACellRect := Rect(0, 0, 0, 0);
  LPt := Point(X, Y);

  for I := 0 to High(FMonthCells) do
  begin
    if PtInRect(FMonthCells[I].Rect, LPt) then
    begin
      ADate := FMonthCells[I].Date;
      ACellRect := FMonthCells[I].Rect;
      Exit(True);
    end;
  end;
end;

function TFluiCalendar.HitTestTimeSlot(X, Y: Integer; out ADateTime: TDateTime;
  out ASlotRect: TRect): Boolean;
var
  LCol, LMinutesOffset, LSnappedMin, LHour, LMin: Integer;
  LSlotTop: Integer;
  LPt: TPoint;
begin
  Result := False;
  ADateTime := 0;
  ASlotRect := Rect(0, 0, 0, 0);
  LPt := Point(X, Y);

  if not PtInRect(FTimeGridRect, LPt) then
    Exit;

  for LCol := 0 to High(FTimeColRects) do
  begin
    if (X >= FTimeColRects[LCol].Left) and (X <= FTimeColRects[LCol].Right) then
    begin
      LMinutesOffset := Round(((Y - FTimeGridRect.Top + FTimeScrollY) / FTimeHourHeight) * 60.0);
      LSnappedMin := (LMinutesOffset div 30) * 30;
      LSnappedMin := EnsureRange(LSnappedMin, 0, (FEndHour - FStartHour) * 60 + 30);

      LHour := FStartHour + (LSnappedMin div 60);
      LMin := LSnappedMin mod 60;
      ADateTime := Trunc(FTimeColDates[LCol]) + EncodeTime(LHour, LMin, 0, 0);

      LSlotTop := FTimeGridRect.Top + Round((LSnappedMin / 60.0) * FTimeHourHeight) - FTimeScrollY;
      ASlotRect := Rect(FTimeColRects[LCol].Left, LSlotTop,
        FTimeColRects[LCol].Right, LSlotTop + (FTimeHourHeight div 2));
      Exit(True);
    end;
  end;
end;

procedure TFluiCalendar.UpdateDragTarget(X, Y: Integer);
var
  LTargetDate: TDateTime;
  LTargetRect: TRect;
begin
  FDragHasValidTarget := False;
  FDragTargetRect := Rect(0, 0, 0, 0);

  if FViewMode = cvmMonth then
  begin
    if HitTestMonthCell(X, Y, LTargetDate, LTargetRect) then
    begin
      FDragHasValidTarget := True;
      FDragTargetDateTime := LTargetDate;
      FDragTargetRect := LTargetRect;
    end;
  end
  else if (FViewMode = cvmWeek) or (FViewMode = cvmDay) then
  begin
    if HitTestTimeSlot(X, Y, LTargetDate, LTargetRect) then
    begin
      FDragHasValidTarget := True;
      FDragTargetDateTime := LTargetDate;
      FDragTargetRect := LTargetRect;
    end;
  end;
end;

procedure TFluiCalendar.UpdateHoverState(X, Y: Integer);
var
  LNewBtn: Integer;
  LNewTagId: string;
  LNewEvent: TFluiCalendarEventItem;
  LNewDate: TDateTime;
  LCellRect: TRect;
  LIsSidebar: Boolean;
  I: Integer;
  LMode: TFluiCalendarViewMode;
  LPt: TPoint;
  LChanged: Boolean;
begin
  LPt := Point(X, Y);
  LNewBtn := BTN_NONE;
  LNewTagId := '';
  LNewDate := 0;

  if PtInRect(FNewEventBtnRect, LPt) then
    LNewBtn := BTN_NEW_EVENT
  else if PtInRect(FTagResetRect, LPt) then
    LNewBtn := BTN_TAG_RESET
  else if (FSearchText <> '') and PtInRect(FSearchClearRect, LPt) then
    LNewBtn := BTN_SEARCH_CLR
  else if PtInRect(FTodayBtnRect, LPt) then
    LNewBtn := BTN_TODAY
  else if PtInRect(FPrevBtnRect, LPt) then
    LNewBtn := BTN_PREV
  else if PtInRect(FNextBtnRect, LPt) then
    LNewBtn := BTN_NEXT
  else
  begin
    for LMode := Low(TFluiCalendarViewMode) to High(TFluiCalendarViewMode) do
      if PtInRect(FViewTabRects[LMode], LPt) then
      begin
        LNewBtn := BTN_TAB_BASE + Ord(LMode);
        Break;
      end;
  end;

  for I := 0 to High(FTagChipRects) do
    if PtInRect(FTagChipRects[I].Rect, LPt) then
    begin
      LNewTagId := FTagChipRects[I].TagId;
      Break;
    end;

  LNewEvent := HitTestEvent(X, Y, LIsSidebar);

  if (FViewMode = cvmMonth) and (LNewEvent = nil) then
    HitTestMonthCell(X, Y, LNewDate, LCellRect);

  if (LNewBtn <> BTN_NONE) or (LNewTagId <> '') or (LNewEvent <> nil) then
    Cursor := crHandPoint
  else
    Cursor := crDefault;

  LChanged :=
    (LNewBtn <> FHoveredButton) or
    (LNewTagId <> FHoveredTagId) or
    (LNewEvent <> FHoveredEvent) or
    (LNewDate <> FHoveredDate);

  if LChanged then
  begin
    FHoveredButton := LNewBtn;
    FHoveredTagId := LNewTagId;
    FHoveredEvent := LNewEvent;
    FHoveredDate := LNewDate;
    Invalidate;
  end;
end;

procedure TFluiCalendar.CancelDrag;
begin
  if FDragActive or (FPendingDragEvent <> nil) then
  begin
    FDragActive := False;
    FPendingDragEvent := nil;
    FDragHasValidTarget := False;
    FDragTargetRect := Rect(0, 0, 0, 0);
    Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TFluiCalendar.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  LEv: TFluiCalendarEventItem;
  LIsSidebar: Boolean;
begin
  inherited MouseDown(Button, Shift, X, Y);
  FLastClickPos := Point(X, Y);

  if Button <> mbLeft then
    Exit;

  if CanFocus and (not Focused) then
    SetFocus;

  LEv := HitTestEvent(X, Y, LIsSidebar);
  if (LEv <> nil) and (not LIsSidebar) and FAllowDragDrop and
     (FViewMode in [cvmMonth, cvmWeek, cvmDay]) and (not LEv.AllDay) then
  begin
    FPendingDragEvent := LEv;
    FDragOrigin := Point(X, Y);
    FDragMousePos := Point(X, Y);
    FDragActive := False;
  end
  else
  begin
    FPendingDragEvent := nil;
    FDragActive := False;
  end;
end;

procedure TFluiCalendar.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);

  if (FPendingDragEvent <> nil) and (ssLeft in Shift) and FAllowDragDrop then
  begin
    if (not FDragActive) and
       ((Abs(X - FDragOrigin.X) > 6) or (Abs(Y - FDragOrigin.Y) > 6)) then
    begin
      FDragActive := True;
      Cursor := crDrag;
    end;

    if FDragActive then
    begin
      FDragMousePos := Point(X, Y);
      UpdateDragTarget(X, Y);
      Invalidate;
      Exit;
    end;
  end;

  UpdateHoverState(X, Y);
end;

procedure TFluiCalendar.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  LPt: TPoint;
  I: Integer;
  LMode: TFluiCalendarViewMode;
  LEv: TFluiCalendarEventItem;
  LIsSidebar: Boolean;
  LDate: TDateTime;
  LCellRect: TRect;
  LOldStart, LNewStart, LDuration: TDateTime;
  LAllow: Boolean;
begin
  inherited MouseUp(Button, Shift, X, Y);

  if Button <> mbLeft then
    Exit;

  // Complete drag-and-drop move
  if FDragActive and (FPendingDragEvent <> nil) then
  begin
    LEv := FPendingDragEvent;
    if FDragHasValidTarget then
    begin
      LOldStart := LEv.StartDateTime;
      LDuration := LEv.EndDateTime - LEv.StartDateTime;
      if LDuration <= 0 then
        LDuration := EncodeTime(1, 0, 0, 0);

      if FViewMode = cvmMonth then
        LNewStart := Trunc(FDragTargetDateTime) + Frac(LOldStart)
      else
        LNewStart := FDragTargetDateTime;

      if LNewStart <> LOldStart then
      begin
        LAllow := True;
        if Assigned(FOnEventMove) then
          FOnEventMove(Self, LEv, LOldStart, LNewStart, LAllow);
        if LAllow then
        begin
          LEv.StartDateTime := LNewStart;
          LEv.EndDateTime := LNewStart + LDuration;
          FSelectedDate := Trunc(LNewStart);
          FSelectedEvent := LEv;
        end;
      end;
    end;
    CancelDrag;
    Exit;
  end;

  FPendingDragEvent := nil;
  LPt := Point(X, Y);

  // 1. Sidebar "+ Novo Evento"
  if PtInRect(FNewEventBtnRect, LPt) then
  begin
    if FAllowQuickDialog then
      OpenNewEventDialog(Trunc(FSelectedDate) + EncodeTime(9, 0, 0, 0));
    Exit;
  end;

  // 2. Sidebar "Todos" tag reset
  if PtInRect(FTagResetRect, LPt) then
  begin
    SelectAllTags;
    Exit;
  end;

  // 3. Sidebar Search clear "×"
  if (FSearchText <> '') and PtInRect(FSearchClearRect, LPt) then
  begin
    SearchText := '';
    Exit;
  end;

  // 4. Sidebar Tag filter chips
  for I := 0 to High(FTagChipRects) do
  begin
    if PtInRect(FTagChipRects[I].Rect, LPt) then
    begin
      ToggleTag(FTagChipRects[I].TagId);
      Exit;
    end;
  end;

  // 5. Toolbar buttons
  if PtInRect(FTodayBtnRect, LPt) then
  begin
    GoToToday;
    Exit;
  end;
  if PtInRect(FPrevBtnRect, LPt) then
  begin
    NavigatePrev;
    Exit;
  end;
  if PtInRect(FNextBtnRect, LPt) then
  begin
    NavigateNext;
    Exit;
  end;

  for LMode := Low(TFluiCalendarViewMode) to High(TFluiCalendarViewMode) do
  begin
    if PtInRect(FViewTabRects[LMode], LPt) then
    begin
      ViewMode := LMode;
      Exit;
    end;
  end;

  // 6. Month "+N mais" overflow badge
  if FViewMode = cvmMonth then
  begin
    for I := 0 to High(FMonthMoreHits) do
    begin
      if PtInRect(FMonthMoreHits[I].Rect, LPt) then
      begin
        FSelectedDate := FMonthMoreHits[I].Date;
        FCurrentDate := FSelectedDate;
        DoDateSelect(FSelectedDate);
        ViewMode := cvmDay;
        Exit;
      end;
    end;
  end;

  // 7. Event click (Sidebar or Calendar)
  LEv := HitTestEvent(X, Y, LIsSidebar);
  if LEv <> nil then
  begin
    FSelectedEvent := LEv;
    FSelectedDate := Trunc(LEv.StartDateTime);
    if LIsSidebar then
      FCurrentDate := FSelectedDate;
    Invalidate;
    DoEventClick(LEv);

    // Agenda view supports direct click-to-edit
    if (FViewMode = cvmAgenda) and (not LIsSidebar) and FAllowQuickDialog then
      OpenEditEventDialog(LEv);
    Exit;
  end;

  // 8. Month cell click -> select date
  if FViewMode = cvmMonth then
  begin
    if HitTestMonthCell(X, Y, LDate, LCellRect) then
    begin
      FSelectedEvent := nil;
      FSelectedDate := LDate;
      Invalidate;
      DoDateSelect(LDate);
      Exit;
    end;
  end;
end;

procedure TFluiCalendar.DblClick;
var
  LEv: TFluiCalendarEventItem;
  LIsSidebar: Boolean;
  LDate: TDateTime;
  LRect: TRect;
begin
  inherited DblClick;

  LEv := HitTestEvent(FLastClickPos.X, FLastClickPos.Y, LIsSidebar);
  if LEv <> nil then
  begin
    DoEventDblClick(LEv);
    if FAllowQuickDialog then
      OpenEditEventDialog(LEv);
    Exit;
  end;

  if not FAllowQuickDialog then
    Exit;

  if FViewMode = cvmMonth then
  begin
    if HitTestMonthCell(FLastClickPos.X, FLastClickPos.Y, LDate, LRect) then
      OpenNewEventDialog(Trunc(LDate) + EncodeTime(9, 0, 0, 0));
  end
  else if (FViewMode = cvmWeek) or (FViewMode = cvmDay) then
  begin
    if HitTestTimeSlot(FLastClickPos.X, FLastClickPos.Y, LDate, LRect) then
      OpenNewEventDialog(LDate);
  end;
end;

procedure TFluiCalendar.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  if Key = VK_ESCAPE then
    CancelDrag;
end;

function TFluiCalendar.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer;
  MousePos: TPoint): Boolean;
var
  LLocal: TPoint;
  LStep: Integer;
begin
  Result := inherited DoMouseWheel(Shift, WheelDelta, MousePos);
  LLocal := ScreenToClient(MousePos);
  LStep := IfThen(WheelDelta > 0, -48, 48);

  if PtInRect(FSidebarListRect, LLocal) and (FSidebarMaxScrollY > 0) then
  begin
    FSidebarScrollY := EnsureRange(FSidebarScrollY + LStep, 0, FSidebarMaxScrollY);
    Invalidate;
    Exit(True);
  end;

  if (FViewMode in [cvmWeek, cvmDay]) and PtInRect(FMainAreaRect, LLocal) and (FTimeMaxScrollY > 0) then
  begin
    FTimeScrollY := EnsureRange(FTimeScrollY + LStep, 0, FTimeMaxScrollY);
    Invalidate;
    Exit(True);
  end;

  if (FViewMode = cvmAgenda) and PtInRect(FMainAreaRect, LLocal) and (FAgendaMaxScrollY > 0) then
  begin
    FAgendaScrollY := EnsureRange(FAgendaScrollY + LStep, 0, FAgendaMaxScrollY);
    Invalidate;
    Exit(True);
  end;
end;

procedure TFluiCalendar.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  if not FDragActive then
  begin
    if (FHoveredButton <> BTN_NONE) or (FHoveredTagId <> '') or
       (FHoveredEvent <> nil) or (FHoveredDate <> 0) then
    begin
      FHoveredButton := BTN_NONE;
      FHoveredTagId := '';
      FHoveredEvent := nil;
      FHoveredDate := 0;
      Cursor := crDefault;
      Invalidate;
    end;
  end;
end;

procedure TFluiCalendar.CMFontChanged(var Message: TMessage);
begin
  inherited;
  if Assigned(FSearchEdit) then
    FSearchEdit.Font.Name := Font.Name;
  Invalidate;
end;

procedure TFluiCalendar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TFluiCalendar.WMGetDlgCode(var Message: TWMGetDlgCode);
begin
  inherited;
  Message.Result := Message.Result or DLGC_WANTARROWS;
end;

{ Public helper methods }

function TFluiCalendar.AddTag(const AId, AName: string;
  AColor, ABackgroundColor: TColor; AActive: Boolean): TFluiCalendarTagItem;
begin
  Result := FTags.FindById(AId);
  if Result = nil then
    Result := FTags.Add;
  Result.Id := AId;
  Result.Name := AName;
  Result.Color := AColor;
  Result.BackgroundColor := ABackgroundColor;
  Result.Active := AActive;
  Invalidate;
end;

function TFluiCalendar.AddEvent(const ATitle, ATagId: string;
  AStartDateTime, AEndDateTime: TDateTime;
  const AOrganizerName, AOrganizerInitials: string;
  AOrganizerColor: TColor;
  const ALocation, ADescription: string;
  AAllDay: Boolean): TFluiCalendarEventItem;
begin
  Result := FEvents.Add;
  Result.Id := GenerateEventId;
  Result.Title := ATitle;
  Result.TagId := ATagId;
  Result.StartDateTime := AStartDateTime;
  if AEndDateTime <= AStartDateTime then
    Result.EndDateTime := AStartDateTime + EncodeTime(1, 0, 0, 0)
  else
    Result.EndDateTime := AEndDateTime;
  Result.OrganizerName := AOrganizerName;
  if Trim(AOrganizerInitials) <> '' then
    Result.OrganizerInitials := AOrganizerInitials
  else
    Result.OrganizerInitials := ComputeInitials(AOrganizerName);
  Result.OrganizerColor := AOrganizerColor;
  Result.Location := ALocation;
  Result.Description := ADescription;
  Result.AllDay := AAllDay;
  Invalidate;
end;

function TFluiCalendar.RemoveEvent(AEvent: TFluiCalendarEventItem): Boolean;
begin
  Result := False;
  if (AEvent = nil) or (AEvent.Collection <> FEvents) then
    Exit;
  if FSelectedEvent = AEvent then
    FSelectedEvent := nil;
  if FHoveredEvent = AEvent then
    FHoveredEvent := nil;
  if FPendingDragEvent = AEvent then
    CancelDrag;
  FEvents.Delete(AEvent.Index);
  Invalidate;
  Result := True;
end;

function TFluiCalendar.RemoveEventById(const AId: string): Boolean;
var
  LEv: TFluiCalendarEventItem;
begin
  LEv := FEvents.FindById(AId);
  Result := RemoveEvent(LEv);
end;

function TFluiCalendar.FindTagById(const AId: string): TFluiCalendarTagItem;
begin
  Result := FTags.FindById(AId);
end;

procedure TFluiCalendar.ClearEvents;
begin
  FSelectedEvent := nil;
  FHoveredEvent := nil;
  CancelDrag;
  FEvents.Clear;
  FSidebarScrollY := 0;
  FAgendaScrollY := 0;
  Invalidate;
end;

procedure TFluiCalendar.LoadSampleData;
var
  LBase, LMonthStart: TDateTime;
  Y, M, D: Word;
  function DayInMonth(ADay: Integer): TDateTime;
  var
    LMaxD: Word;
  begin
    LMaxD := DaysInAMonth(Y, M);
    Result := EncodeDate(Y, M, EnsureRange(ADay, 1, LMaxD));
  end;
begin
  FTags.BeginUpdate;
  FEvents.BeginUpdate;
  try
    FTags.Clear;
    FEvents.Clear;
    FSelectedEvent := nil;
    FHoveredEvent := nil;

    // 5 Shadcn/Tailwind PT-BR Tags
    AddTag('trabalho', 'Trabalho', FLUI_BLUE_600, FLUI_BLUE_50, True);
    AddTag('reuniao', 'Reunião', FLUI_VIOLET_600, FLUI_VIOLET_50, True);
    AddTag('design', 'Design', FLUI_EMERALD, FLUI_EMERALD_50, True);
    AddTag('pessoal', 'Pessoal', FLUI_AMBER_600, FLUI_AMBER_50, True);
    AddTag('urgente', 'Urgente', FLUI_ROSE_600, FLUI_ROSE_50, True);

    LBase := Date;
    DecodeDate(LBase, Y, M, D);
    LMonthStart := EncodeDate(Y, M, 1);

    // Events on Today (multiple events to showcase +N mais in Month & overlap in Week/Day)
    AddEvent('Daily Standup — Equipe FLUI', 'reuniao',
      LBase + EncodeTime(9, 0, 0, 0), LBase + EncodeTime(9, 30, 0, 0),
      'Marina Silva', 'MS', FLUI_VIOLET_600, 'Sala Google Meet',
      'Alinhamento diário de tarefas da sprint e bloqueios técnicos.');

    AddEvent('Revisão de Design System VCL', 'design',
      LBase + EncodeTime(10, 30, 0, 0), LBase + EncodeTime(12, 0, 0, 0),
      'Lucas Ferreira', 'LF', FLUI_EMERALD, 'Figma + Estúdio 02',
      'Validação de tokens de cor, tipografia Google Sans e micro-interações.');

    AddEvent('Entrega do Release v1.4', 'urgente',
      LBase + EncodeTime(14, 0, 0, 0), LBase + EncodeTime(15, 30, 0, 0),
      'João Ricardo', 'JR', FLUI_ROSE_600, 'Pipeline CI/CD',
      'Publicação final dos pacotes Delphi e validação de build sem warnings.');

    AddEvent('Mentoria de Arquitetura Delphi', 'trabalho',
      LBase + EncodeTime(16, 30, 0, 0), LBase + EncodeTime(17, 30, 0, 0),
      'Ana Costa', 'AC', FLUI_BLUE_600, 'Auditório Virtual',
      'Boas práticas de renderização GDI+ e gerenciamento de memória VCL.');

    // Adjacent days in current week
    AddEvent('Planejamento Sprint Q4', 'reuniao',
      (LBase - 1) + EncodeTime(9, 30, 0, 0), (LBase - 1) + EncodeTime(11, 0, 0, 0),
      'Carlos Eduardo', 'CE', FLUI_VIOLET_600, 'Sala de Conferência A',
      'Definição de metas, backlog priorizado e estimativa de entregas.');

    AddEvent('Consulta Médica de Rotina', 'pessoal',
      (LBase - 1) + EncodeTime(15, 0, 0, 0), (LBase - 1) + EncodeTime(16, 0, 0, 0),
      'João Ricardo', 'JR', FLUI_AMBER_600, 'Clínica Paulista',
      'Check-up anual preventivo.');

    AddEvent('Workshop de Prototipagem', 'design',
      (LBase + 1) + EncodeTime(10, 0, 0, 0), (LBase + 1) + EncodeTime(12, 0, 0, 0),
      'Beatriz Rocha', 'BR', FLUI_EMERALD, 'Laboratório UX',
      'Criação de novos componentes de calendário e agenda responsiva.');

    AddEvent('Auditoria de Performance GDI+', 'trabalho',
      (LBase + 1) + EncodeTime(14, 30, 0, 0), (LBase + 1) + EncodeTime(16, 0, 0, 0),
      'Rafael Mendes', 'RM', FLUI_BLUE_600, 'Remoto',
      'Profiling de FPS, double buffering e alocação de brushes.');

    AddEvent('Prazo Crítico: Homologação Cliente', 'urgente',
      (LBase + 2) + EncodeTime(11, 0, 0, 0), (LBase + 2) + EncodeTime(12, 30, 0, 0),
      'Marina Silva', 'MS', FLUI_ROSE_600, 'Escritório Central',
      'Apresentação executiva e assinatura do termo de aceite.');

    // Spread across the month
    AddEvent('Conferência Delphi Brasil', 'trabalho',
      DayInMonth(4), DayInMonth(4),
      'João Ricardo', 'JR', FLUI_BLUE_600, 'Centro de Convenções SP',
      'Evento anual da comunidade Delphi com palestras técnicas.', True);

    AddEvent('Alinhamento com Produto', 'reuniao',
      DayInMonth(7) + EncodeTime(10, 0, 0, 0), DayInMonth(7) + EncodeTime(11, 0, 0, 0),
      'Ana Costa', 'AC', FLUI_VIOLET_600, 'Microsoft Teams',
      'Roadmap de componentes FLUI para o próximo trimestre.');

    AddEvent('Refinamento de Componentes UI', 'design',
      DayInMonth(11) + EncodeTime(13, 30, 0, 0), DayInMonth(11) + EncodeTime(15, 0, 0, 0),
      'Lucas Ferreira', 'LF', FLUI_EMERALD, 'Figma',
      'Revisão de acessibilidade, contraste WCAG e espaçamentos.');

    AddEvent('Treino Funcional & Corrida', 'pessoal',
      DayInMonth(14) + EncodeTime(7, 30, 0, 0), DayInMonth(14) + EncodeTime(8, 30, 0, 0),
      'João Ricardo', 'JR', FLUI_AMBER_600, 'Parque Ibirapuera',
      'Treino matinal de 8km.');

    AddEvent('Fechamento de Documentação Técnica', 'trabalho',
      DayInMonth(22) + EncodeTime(10, 0, 0, 0), DayInMonth(22) + EncodeTime(11, 30, 0, 0),
      'Rafael Mendes', 'RM', FLUI_BLUE_600, 'GitHub Wiki',
      'Atualização de exemplos em código, changelogs e guias de instalação.');

    AddEvent('Jantar de Confraternização', 'pessoal',
      DayInMonth(26) + EncodeTime(19, 0, 0, 0), DayInMonth(26) + EncodeTime(20, 0, 0, 0),
      'Beatriz Rocha', 'BR', FLUI_AMBER_600, 'Restaurante Bela Vista',
      'Celebração das metas atingidas pela equipe de engenharia.');

    if MonthOf(LMonthStart) = MonthOf(LBase) then
    begin
      FCurrentDate := LBase;
      FSelectedDate := LBase;
    end;
  finally
    FEvents.EndUpdate;
    FTags.EndUpdate;
  end;
  Invalidate;
end;

procedure TFluiCalendar.GoToToday;
begin
  FCurrentDate := Date;
  FSelectedDate := Date;
  FSidebarScrollY := 0;
  FAgendaScrollY := 0;
  Invalidate;
  DoDateSelect(FSelectedDate);
end;

procedure TFluiCalendar.NavigatePrev;
begin
  case FViewMode of
    cvmMonth, cvmAgenda:
      FCurrentDate := IncMonth(FCurrentDate, -1);
    cvmWeek:
      FCurrentDate := IncWeek(FCurrentDate, -1);
    cvmDay:
      begin
        FSelectedDate := FSelectedDate - 1;
        FCurrentDate := FSelectedDate;
        DoDateSelect(FSelectedDate);
      end;
  end;
  FSidebarScrollY := 0;
  FAgendaScrollY := 0;
  Invalidate;
end;

procedure TFluiCalendar.NavigateNext;
begin
  case FViewMode of
    cvmMonth, cvmAgenda:
      FCurrentDate := IncMonth(FCurrentDate, 1);
    cvmWeek:
      FCurrentDate := IncWeek(FCurrentDate, 1);
    cvmDay:
      begin
        FSelectedDate := FSelectedDate + 1;
        FCurrentDate := FSelectedDate;
        DoDateSelect(FSelectedDate);
      end;
  end;
  FSidebarScrollY := 0;
  FAgendaScrollY := 0;
  Invalidate;
end;

procedure TFluiCalendar.SelectAllTags;
var
  I: Integer;
begin
  FTags.BeginUpdate;
  try
    for I := 0 to FTags.Count - 1 do
      FTags[I].Active := True;
  finally
    FTags.EndUpdate;
  end;
  Invalidate;
  DoTagFilterChange(nil);
end;

procedure TFluiCalendar.ToggleTag(const ATagId: string);
var
  LTag: TFluiCalendarTagItem;
begin
  LTag := FTags.FindById(ATagId);
  if LTag = nil then
    Exit;
  LTag.Active := not LTag.Active;
  Invalidate;
  DoTagFilterChange(LTag);
end;

function TFluiCalendar.OpenNewEventDialog(ADefaultDateTime: TDateTime): Boolean;
var
  LTitle, LTagId, LOrgName, LOrgInit, LLocation, LDesc: string;
  LOrgColor: TColor;
  LStart, LEnd: TDateTime;
  LAllDay: Boolean;
  LRes: TFluiCalendarDialogResult;
  LNewEvent: TFluiCalendarEventItem;
begin
  Result := False;
  if csDesigning in ComponentState then
    Exit;

  LTitle := '';
  if FTags.Count > 0 then
    LTagId := FTags[0].Id
  else
    LTagId := '';
  LOrgName := 'João Ricardo';
  LOrgInit := 'JR';
  LOrgColor := FAccentColor;
  LLocation := '';
  LDesc := '';
  if ADefaultDateTime <= 0 then
    LStart := Trunc(FSelectedDate) + EncodeTime(9, 0, 0, 0)
  else
    LStart := ADefaultDateTime;
  LEnd := LStart + EncodeTime(1, 0, 0, 0);
  LAllDay := False;

  LRes := ShowFluiCalendarEventDialog(Self, FTags, nil, True, FAccentColor, Font.Name,
    LTitle, LTagId, LOrgName, LOrgInit, LLocation, LDesc, LOrgColor, LStart, LEnd, LAllDay);

  if LRes = cdrSave then
  begin
    LNewEvent := AddEvent(LTitle, LTagId, LStart, LEnd, LOrgName, LOrgInit,
      LOrgColor, LLocation, LDesc, LAllDay);
    FSelectedEvent := LNewEvent;
    FSelectedDate := Trunc(LNewEvent.StartDateTime);
    FCurrentDate := FSelectedDate;
    Invalidate;
    DoEventAdd(LNewEvent);
    Result := True;
  end;
end;

function TFluiCalendar.OpenEditEventDialog(AEvent: TFluiCalendarEventItem): Boolean;
var
  LTitle, LTagId, LOrgName, LOrgInit, LLocation, LDesc: string;
  LOrgColor: TColor;
  LStart, LEnd: TDateTime;
  LAllDay: Boolean;
  LRes: TFluiCalendarDialogResult;
begin
  Result := False;
  if (AEvent = nil) or (csDesigning in ComponentState) then
    Exit;

  LTitle := AEvent.Title;
  LTagId := AEvent.TagId;
  LOrgName := AEvent.OrganizerName;
  LOrgInit := AEvent.OrganizerInitials;
  LOrgColor := AEvent.OrganizerColor;
  LLocation := AEvent.Location;
  LDesc := AEvent.Description;
  LStart := AEvent.StartDateTime;
  LEnd := AEvent.EndDateTime;
  LAllDay := AEvent.AllDay;

  LRes := ShowFluiCalendarEventDialog(Self, FTags, AEvent, False, FAccentColor, Font.Name,
    LTitle, LTagId, LOrgName, LOrgInit, LLocation, LDesc, LOrgColor, LStart, LEnd, LAllDay);

  if LRes = cdrSave then
  begin
    AEvent.Title := LTitle;
    AEvent.TagId := LTagId;
    AEvent.OrganizerName := LOrgName;
    AEvent.OrganizerInitials := LOrgInit;
    AEvent.OrganizerColor := LOrgColor;
    AEvent.Location := LLocation;
    AEvent.Description := LDesc;
    AEvent.StartDateTime := LStart;
    AEvent.EndDateTime := LEnd;
    AEvent.AllDay := LAllDay;
    Invalidate;
    DoEventEdit(AEvent);
    Result := True;
  end
  else if LRes = cdrDelete then
  begin
    DoEventDelete(AEvent);
    RemoveEvent(AEvent);
    Result := True;
  end;
end;

{ Event dispatchers }

procedure TFluiCalendar.DoDateSelect(ADate: TDateTime);
begin
  if Assigned(FOnDateSelect) then
    FOnDateSelect(Self, ADate);
end;

procedure TFluiCalendar.DoViewModeChange(AViewMode: TFluiCalendarViewMode);
begin
  if Assigned(FOnViewModeChange) then
    FOnViewModeChange(Self, AViewMode);
end;

procedure TFluiCalendar.DoEventClick(AEvent: TFluiCalendarEventItem);
begin
  if Assigned(FOnEventClick) then
    FOnEventClick(Self, AEvent);
end;

procedure TFluiCalendar.DoEventDblClick(AEvent: TFluiCalendarEventItem);
begin
  if Assigned(FOnEventDblClick) then
    FOnEventDblClick(Self, AEvent);
end;

procedure TFluiCalendar.DoEventAdd(AEvent: TFluiCalendarEventItem);
begin
  if Assigned(FOnEventAdd) then
    FOnEventAdd(Self, AEvent);
end;

procedure TFluiCalendar.DoEventEdit(AEvent: TFluiCalendarEventItem);
begin
  if Assigned(FOnEventEdit) then
    FOnEventEdit(Self, AEvent);
end;

procedure TFluiCalendar.DoEventDelete(AEvent: TFluiCalendarEventItem);
begin
  if Assigned(FOnEventDelete) then
    FOnEventDelete(Self, AEvent);
end;

procedure TFluiCalendar.DoTagFilterChange(ATag: TFluiCalendarTagItem);
begin
  if Assigned(FOnTagFilterChange) then
    FOnTagFilterChange(Self, ATag);
end;

{ Property setters }

procedure TFluiCalendar.SetTags(const Value: TFluiCalendarTags);
begin
  FTags.Assign(Value);
end;

procedure TFluiCalendar.SetEvents(const Value: TFluiCalendarEvents);
begin
  FEvents.Assign(Value);
end;

procedure TFluiCalendar.SetViewMode(const Value: TFluiCalendarViewMode);
begin
  if FViewMode <> Value then
  begin
    FViewMode := Value;
    CancelDrag;
    FTimeScrollY := 0;
    FAgendaScrollY := 0;
    Invalidate;
    DoViewModeChange(FViewMode);
  end;
end;

procedure TFluiCalendar.SetFirstDayOfWeek(const Value: TFluiCalendarFirstDay);
begin
  if FFirstDayOfWeek <> Value then
  begin
    FFirstDayOfWeek := Value;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetCurrentDate(const Value: TDateTime);
begin
  if Trunc(FCurrentDate) <> Trunc(Value) then
  begin
    FCurrentDate := Trunc(Value);
    FSidebarScrollY := 0;
    FAgendaScrollY := 0;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetSelectedDate(const Value: TDateTime);
begin
  if Trunc(FSelectedDate) <> Trunc(Value) then
  begin
    FSelectedDate := Trunc(Value);
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetShowSidebar(const Value: Boolean);
begin
  if FShowSidebar <> Value then
  begin
    FShowSidebar := Value;
    if Assigned(FSearchEdit) then
      FSearchEdit.Visible := FShowSidebar;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetSidebarWidth(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := EnsureRange(Value, 160, 420);
  if FSidebarWidth <> LClamped then
  begin
    FSidebarWidth := LClamped;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetShowToolbar(const Value: Boolean);
begin
  if FShowToolbar <> Value then
  begin
    FShowToolbar := Value;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetShowWeekends(const Value: Boolean);
begin
  if FShowWeekends <> Value then
  begin
    FShowWeekends := Value;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetAllowDragDrop(const Value: Boolean);
begin
  if FAllowDragDrop <> Value then
  begin
    FAllowDragDrop := Value;
    if not FAllowDragDrop then
      CancelDrag;
  end;
end;

procedure TFluiCalendar.SetAllowQuickDialog(const Value: Boolean);
begin
  FAllowQuickDialog := Value;
end;

procedure TFluiCalendar.SetRounding(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := EnsureRange(Value, 0, 32);
  if FRounding <> LClamped then
  begin
    FRounding := LClamped;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetAccentColor(const Value: TColor);
begin
  if FAccentColor <> Value then
  begin
    FAccentColor := Value;
    FTodayColor := Value;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetBackgroundColor(const Value: TColor);
begin
  if FBackgroundColor <> Value then
  begin
    FBackgroundColor := Value;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetSidebarColor(const Value: TColor);
begin
  if FSidebarColor <> Value then
  begin
    FSidebarColor := Value;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetBorderColor(const Value: TColor);
begin
  if FBorderColor <> Value then
  begin
    FBorderColor := Value;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetTodayColor(const Value: TColor);
begin
  if FTodayColor <> Value then
  begin
    FTodayColor := Value;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetGridLineColor(const Value: TColor);
begin
  if FGridLineColor <> Value then
  begin
    FGridLineColor := Value;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetStartHour(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := EnsureRange(Value, 0, 22);
  if (FStartHour <> LClamped) and (LClamped < FEndHour) then
  begin
    FStartHour := LClamped;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetEndHour(const Value: Integer);
var
  LClamped: Integer;
begin
  LClamped := EnsureRange(Value, 1, 23);
  if (FEndHour <> LClamped) and (LClamped > FStartHour) then
  begin
    FEndHour := LClamped;
    Invalidate;
  end;
end;

procedure TFluiCalendar.SetSearchText(const Value: string);
begin
  if FSearchText <> Value then
  begin
    FSearchText := Value;
    if Assigned(FSearchEdit) and (FSearchEdit.Text <> Value) then
    begin
      FSyncingSearch := True;
      try
        FSearchEdit.Text := Value;
      finally
        FSyncingSearch := False;
      end;
    end;
    FSidebarScrollY := 0;
    Invalidate;
  end;
end;

end.
