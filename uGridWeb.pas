unit uGridWeb;

interface

uses
  Winapi.Windows, System.Classes, System.SysUtils, System.Types, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Grids, Vcl.DBGrids, Data.DB;

type
  TGridWebTema = record
    FonteNome: string;
    FonteTamanho: Integer;
    AlturaLinha: Integer;
    AlturaTitulo: Integer;
    Zebra: Boolean;
    Hover: Boolean;
    Fonte: TColor;
    FonteTitulo: TColor;
    FonteSelecao: TColor;
    Fundo: TColor;
    FundoZebra: TColor;
    FundoHover: TColor;
    FundoSelecao: TColor;
    FundoTitulo: TColor;
    Linha: TColor;
    class function Claro: TGridWebTema; static;
    class function Escuro: TGridWebTema; static;
  end;

  TGridWebConfig = class
  private
    class var FTema: TGridWebTema;
    class var FCarregado: Boolean;
  public
    class function Arquivo: string;
    class function Atual: TGridWebTema;
    class procedure Definir(const ATema: TGridWebTema);
    class procedure Carregar;
    class procedure Salvar;
  end;

  TGridWeb = class(TComponent)
  private
    FGrid: TDBGrid;
    FTema: TGridWebTema;
    FFixo: Boolean;
    FHoverRect: TRect;
    FDrawOriginal: TDrawColumnCellEvent;
    FMouseMoveOriginal: TMouseMoveEvent;
    FMouseLeaveOriginal: TNotifyEvent;
    procedure Configurar;
    procedure DefinirHover(const ARect: TRect);
    procedure DrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer;
      Column: TColumn; State: TGridDrawState);
    procedure MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure MouseLeave(Sender: TObject);
  public
    constructor Create(AGrid: TDBGrid; const ATema: TGridWebTema); reintroduce;
    procedure Atualizar(const ATema: TGridWebTema);
    property Fixo: Boolean read FFixo write FFixo;
    class function Aplicar(AGrid: TDBGrid): TGridWeb; overload;
    class function Aplicar(AGrid: TDBGrid; const ATema: TGridWebTema): TGridWeb; overload;
    class procedure AtualizarTodos(const ATema: TGridWebTema);
  end;

implementation

uses
  Winapi.UxTheme, System.IniFiles, System.IOUtils;

type
  TGridAcesso = class(TDBGrid)
  private
    function GetAlturaLinha: Integer;
    procedure SetAlturaLinha(AValor: Integer);
    function GetLinhaAtual: Integer;
  public
    property OnMouseLeave;
    property AlturaLinha: Integer read GetAlturaLinha write SetAlturaLinha;
    property LinhaAtual: Integer read GetLinhaAtual;
    function Celula(ACol, ARow: Integer): TRect;
    function AlturaTitulo: Integer;
    procedure DefinirAlturaTitulo(AValor: Integer);
    function LinhaFixas: Integer;
  end;

function TGridAcesso.GetAlturaLinha: Integer;
begin
  Result := DefaultRowHeight;
end;

procedure TGridAcesso.SetAlturaLinha(AValor: Integer);
begin
  DefaultRowHeight := AValor;
end;

function TGridAcesso.GetLinhaAtual: Integer;
begin
  Result := Row;
end;

function TGridAcesso.Celula(ACol, ARow: Integer): TRect;
begin
  Result := CellRect(ACol, ARow);
end;

function TGridAcesso.AlturaTitulo: Integer;
begin
  Result := RowHeights[0];
end;

procedure TGridAcesso.DefinirAlturaTitulo(AValor: Integer);
begin
  RowHeights[0] := AValor;
end;

function TGridAcesso.LinhaFixas: Integer;
begin
  Result := FixedRows;
end;

class function TGridWebTema.Claro: TGridWebTema;
begin
  Result.FonteNome    := 'Segoe UI';
  Result.FonteTamanho := 9;
  Result.AlturaLinha  := 28;
  Result.AlturaTitulo := 32;
  Result.Zebra        := True;
  Result.Hover        := True;
  Result.Fonte        := TColor(RGB(15, 23, 42));
  Result.FonteTitulo  := TColor(RGB(71, 85, 105));
  Result.FonteSelecao := TColor(RGB(30, 58, 138));
  Result.Fundo        := TColor(RGB(255, 255, 255));
  Result.FundoZebra   := TColor(RGB(250, 251, 252));
  Result.FundoHover   := TColor(RGB(241, 245, 249));
  Result.FundoSelecao := TColor(RGB(219, 234, 254));
  Result.FundoTitulo  := TColor(RGB(248, 250, 252));
  Result.Linha        := TColor(RGB(226, 232, 240));
end;

class function TGridWebTema.Escuro: TGridWebTema;
begin
  Result.FonteNome    := 'Segoe UI';
  Result.FonteTamanho := 9;
  Result.AlturaLinha  := 28;
  Result.AlturaTitulo := 32;
  Result.Zebra        := True;
  Result.Hover        := True;
  Result.Fonte        := TColor(RGB(229, 231, 235));
  Result.FonteTitulo  := TColor(RGB(148, 163, 184));
  Result.FonteSelecao := TColor(RGB(219, 234, 254));
  Result.Fundo        := TColor(RGB(17, 24, 39));
  Result.FundoZebra   := TColor(RGB(22, 30, 46));
  Result.FundoHover   := TColor(RGB(31, 41, 55));
  Result.FundoSelecao := TColor(RGB(30, 58, 138));
  Result.FundoTitulo  := TColor(RGB(31, 41, 55));
  Result.Linha        := TColor(RGB(55, 65, 81));
end;

class function TGridWebConfig.Arquivo: string;
begin
  Result := TPath.Combine(TPath.Combine(TPath.GetHomePath, 'Smart'), 'GridWeb.ini');
end;

class function TGridWebConfig.Atual: TGridWebTema;
begin
  if not FCarregado then
    Carregar;
  Result := FTema;
end;

class procedure TGridWebConfig.Definir(const ATema: TGridWebTema);
begin
  FTema := ATema;
  FCarregado := True;
end;

class procedure TGridWebConfig.Carregar;
var
  mIni: TIniFile;
  mPadrao: TGridWebTema;
begin
  mPadrao := TGridWebTema.Claro;
  FTema := mPadrao;
  FCarregado := True;
  if not FileExists(Arquivo) then
    Exit;
  mIni := TIniFile.Create(Arquivo);
  try
    FTema.FonteNome    := mIni.ReadString('GridWeb', 'FonteNome', mPadrao.FonteNome);
    FTema.FonteTamanho := mIni.ReadInteger('GridWeb', 'FonteTamanho', mPadrao.FonteTamanho);
    FTema.AlturaLinha  := mIni.ReadInteger('GridWeb', 'AlturaLinha', mPadrao.AlturaLinha);
    FTema.AlturaTitulo := mIni.ReadInteger('GridWeb', 'AlturaTitulo', mPadrao.AlturaTitulo);
    FTema.Zebra        := mIni.ReadBool('GridWeb', 'Zebra', mPadrao.Zebra);
    FTema.Hover        := mIni.ReadBool('GridWeb', 'Hover', mPadrao.Hover);
    FTema.Fonte        := TColor(mIni.ReadInteger('GridWeb', 'Fonte', mPadrao.Fonte));
    FTema.FonteTitulo  := TColor(mIni.ReadInteger('GridWeb', 'FonteTitulo', mPadrao.FonteTitulo));
    FTema.FonteSelecao := TColor(mIni.ReadInteger('GridWeb', 'FonteSelecao', mPadrao.FonteSelecao));
    FTema.Fundo        := TColor(mIni.ReadInteger('GridWeb', 'Fundo', mPadrao.Fundo));
    FTema.FundoZebra   := TColor(mIni.ReadInteger('GridWeb', 'FundoZebra', mPadrao.FundoZebra));
    FTema.FundoHover   := TColor(mIni.ReadInteger('GridWeb', 'FundoHover', mPadrao.FundoHover));
    FTema.FundoSelecao := TColor(mIni.ReadInteger('GridWeb', 'FundoSelecao', mPadrao.FundoSelecao));
    FTema.FundoTitulo  := TColor(mIni.ReadInteger('GridWeb', 'FundoTitulo', mPadrao.FundoTitulo));
    FTema.Linha        := TColor(mIni.ReadInteger('GridWeb', 'Linha', mPadrao.Linha));
  finally
    mIni.Free;
  end;
end;

class procedure TGridWebConfig.Salvar;
var
  mIni: TIniFile;
  mTema: TGridWebTema;
begin
  mTema := Atual;
  ForceDirectories(ExtractFilePath(Arquivo));
  mIni := TIniFile.Create(Arquivo);
  try
    mIni.WriteString('GridWeb', 'FonteNome', mTema.FonteNome);
    mIni.WriteInteger('GridWeb', 'FonteTamanho', mTema.FonteTamanho);
    mIni.WriteInteger('GridWeb', 'AlturaLinha', mTema.AlturaLinha);
    mIni.WriteInteger('GridWeb', 'AlturaTitulo', mTema.AlturaTitulo);
    mIni.WriteBool('GridWeb', 'Zebra', mTema.Zebra);
    mIni.WriteBool('GridWeb', 'Hover', mTema.Hover);
    mIni.WriteInteger('GridWeb', 'Fonte', Integer(mTema.Fonte));
    mIni.WriteInteger('GridWeb', 'FonteTitulo', Integer(mTema.FonteTitulo));
    mIni.WriteInteger('GridWeb', 'FonteSelecao', Integer(mTema.FonteSelecao));
    mIni.WriteInteger('GridWeb', 'Fundo', Integer(mTema.Fundo));
    mIni.WriteInteger('GridWeb', 'FundoZebra', Integer(mTema.FundoZebra));
    mIni.WriteInteger('GridWeb', 'FundoHover', Integer(mTema.FundoHover));
    mIni.WriteInteger('GridWeb', 'FundoSelecao', Integer(mTema.FundoSelecao));
    mIni.WriteInteger('GridWeb', 'FundoTitulo', Integer(mTema.FundoTitulo));
    mIni.WriteInteger('GridWeb', 'Linha', Integer(mTema.Linha));
  finally
    mIni.Free;
  end;
end;

class function TGridWeb.Aplicar(AGrid: TDBGrid): TGridWeb;
begin
  Result := Aplicar(AGrid, TGridWebConfig.Atual);
end;

class function TGridWeb.Aplicar(AGrid: TDBGrid; const ATema: TGridWebTema): TGridWeb;
var
  I: Integer;
begin
  for I := 0 to AGrid.ComponentCount - 1 do
    if AGrid.Components[I] is TGridWeb then
    begin
      Result := TGridWeb(AGrid.Components[I]);
      Result.Atualizar(ATema);
      Exit;
    end;
  Result := TGridWeb.Create(AGrid, ATema);
end;

class procedure TGridWeb.AtualizarTodos(const ATema: TGridWebTema);
var
  I, J, K: Integer;
  mForm: TForm;
  mGrid: TComponent;
begin
  for I := 0 to Screen.FormCount - 1 do
  begin
    mForm := Screen.Forms[I];
    for J := 0 to mForm.ComponentCount - 1 do
    begin
      mGrid := mForm.Components[J];
      if mGrid is TDBGrid then
        for K := 0 to mGrid.ComponentCount - 1 do
          if mGrid.Components[K] is TGridWeb then
          begin
            if not TGridWeb(mGrid.Components[K]).Fixo then
              TGridWeb(mGrid.Components[K]).Atualizar(ATema);
            Break;
          end;
    end;
  end;
end;

constructor TGridWeb.Create(AGrid: TDBGrid; const ATema: TGridWebTema);
begin
  inherited Create(AGrid);
  FGrid := AGrid;
  FTema := ATema;
  FHoverRect := Rect(0, 0, 0, 0);
  FDrawOriginal := FGrid.OnDrawColumnCell;
  FMouseMoveOriginal := FGrid.OnMouseMove;
  FMouseLeaveOriginal := TGridAcesso(FGrid).OnMouseLeave;
  Configurar;
  FGrid.OnDrawColumnCell := DrawColumnCell;
  FGrid.OnMouseMove := MouseMove;
  TGridAcesso(FGrid).OnMouseLeave := MouseLeave;
end;

procedure TGridWeb.Atualizar(const ATema: TGridWebTema);
begin
  FTema := ATema;
  FHoverRect := Rect(0, 0, 0, 0);
  Configurar;
  FGrid.Invalidate;
end;

procedure TGridWeb.Configurar;
begin
  FGrid.BorderStyle := bsNone;
  FGrid.Ctl3D := False;
  FGrid.DoubleBuffered := True;
  FGrid.Color := FTema.Fundo;
  FGrid.FixedColor := FTema.FundoTitulo;

  FGrid.Font.Name := FTema.FonteNome;
  FGrid.Font.Size := FTema.FonteTamanho;
  FGrid.Font.Color := FTema.Fonte;
  FGrid.TitleFont.Name := FTema.FonteNome;
  FGrid.TitleFont.Size := FTema.FonteTamanho;
  FGrid.TitleFont.Style := [fsBold];
  FGrid.TitleFont.Color := FTema.FonteTitulo;

  FGrid.Options := FGrid.Options - [dgRowLines, dgColLines, dgIndicator];
  if not (dgEditing in FGrid.Options) then
    FGrid.Options := FGrid.Options + [dgRowSelect];

  TGridAcesso(FGrid).AlturaLinha := FTema.AlturaLinha;
  if dgTitles in FGrid.Options then
    TGridAcesso(FGrid).DefinirAlturaTitulo(FTema.AlturaTitulo);

  FGrid.HandleNeeded;
  SetWindowTheme(FGrid.Handle, 'Explorer', nil);
end;

procedure TGridWeb.DefinirHover(const ARect: TRect);
var
  mAnterior: TRect;
begin
  if EqualRect(FHoverRect, ARect) then
    Exit;
  mAnterior := FHoverRect;
  FHoverRect := ARect;
  if FGrid.HandleAllocated then
  begin
    if not IsRectEmpty(mAnterior) then
      InvalidateRect(FGrid.Handle, @mAnterior, False);
    if not IsRectEmpty(FHoverRect) then
      InvalidateRect(FGrid.Handle, @FHoverRect, False);
  end;
end;

procedure TGridWeb.MouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  mCoord: TGridCoord;
  mRect: TRect;
begin
  mCoord := FGrid.MouseCoord(X, Y);
  if FTema.Hover and (mCoord.X >= 0) and (mCoord.Y >= TGridAcesso(FGrid).LinhaFixas) then
  begin
    mRect := TGridAcesso(FGrid).Celula(mCoord.X, mCoord.Y);
    mRect.Left := 0;
    mRect.Right := FGrid.ClientWidth;
    DefinirHover(mRect);
  end
  else
    DefinirHover(Rect(0, 0, 0, 0));

  if Assigned(FMouseMoveOriginal) then
    FMouseMoveOriginal(Sender, Shift, X, Y);
end;

procedure TGridWeb.MouseLeave(Sender: TObject);
begin
  DefinirHover(Rect(0, 0, 0, 0));
  if Assigned(FMouseLeaveOriginal) then
    FMouseLeaveOriginal(Sender);
end;

procedure TGridWeb.DrawColumnCell(Sender: TObject; const Rect: TRect; DataCol: Integer;
  Column: TColumn; State: TGridDrawState);
var
  mCor: TColor;
  mAtual, mMarcada, mHover: Boolean;
  mDados: TDataSet;
  mLinhaPar: Boolean;
  mTexto: TRect;
begin
  mAtual := Rect.Top = TGridAcesso(FGrid).Celula(DataCol, TGridAcesso(FGrid).LinhaAtual).Top;
  mMarcada := (dgMultiSelect in FGrid.Options) and FGrid.SelectedRows.CurrentRowSelected;
  mHover := FTema.Hover and (Rect.Top = FHoverRect.Top) and not IsRectEmpty(FHoverRect);

  mDados := nil;
  if FGrid.DataSource <> nil then
    mDados := FGrid.DataSource.DataSet;
  if (mDados <> nil) and (mDados.RecNo > 0) then
    mLinhaPar := Odd(mDados.RecNo)
  else
    mLinhaPar := Odd((Rect.Top - TGridAcesso(FGrid).AlturaTitulo) div TGridAcesso(FGrid).AlturaLinha);

  if mAtual or mMarcada then
    mCor := FTema.FundoSelecao
  else if mHover then
    mCor := FTema.FundoHover
  else if mLinhaPar or not FTema.Zebra then
    mCor := FTema.Fundo
  else
    mCor := FTema.FundoZebra;

  FGrid.Canvas.Brush.Color := mCor;
  if mAtual or mMarcada then
    FGrid.Canvas.Font.Color := FTema.FonteSelecao;
  FGrid.Canvas.FillRect(Rect);

  if Assigned(FDrawOriginal) then
    FDrawOriginal(Sender, Rect, DataCol, Column, State)
  else
  begin
    mTexto := Rect;
    InflateRect(mTexto, -6, 0);
    FGrid.DefaultDrawColumnCell(mTexto, DataCol, Column, State);
  end;

  FGrid.Canvas.Pen.Color := FTema.Linha;
  FGrid.Canvas.MoveTo(Rect.Left, Rect.Bottom - 1);
  FGrid.Canvas.LineTo(Rect.Right, Rect.Bottom - 1);
end;

end.
