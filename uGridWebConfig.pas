unit uGridWebConfig;

interface

uses
  Winapi.Windows, Winapi.Messages, System.Classes, System.SysUtils, System.UITypes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Dialogs, Vcl.Grids,
  Vcl.DBGrids, Vcl.Samples.Spin, Vcl.Menus, Data.DB, Datasnap.DBClient, uGridWeb;

type
  TGridWebCor = (gcFonte, gcFonteTitulo, gcFonteSelecao, gcFundo, gcFundoZebra,
    gcFundoHover, gcFundoSelecao, gcFundoTitulo, gcLinha);

  TGridWebAtalho = class
  private
    class var FOriginal: TShortCutEvent;
    class procedure AoAtalho(var Msg: TWMKey; var Handled: Boolean);
  public
    class procedure Instalar;
  end;

  TFrmGridWebConfig = class(TForm)
  private
    FTema: TGridWebTema;
    FCarregando: Boolean;
    FModelo: TComboBox;
    FFonte: TComboBox;
    FTamanho: TSpinEdit;
    FAlturaLinha: TSpinEdit;
    FAlturaTitulo: TSpinEdit;
    FZebra: TCheckBox;
    FHover: TCheckBox;
    FCores: array[TGridWebCor] of TPanel;
    FPrevia: TDBGrid;
    FDados: TClientDataSet;
    FFonteDados: TDataSource;
    FCorDialogo: TColorDialog;
    function NovoRotulo(APai: TWinControl; const ATexto: string; ALeft, ATop: Integer): TLabel;
    function NovoBotao(APai: TWinControl; const ATexto: string; ALeft, AWidth: Integer;
      AEvento: TNotifyEvent): TButton;
    procedure Montar;
    procedure MontarGeral(APai: TWinControl);
    procedure MontarCores(APai: TWinControl);
    procedure MontarPrevia(APai: TWinControl);
    procedure Sincronizar;
    procedure AtualizarPrevia;
    procedure AoAlterar(Sender: TObject);
    procedure AoEscolherModelo(Sender: TObject);
    procedure AoClicarCor(Sender: TObject);
    procedure AoRestaurar(Sender: TObject);
    procedure AoAplicar(Sender: TObject);
    procedure AoSalvar(Sender: TObject);
    procedure AoFechar(Sender: TObject);
  public
    class procedure Executar;
  end;

implementation

const
  NOMES_CORES: array[TGridWebCor] of string = (
    'Texto das linhas',
    'Texto do cabeçalho',
    'Texto da linha selecionada',
    'Fundo das linhas',
    'Fundo da linha alternada',
    'Fundo ao passar o mouse',
    'Fundo da linha selecionada',
    'Fundo do cabeçalho',
    'Linhas divisórias');

function LerCor(const ATema: TGridWebTema; ACor: TGridWebCor): TColor;
begin
  case ACor of
    gcFonte:        Result := ATema.Fonte;
    gcFonteTitulo:  Result := ATema.FonteTitulo;
    gcFonteSelecao: Result := ATema.FonteSelecao;
    gcFundo:        Result := ATema.Fundo;
    gcFundoZebra:   Result := ATema.FundoZebra;
    gcFundoHover:   Result := ATema.FundoHover;
    gcFundoSelecao: Result := ATema.FundoSelecao;
    gcFundoTitulo:  Result := ATema.FundoTitulo;
  else
    Result := ATema.Linha;
  end;
end;

procedure GravarCor(var ATema: TGridWebTema; ACor: TGridWebCor; AValor: TColor);
begin
  case ACor of
    gcFonte:        ATema.Fonte := AValor;
    gcFonteTitulo:  ATema.FonteTitulo := AValor;
    gcFonteSelecao: ATema.FonteSelecao := AValor;
    gcFundo:        ATema.Fundo := AValor;
    gcFundoZebra:   ATema.FundoZebra := AValor;
    gcFundoHover:   ATema.FundoHover := AValor;
    gcFundoSelecao: ATema.FundoSelecao := AValor;
    gcFundoTitulo:  ATema.FundoTitulo := AValor;
  else
    ATema.Linha := AValor;
  end;
end;

class procedure TFrmGridWebConfig.Executar;
var
  mForm: TFrmGridWebConfig;
begin
  mForm := TFrmGridWebConfig.CreateNew(Application);
  try
    mForm.Montar;
    mForm.ShowModal;
  finally
    mForm.Free;
  end;
end;

function TFrmGridWebConfig.NovoRotulo(APai: TWinControl; const ATexto: string;
  ALeft, ATop: Integer): TLabel;
begin
  Result := TLabel.Create(Self);
  Result.Parent := APai;
  Result.Caption := ATexto;
  Result.SetBounds(ALeft, ATop, 110, 17);
end;

function TFrmGridWebConfig.NovoBotao(APai: TWinControl; const ATexto: string;
  ALeft, AWidth: Integer; AEvento: TNotifyEvent): TButton;
begin
  Result := TButton.Create(Self);
  Result.Parent := APai;
  Result.Caption := ATexto;
  Result.SetBounds(ALeft, 10, AWidth, 30);
  Result.OnClick := AEvento;
end;

procedure TFrmGridWebConfig.Montar;
var
  mRodape, mEsquerda, mDireita: TPanel;
  mFechar: TButton;
begin
  Caption := 'Configuração do Grid';
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  ClientWidth := 940;
  ClientHeight := 560;
  Font.Name := 'Segoe UI';
  Font.Size := 9;

  FCorDialogo := TColorDialog.Create(Self);
  FCorDialogo.Options := [cdFullOpen];

  mRodape := TPanel.Create(Self);
  mRodape.Parent := Self;
  mRodape.Align := alBottom;
  mRodape.Height := 50;
  mRodape.BevelOuter := bvNone;
  NovoBotao(mRodape, 'Restaurar padrão', 8, 130, AoRestaurar);
  NovoBotao(mRodape, 'Aplicar nas telas abertas', 146, 170, AoAplicar);
  NovoBotao(mRodape, 'Salvar', 324, 100, AoSalvar);
  mFechar := NovoBotao(mRodape, 'Fechar', ClientWidth - 108, 100, AoFechar);
  mFechar.Anchors := [akTop, akRight];
  mFechar.Cancel := True;

  mEsquerda := TPanel.Create(Self);
  mEsquerda.Parent := Self;
  mEsquerda.Align := alLeft;
  mEsquerda.Width := 360;
  mEsquerda.BevelOuter := bvNone;

  mDireita := TPanel.Create(Self);
  mDireita.Parent := Self;
  mDireita.Align := alClient;
  mDireita.BevelOuter := bvNone;
  mDireita.Padding.SetBounds(8, 8, 8, 8);

  MontarGeral(mEsquerda);
  MontarCores(mEsquerda);
  MontarPrevia(mDireita);

  FTema := TGridWebConfig.Atual;
  Sincronizar;
end;

procedure TFrmGridWebConfig.MontarGeral(APai: TWinControl);
var
  mGrupo: TGroupBox;
begin
  mGrupo := TGroupBox.Create(Self);
  mGrupo.Parent := APai;
  mGrupo.Caption := 'Geral';
  mGrupo.SetBounds(8, 8, 344, 238);

  NovoRotulo(mGrupo, 'Modelo base', 12, 26);
  FModelo := TComboBox.Create(Self);
  FModelo.Parent := mGrupo;
  FModelo.Style := csDropDownList;
  FModelo.Items.Add('Claro');
  FModelo.Items.Add('Escuro');
  FModelo.SetBounds(130, 22, 200, 24);
  FModelo.OnChange := AoEscolherModelo;

  NovoRotulo(mGrupo, 'Fonte', 12, 56);
  FFonte := TComboBox.Create(Self);
  FFonte.Parent := mGrupo;
  FFonte.Style := csDropDownList;
  FFonte.Items.Assign(Screen.Fonts);
  FFonte.SetBounds(130, 52, 200, 24);
  FFonte.OnChange := AoAlterar;

  NovoRotulo(mGrupo, 'Tamanho da fonte', 12, 86);
  FTamanho := TSpinEdit.Create(Self);
  FTamanho.Parent := mGrupo;
  FTamanho.SetBounds(130, 82, 80, 26);
  FTamanho.MinValue := 6;
  FTamanho.MaxValue := 24;
  FTamanho.OnChange := AoAlterar;

  NovoRotulo(mGrupo, 'Altura das linhas', 12, 116);
  FAlturaLinha := TSpinEdit.Create(Self);
  FAlturaLinha.Parent := mGrupo;
  FAlturaLinha.SetBounds(130, 112, 80, 26);
  FAlturaLinha.MinValue := 16;
  FAlturaLinha.MaxValue := 64;
  FAlturaLinha.OnChange := AoAlterar;

  NovoRotulo(mGrupo, 'Altura cabeçalho', 12, 146);
  FAlturaTitulo := TSpinEdit.Create(Self);
  FAlturaTitulo.Parent := mGrupo;
  FAlturaTitulo.SetBounds(130, 142, 80, 26);
  FAlturaTitulo.MinValue := 16;
  FAlturaTitulo.MaxValue := 64;
  FAlturaTitulo.OnChange := AoAlterar;

  FZebra := TCheckBox.Create(Self);
  FZebra.Parent := mGrupo;
  FZebra.Caption := 'Linhas alternadas (zebra)';
  FZebra.SetBounds(12, 176, 300, 20);
  FZebra.OnClick := AoAlterar;

  FHover := TCheckBox.Create(Self);
  FHover.Parent := mGrupo;
  FHover.Caption := 'Destacar ao passar o mouse';
  FHover.SetBounds(12, 200, 300, 20);
  FHover.OnClick := AoAlterar;
end;

procedure TFrmGridWebConfig.MontarCores(APai: TWinControl);
var
  mGrupo: TGroupBox;
  mCor: TGridWebCor;
  mTopo: Integer;
  mRotulo: TLabel;
begin
  mGrupo := TGroupBox.Create(Self);
  mGrupo.Parent := APai;
  mGrupo.Caption := 'Cores (clique no quadrado para alterar)';
  mGrupo.SetBounds(8, 254, 344, 246);

  mTopo := 22;
  for mCor := Low(TGridWebCor) to High(TGridWebCor) do
  begin
    mRotulo := NovoRotulo(mGrupo, NOMES_CORES[mCor], 12, mTopo + 2);
    mRotulo.Width := 220;
    FCores[mCor] := TPanel.Create(Self);
    FCores[mCor].Parent := mGrupo;
    FCores[mCor].SetBounds(252, mTopo, 78, 20);
    FCores[mCor].ParentBackground := False;
    FCores[mCor].BevelOuter := bvNone;
    FCores[mCor].BorderStyle := bsSingle;
    FCores[mCor].Cursor := crHandPoint;
    FCores[mCor].Tag := Ord(mCor);
    FCores[mCor].OnClick := AoClicarCor;
    Inc(mTopo, 24);
  end;
end;

procedure TFrmGridWebConfig.MontarPrevia(APai: TWinControl);
var
  I: Integer;
  mCidades: array[0..4] of string;
  mNomes: array[0..4] of string;
  mSituacoes: array[0..2] of string;
begin
  mNomes[0] := 'Ana Souza';
  mNomes[1] := 'Bruno Lima';
  mNomes[2] := 'Carla Dias';
  mNomes[3] := 'Daniel Rocha';
  mNomes[4] := 'Elisa Prado';
  mCidades[0] := 'Fortaleza';
  mCidades[1] := 'São Paulo';
  mCidades[2] := 'Recife';
  mCidades[3] := 'Curitiba';
  mCidades[4] := 'Salvador';
  mSituacoes[0] := 'Ativo';
  mSituacoes[1] := 'Pendente';
  mSituacoes[2] := 'Inativo';

  FDados := TClientDataSet.Create(Self);
  FDados.FieldDefs.Add('Codigo', ftInteger);
  FDados.FieldDefs.Add('Nome', ftString, 30);
  FDados.FieldDefs.Add('Cidade', ftString, 20);
  FDados.FieldDefs.Add('Valor', ftFloat);
  FDados.FieldDefs.Add('Situacao', ftString, 10);
  FDados.CreateDataSet;
  for I := 1 to 16 do
    FDados.AppendRecord([I, mNomes[I mod 5], mCidades[(I * 3) mod 5],
      I * 137.5, mSituacoes[I mod 3]]);
  FDados.First;

  FFonteDados := TDataSource.Create(Self);
  FFonteDados.DataSet := FDados;

  FPrevia := TDBGrid.Create(Self);
  FPrevia.Parent := APai;
  FPrevia.Align := alClient;
  FPrevia.DataSource := FFonteDados;
  FPrevia.ReadOnly := True;
  FPrevia.Columns.Add.FieldName := 'Codigo';
  FPrevia.Columns.Add.FieldName := 'Nome';
  FPrevia.Columns.Add.FieldName := 'Cidade';
  FPrevia.Columns.Add.FieldName := 'Valor';
  FPrevia.Columns.Add.FieldName := 'Situacao';
  FPrevia.Columns[0].Width := 60;
  FPrevia.Columns[1].Width := 160;
  FPrevia.Columns[2].Width := 120;
  FPrevia.Columns[3].Width := 90;
  FPrevia.Columns[4].Width := 80;
  TFloatField(FDados.FieldByName('Valor')).DisplayFormat := '#,##0.00';
end;

procedure TFrmGridWebConfig.Sincronizar;
var
  mCor: TGridWebCor;
begin
  FCarregando := True;
  try
    FFonte.ItemIndex := FFonte.Items.IndexOf(FTema.FonteNome);
    FTamanho.Value := FTema.FonteTamanho;
    FAlturaLinha.Value := FTema.AlturaLinha;
    FAlturaTitulo.Value := FTema.AlturaTitulo;
    FZebra.Checked := FTema.Zebra;
    FHover.Checked := FTema.Hover;
    for mCor := Low(TGridWebCor) to High(TGridWebCor) do
      FCores[mCor].Color := LerCor(FTema, mCor);
  finally
    FCarregando := False;
  end;
  AtualizarPrevia;
end;

procedure TFrmGridWebConfig.AtualizarPrevia;
begin
  TGridWeb.Aplicar(FPrevia, FTema);
end;

procedure TFrmGridWebConfig.AoAlterar(Sender: TObject);
begin
  if FCarregando then
    Exit;
  if FFonte.ItemIndex >= 0 then
    FTema.FonteNome := FFonte.Text;
  FTema.FonteTamanho := FTamanho.Value;
  FTema.AlturaLinha := FAlturaLinha.Value;
  FTema.AlturaTitulo := FAlturaTitulo.Value;
  FTema.Zebra := FZebra.Checked;
  FTema.Hover := FHover.Checked;
  AtualizarPrevia;
end;

procedure TFrmGridWebConfig.AoEscolherModelo(Sender: TObject);
begin
  if FModelo.ItemIndex = 1 then
    FTema := TGridWebTema.Escuro
  else
    FTema := TGridWebTema.Claro;
  Sincronizar;
end;

procedure TFrmGridWebConfig.AoClicarCor(Sender: TObject);
var
  mCor: TGridWebCor;
begin
  mCor := TGridWebCor(TPanel(Sender).Tag);
  FCorDialogo.Color := LerCor(FTema, mCor);
  if FCorDialogo.Execute then
  begin
    GravarCor(FTema, mCor, FCorDialogo.Color);
    FCores[mCor].Color := FCorDialogo.Color;
    AtualizarPrevia;
  end;
end;

procedure TFrmGridWebConfig.AoRestaurar(Sender: TObject);
begin
  FModelo.ItemIndex := 0;
  FTema := TGridWebTema.Claro;
  Sincronizar;
end;

procedure TFrmGridWebConfig.AoAplicar(Sender: TObject);
begin
  TGridWebConfig.Definir(FTema);
  TGridWeb.AtualizarTodos(FTema);
end;

procedure TFrmGridWebConfig.AoSalvar(Sender: TObject);
begin
  TGridWebConfig.Definir(FTema);
  TGridWebConfig.Salvar;
  TGridWeb.AtualizarTodos(FTema);
  ShowMessage('Configuração salva.');
end;

procedure TFrmGridWebConfig.AoFechar(Sender: TObject);
begin
  Close;
end;

class procedure TGridWebAtalho.AoAtalho(var Msg: TWMKey; var Handled: Boolean);
begin
  if (ShortCutFromMessage(Msg) = ShortCut(Ord('G'), [ssCtrl, ssShift])) and
    not (Screen.ActiveForm is TFrmGridWebConfig) then
  begin
    Handled := True;
    TFrmGridWebConfig.Executar;
    Exit;
  end;
  if Assigned(FOriginal) then
    FOriginal(Msg, Handled);
end;

class procedure TGridWebAtalho.Instalar;
begin
  FOriginal := Application.OnShortCut;
  Application.OnShortCut := AoAtalho;
end;

initialization
  TGridWebAtalho.Instalar;

end.
