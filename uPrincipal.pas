unit uPrincipal;

interface

uses
  System.Classes, System.SysUtils, System.UITypes, Vcl.Graphics, Vcl.Controls,
  Vcl.Forms, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.DBGrids, Data.DB, Datasnap.DBClient,
  uGridWeb, uGridWebConfig;

type
  TFrmPrincipal = class(TForm)
  private
    FDados: TClientDataSet;
    FFontePadrao: TDataSource;
    FFonteModerno: TDataSource;
    FGridPadrao: TDBGrid;
    FGridModerno: TDBGrid;
    FPainelModerno: TPanel;
    function NovoBotao(APai: TWinControl; const ATexto: string; ALeft, ALargura: Integer;
      AEvento: TNotifyEvent): TButton;
    function NovoTitulo(APai: TWinControl; const ATexto: string): TPanel;
    procedure MontarTela;
    procedure CarregarDados;
    procedure AoTemaClaro(Sender: TObject);
    procedure AoTemaEscuro(Sender: TObject);
    procedure AoConfigurar(Sender: TObject);
    procedure AoRemoverTema(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
  end;

implementation

constructor TFrmPrincipal.Create(AOwner: TComponent);
begin
  CreateNew(AOwner);
  MontarTela;
  CarregarDados;
  TGridWeb.Aplicar(FGridModerno, TGridWebTema.Claro);
end;

function TFrmPrincipal.NovoBotao(APai: TWinControl; const ATexto: string;
  ALeft, ALargura: Integer; AEvento: TNotifyEvent): TButton;
begin
  Result := TButton.Create(Self);
  Result.Parent := APai;
  Result.Caption := ATexto;
  Result.SetBounds(ALeft, 12, ALargura, 32);
  Result.OnClick := AEvento;
end;

function TFrmPrincipal.NovoTitulo(APai: TWinControl; const ATexto: string): TPanel;
begin
  Result := TPanel.Create(Self);
  Result.Parent := APai;
  Result.Align := alTop;
  Result.Height := 30;
  Result.BevelOuter := bvNone;
  Result.Caption := ATexto;
  Result.Font.Style := [fsBold];
end;

procedure TFrmPrincipal.MontarTela;
var
  mTopo, mEsquerda, mDireita: TPanel;
  mDivisor: TSplitter;
begin
  Caption := 'Exemplo - Grid moderno (TGridWeb)';
  Position := poScreenCenter;
  ClientWidth := 1180;
  ClientHeight := 620;
  Font.Name := 'Segoe UI';
  Font.Size := 9;

  mTopo := TPanel.Create(Self);
  mTopo.Parent := Self;
  mTopo.Align := alTop;
  mTopo.Height := 56;
  mTopo.BevelOuter := bvNone;
  NovoBotao(mTopo, 'Tema claro', 12, 110, AoTemaClaro);
  NovoBotao(mTopo, 'Tema escuro', 130, 110, AoTemaEscuro);
  NovoBotao(mTopo, 'Configurar (Ctrl+Shift+G)', 248, 190, AoConfigurar);
  NovoBotao(mTopo, 'Voltar ao padrão', 446, 130, AoRemoverTema);

  mEsquerda := TPanel.Create(Self);
  mEsquerda.Parent := Self;
  mEsquerda.Align := alLeft;
  mEsquerda.Width := 570;
  mEsquerda.BevelOuter := bvNone;
  mEsquerda.Padding.SetBounds(12, 0, 6, 12);

  mDivisor := TSplitter.Create(Self);
  mDivisor.Parent := Self;
  mDivisor.Align := alLeft;
  mDivisor.Width := 6;

  mDireita := TPanel.Create(Self);
  mDireita.Parent := Self;
  mDireita.Align := alClient;
  mDireita.BevelOuter := bvNone;
  mDireita.Padding.SetBounds(6, 0, 12, 12);
  FPainelModerno := mDireita;

  NovoTitulo(mEsquerda, 'Grid padrão do Delphi');
  NovoTitulo(mDireita, 'Grid com TGridWeb');

  FGridPadrao := TDBGrid.Create(Self);
  FGridPadrao.Parent := mEsquerda;
  FGridPadrao.Align := alClient;
  FGridPadrao.ReadOnly := True;

  FGridModerno := TDBGrid.Create(Self);
  FGridModerno.Parent := mDireita;
  FGridModerno.Align := alClient;
  FGridModerno.ReadOnly := True;
end;

procedure TFrmPrincipal.CarregarDados;
const
  NOMES: array[0..9] of string = ('Ana Souza', 'Bruno Lima', 'Carla Dias',
    'Daniel Rocha', 'Elisa Prado', 'Fábio Nunes', 'Gabriela Reis', 'Hugo Matos',
    'Irene Costa', 'João Pires');
  CIDADES: array[0..5] of string = ('Fortaleza', 'São Paulo', 'Recife',
    'Curitiba', 'Salvador', 'Belo Horizonte');
  SITUACOES: array[0..2] of string = ('Ativo', 'Pendente', 'Inativo');
var
  I: Integer;
begin
  FDados := TClientDataSet.Create(Self);
  FDados.FieldDefs.Add('Codigo', ftInteger);
  FDados.FieldDefs.Add('Cliente', ftString, 30);
  FDados.FieldDefs.Add('Cidade', ftString, 20);
  FDados.FieldDefs.Add('Situacao', ftString, 10);
  FDados.FieldDefs.Add('Valor', ftFloat);
  FDados.FieldDefs.Add('Cadastro', ftDate);
  FDados.CreateDataSet;
  for I := 1 to 60 do
    FDados.AppendRecord([I, NOMES[I mod 10], CIDADES[(I * 7) mod 6],
      SITUACOES[I mod 3], I * 213.45, Date - I * 3]);
  FDados.First;

  TFloatField(FDados.FieldByName('Valor')).DisplayFormat := '#,##0.00';
  TDateField(FDados.FieldByName('Cadastro')).DisplayFormat := 'dd/mm/yyyy';

  FFontePadrao := TDataSource.Create(Self);
  FFontePadrao.DataSet := FDados;
  FFonteModerno := TDataSource.Create(Self);
  FFonteModerno.DataSet := FDados;
  FGridPadrao.DataSource := FFontePadrao;
  FGridModerno.DataSource := FFonteModerno;
end;

procedure TFrmPrincipal.AoTemaClaro(Sender: TObject);
begin
  TGridWeb.Aplicar(FGridModerno, TGridWebTema.Claro);
end;

procedure TFrmPrincipal.AoTemaEscuro(Sender: TObject);
begin
  TGridWeb.Aplicar(FGridModerno, TGridWebTema.Escuro);
end;

procedure TFrmPrincipal.AoConfigurar(Sender: TObject);
begin
  TFrmGridWebConfig.Executar;
  TGridWeb.Aplicar(FGridModerno, TGridWebConfig.Atual);
end;

procedure TFrmPrincipal.AoRemoverTema(Sender: TObject);
begin
  FGridModerno.Free;
  FGridModerno := TDBGrid.Create(Self);
  FGridModerno.Parent := FPainelModerno;
  FGridModerno.Align := alClient;
  FGridModerno.ReadOnly := True;
  FGridModerno.DataSource := FFonteModerno;
end;

end.
