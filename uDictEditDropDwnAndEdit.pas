unit uDictEditDropDwnAndEdit;

interface

uses
  Forms, StdCtrls, Classes, IBQuery, SysUtils, Graphics;

type
  TDictionaryEditDropDownAndEditFields = class(TForm)
    lbName1: TLabel;
    cbName1: TComboBox;
    lbError1: TLabel;
    lbName2: TLabel;
    edName2: TEdit;
    lbError2: TLabel;
    btSave: TButton;
    btCancel: TButton;
  private
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure SaveAction(Sender: TObject);
    procedure CancelAction(Sender: TObject);
    procedure EditChanged(Sender: TObject);
  public
//    constructor Create(AOwner: TComponent); override;
    constructor Create(AOwner: TComponent; Table: String);// override;
    Destructor Destroy; override;
  end;

implementation

uses
  Main, uDict1DropDownFilter, DB;

constructor TDictionaryEditDropDownAndEditFields.Create(AOwner: TComponent; Table: String);
var
  q: TIBQuery;
begin
  inherited CreateNew(AOwner);

  Self.OnClose:=FormClose;
  BorderStyle:=bsDialog;
  Width:=trunc(Screen.Width/3);

  if Owner = frmDictTeritory then Self.Caption:='Територія';

  if lbName1 = nil then lbName1:=TLabel.Create(self);
  lbName1.Parent:=self;
  lbName1.Left:=4;
  lbName1.Top:=12;
  if Owner = frmDictTeritory then lbName1.Caption:='Міністерство';
  lbName1.AutoSize:=true;

  if cbName1 = nil then cbName1:=TComboBox.Create(self);
  cbName1.Parent:=self;
  cbName1.OnChange:=EditChanged;
  cbName1.Left:=lbName1.Left + lbName1.Width + 4;
  cbName1.Top:=lbName1.Top;
  cbName1.Width:=self.ClientWidth - cbName1.Left - 4;
  cbName1.Height:=21;
  cbName1.Text:='';
  cbName1.ItemIndex:=-1;
  cbName1.Items.Clear;
  if Table = 'MINISTRY' then
  begin
    try
      q:=TIBQuery.Create(self);
      q.Database:=frmMain.dbAzz;
      q.SQL.Text:='select MINISTRY from MINISTRY order by MINISTRY';
      q.Open;
      while not q.Eof do
      begin
        cbName1.Items.Add(q.FieldByName('MINISTRY').AsString);
        q.Next;
      end;
    finally
      q.Free;
      q:=nil;
    end;

    cbName1.Text:=frmMain.Teritory_Ministry;
    cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);

    if lbName2 = nil then lbName2:=TLabel.Create(self);
    lbName2.Parent:=self;
    lbName2.Left:=4;
    lbName2.Top:=cbName1.Top + cbName1.Height + lbName1.Height + 8;
    if Owner = frmDictTeritory then lbName2.Caption:='Територія';
    lbName2.AutoSize:=true;

    if edName2 = nil then edName2:=TEdit.Create(self);
    edName2.Parent:=self;
    edName2.Left:=lbName2.Left + lbName2.Width + 4;
    edName2.Top:=lbName2.Top;
    edName2.Width:=self.ClientWidth - edName2.Left - 4;
    edName2.Height:=21;
    edName2.Text:='';
  end;

  if btSave = nil then btSave:=TButton.Create(self);
  if btCancel = nil then btCancel:=TButton.Create(self);

  btSave.OnClick:=SaveAction;
  btCancel.OnClick:=CancelAction;

  btSave.Parent:=self;
  btSave.Caption:='Зберегти';
  btSave.Default:=true;
  btSave.Width:=75;
  btSave.Height:=25;
  btSave.Top:=edName2.Top + edName2.Height + lbName2.Height + 8;

  btCancel.Caption:='Відмінити';
  btCancel.Cancel:=true;
  btCancel.Parent:=self;
  btCancel.Width:=75;
  btCancel.Height:=25;
  btCancel.Top:=btSave.Top;

  btSave.Left:=trunc((Self.ClientWidth - btSave.Width - btCancel.Width - 12)/2);
  btCancel.Left:=btSave.Left + btSave.Width + 8;
  self.ClientHeight:=btSave.Top + btSave.Height + 12;
  self.Position:=poScreenCenter;

  if Owner = frmDictTeritory then
  begin
    if frmDictTeritory.ActiveControl = frmDictTeritory.btAdd then
    begin
      cbName1.Text:=frmMain.Teritory_Ministry;
      cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);
      edName2.Text:='';
    end
    else
      if (frmDictTeritory.ActiveControl = frmDictTeritory.btEdit) or
         (frmDictTeritory.ActiveControl = frmDictTeritory.btDelete) or
         (frmDictTeritory.ActiveControl = frmDictTeritory.btSelect)
      then
      begin
        cbName1.Text:=frmDictTeritory.qDict.FieldByName('MINISTRY').AsString;
        cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);
        edName2.Text:=frmDictTeritory.qDict.FieldByName('TERITORY').AsString;
      end;
  end;
end;

destructor TDictionaryEditDropDownAndEditFields.Destroy;
begin
  inherited Destroy;
end;

procedure TDictionaryEditDropDownAndEditFields.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caFree;

  Self:=nil;
end;

procedure TDictionaryEditDropDownAndEditFields.SaveAction(Sender: TObject);
var
  q: TIBQuery;
begin
  if (length(trim(cbName1.Text)) = 0) or (cbName1.ItemIndex=-1) then
  begin
    if lbError1=nil then lbError1:=TLabel.Create(self);
    with lbError1 do
    begin
      Parent:=self;
      Caption:='Повинно бути не пусте';
      Font.Style:=Font.Style+[fsBold];
      Font.Color:=clRed;
      AutoSize:=true;
      Left:=cbName1.Left;
      Top:=cbName1.Top+cbName1.Height;
      exit;
    end;
  end;

  if Length(trim(edName2.Text)) = 0 then
  begin
    if lbError2=nil then lbError2:=TLabel.Create(self);
    with lbError2 do
    begin
      Parent:=self;
      Caption:='Повинно бути не пусте';
      Font.Style:=Font.Style+[fsBold];
      Font.Color:=clRed;
      AutoSize:=true;
      Left:=edName2.Left;
      Top:=edName2.Top+edName2.Height;
      exit;
    end;
  end;

  try
    if q = nil then q:=TIBQuery.Create(self);
    q.Database:=frmMain.dbAzz;

    if Owner = frmDictTeritory then
    begin
      if frmDictTeritory.ActiveControl = frmDictTeritory.btAdd then
      begin
        with q do
        begin
          Close;
          SQL.Text:='';
          SQL.Text:=SQL.Text + 'insert into TERITORY';
          SQL.Text:=SQL.Text + '  (MINISTRY, TERITORY)';
          SQL.Text:=SQL.Text + 'values';
          SQL.Text:=SQL.Text + '  ((select KOD from MINISTRY where MINISTRY=:MINISTRY),:TERITORY)';
          ParamByName('MINISTRY').AsString:=cbName1.Text;
          ParamByName('TERITORY').AsString:=Trim(edName2.Text);
          ExecSQL;
        end;
      end
      else
        if frmDictTeritory.ActiveControl = frmDictTeritory.btEdit then
        begin
          with q do
          begin
            Close;
            SQL.Text:='';
            SQL.Text:=SQL.Text + '';
            SQL.Text:=SQL.Text + 'update TERITORY set';
            SQL.Text:=SQL.Text + '  MINISTRY = (select KOD from MINISTRY where MINISTRY=:MINISTRY),';
            SQL.Text:=SQL.Text + '  TERITORY = :TERITORY';
            SQL.Text:=SQL.Text + 'where';
            SQL.Text:=SQL.Text + '  KOD = :KOD';
            ParamByName('MINISTRY').AsString:=cbName1.Text;
            ParamByName('TERITORY').AsString:=trim(edName2.Text);
            ParamByName('KOD').AsInteger:=frmDictTeritory.qDict.FieldByName('KOD').AsInteger;
            ExecSQL;
          end;
        end
        else
          if frmDictTeritory.ActiveControl = frmDictTeritory.btDelete then
          begin
            with q do
            begin
            Close;
            SQL.Text:='';
            SQL.Text:=SQL.Text + '';
            SQL.Text:=SQL.Text + 'delete from TERITORY';
            SQL.Text:=SQL.Text + 'where';
            SQL.Text:=SQL.Text + '  KOD = :KOD';
            ParamByName('KOD').AsInteger:=frmDictTeritory.qDict.FieldByName('KOD').AsInteger;
            ExecSQL;
            end;
          end;
    end;
  finally
    frmMain.trAzz.Commit;
    CancelAction(self);
    frmDictTeritory.UpdateAction(self);
    q.Free;
    q:=nil;
  end;
end;

procedure TDictionaryEditDropDownAndEditFields.CancelAction(Sender: TObject);
begin
  Self.Close;
  Self:=nil;
end;

procedure TDictionaryEditDropDownAndEditFields.EditChanged(Sender: TObject);
begin
  if lbError1 <> nil then
  begin
    lbError1.Free;
    lbError1:=nil;
  end;
  if lbError2 <> nil then
  begin
    lbError2.Free;
    lbError2:=nil;
  end;
end;

end.
