program DemoCalendar;

uses
  Vcl.Forms,
  UFormDemo in 'UFormDemo.pas' {FormDemo};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'FluiCalendar4D - Demonstração Interativa';
  Application.CreateForm(TFormDemo, FormDemo);
  Application.Run;
end.
