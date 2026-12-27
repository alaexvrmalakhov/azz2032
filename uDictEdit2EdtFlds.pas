unit uDictEdit2EdtFlds;

interface

uses
  Forms, StdCtrls, Classes, IBQuery, SysUtils, Graphics;

type
  TDictionaryEdit2EditFields = class(TForm)
    lbName1: TLabel;
    edName1: TEdit;
    lbError: TLabel;
    lbName2: TLabel;
    edName2: TEdit;
    btSave: TButton;
    btCancel: TButton;
  private
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure SaveAction(Sender: TObject);
    procedure CancelAction(Sender: TObject);
    procedure EditChanged(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    Destructor Destroy; override;
  end;

implementation

uses
  Main, uDictionaries;

constructor TDictionaryEdit2EditFields.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);

  Self.OnClose:=FormClose;
  BorderStyle:=bsDialog;
  Width:=trunc(Screen.Width/3);

  if Owner = frmDictRivniSES then Self.Caption:='Рівні СЕС';

  if lbName1 = nil then lbName1:=TLabel.Create(self);
  lbName1.Parent:=self;
  lbName1.Left:=4;
  lbName1.Top:=12;
  if Owner = frmDictRivniSES then lbName1.Caption:='Рівень СЕС';
  lbName1.AutoSize:=true;

  if edName1 = nil then edName1:=TEdit.Create(self);
  edName1.Parent:=self;
  edName1.OnChange:=EditChanged;
  edName1.Left:=lbName1.Left + lbName1.Width + 4;
  edName1.Top:=lbName1.Top;
  edName1.Width:=self.ClientWidth - edName1.Left - 4;
  edName1.Height:=21;
  edName1.Text:='';

  if lbName2 = nil then lbName2:=TLabel.Create(self);
  lbName2.Parent:=self;
  lbName2.Left:=4;
  lbName2.Top:=edName1.Top + edName1.Height + lbName1.Height + 8;
  if Owner = frmDictRivniSES then lbName2.Caption:='Докладно';
  lbName2.AutoSize:=true;

  if edName2 = nil then edName2:=TEdit.Create(self);
  edName2.Parent:=self;
  edName2.Left:=lbName2.Left + lbName2.Width + 4;
  edName2.Top:=lbName2.Top;
  edName2.Width:=self.ClientWidth - edName2.Left - 4;
  edName2.Height:=21;
  edName2.Text:='';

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

  if Owner = frmDictRivniSES then
  begin
    if frmDictRivniSES.ActiveControl = frmDictRivniSES.btAdd then
      edName1.Text:=''
    else
      if (frmDictRivniSES.ActiveControl = frmDictRivniSES.btEdit) or
         (frmDictRivniSES.ActiveControl = frmDictRivniSES.btDelete) or
         (frmDictRivniSES.ActiveControl = frmDictRivniSES.btSelect)
      then
      begin
        edName1.Text:=frmDictRivniSES.dbg.DataSource.DataSet.FieldByName('RIVEN').AsString;
        edName2.Text:=frmDictRivniSES.dbg.DataSource.DataSet.FieldByName('DESCRIPTION').AsString;
      end;
  end;
end;

destructor TDictionaryEdit2EditFields.Destroy;
begin
  inherited Destroy;
end;

procedure TDictionaryEdit2EditFields.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caFree;

  Self:=nil;
end;

procedure TDictionaryEdit2EditFields.SaveAction(Sender: TObject);
var
  qDictEdit: TIBQuery;
begin
  if (length(trim(edName1.Text))=0) and (frmDictRivniSES.ActiveControl <> frmDictRivniSES.btDelete) then
  begin
    if lbError=nil then lbError:=TLabel.Create(self);
    with lbError do
    begin
      Parent:=self;
      Caption:='Повинно бути не пусте';
      Font.Style:=Font.Style+[fsBold];
      Font.Color:=clRed;
      AutoSize:=true;
      Left:=edName1.Left;
      Top:=edName1.Top+edName1.Height;
      exit;
    end;
  end;

  try
    qDictEdit:=TIBQuery.Create(self);
    qDictEdit.Database:=frmMain.dbAzz;

    if Owner = frmDictRivniSES then
    begin
      if  frmDictRivniSES.ActiveControl = frmDictRivniSES.btAdd then
      begin
        with qDictEdit do
        begin
          Close;
          SQL.Clear;
          SQL.Text:='insert into RIVEN_SES (RIVEN, DESCRIPTION) values (:RIVEN, :DESCRIPTION)';
          ParamByName('RIVEN').AsString:=trim(edName1.Text);
          ParamByName('DESCRIPTION').AsString:=trim(edName2.Text);
          ExecSQL;
        end;
        frmMain.trAzz.Commit;
      end
      else
      begin
        if  frmDictRivniSES.ActiveControl = frmDictRivniSES.btEdit then
        begin
          with qDictEdit do
          begin
            Close;
            SQL.Clear;
            SQL.Text:='update RIVEN_SES set RIVEN=:RIVEN, DESCRIPTION=:DESCRIPTION where KOD=:KOD';
            ParamByName('RIVEN').AsString:=trim(edName1.Text);
            ParamByName('DESCRIPTION').AsString:=trim(edName2.Text);
            ParamByName('KOD').AsInteger:=frmDictRivniSES.dbg.DataSource.DataSet.FieldByName('KOD').AsInteger;
            ExecSQL;
          end;
          frmMain.trAzz.Commit;
        end
        else
        begin
          if frmDictRivniSES.ActiveControl = frmDictRivniSES.btDelete then
          begin
            with qDictEdit do
            begin
              Close;
              SQL.Clear;
              SQL.Text:='delete from RIVEN_SES where KOD=:KOD';
              ParamByName('KOD').AsInteger:=frmDictRivniSES.dbg.DataSource.DataSet.FieldByName('KOD').AsInteger;
              ExecSQL;
            end;
            frmMain.trAzz.Commit;
          end
          else
          begin
            if  frmDictRivniSES.ActiveControl = frmDictRivniSES.btSelect then
            begin
            end;
          end;
        end;
      end;
      CancelAction(self);
      frmDictRivniSES.UpdateAction(self);
    end;
  finally
    qDictEdit.Free;
    qDictEdit:=nil;
  end;
end;

procedure TDictionaryEdit2EditFields.CancelAction(Sender: TObject);
begin
  Self.Close;
  Self:=nil;
end;

procedure TDictionaryEdit2EditFields.EditChanged(Sender: TObject);
begin
  if lbError <> nil then
  begin
    lbError.Free;
    lbError:=nil;
  end;
end;

end.
