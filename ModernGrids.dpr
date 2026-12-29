program ModernGrids;

uses
  Vcl.Forms,
  midaslib,
  uGridWeb in 'uGridWeb.pas',
  uGridWebConfig in 'uGridWebConfig.pas',
  uPrincipal in 'uPrincipal.pas';

var
  FrmPrincipal: TFrmPrincipal;

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFrmPrincipal, FrmPrincipal);
  Application.Run;
end.