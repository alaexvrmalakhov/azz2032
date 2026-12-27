unit uDictionariesEdit;

interface

uses
  Forms, Classes, StdCtrls, IBQuery, SysUtils, Graphics, Controls, DB, DBGrids;

type
  TDictionariesEdit = class(TForm)
    lbName: TLabel;
    lbError: TLabel;
    edName: TEdit;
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

constructor TDictionariesEdit.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);

  Self.OnClose:=FormClose;
  BorderStyle:=bsDialog;
  Width:=trunc(Screen.Width/3);

  if lbName = nil then lbName:=TLabel.Create(self);
  lbName.Parent:=Self;
  if Owner = frmDictMinistry then
  begin
    Self.Caption:='Редагування міністерства';
    lbName.Caption:='Міністерство';
  end;
  lbName.Left:=4;
  lbName.Top:=12;
  lbName.AutoSize:=true;

  if edName = nil then edName:=TEdit.Create(self);
  edName.Parent:=Self;
  edName.OnChange:=EditChanged;
  edName.Left:=lbName.Left + lbName.Width + 4;
  edName.Top:=lbName.Top;
  edName.Width:= Self.ClientWidth - edName.Left - 4;
  edName.Height:=21;
  edName.Text:='';

  if btSave = nil then btSave:=TButton.Create(self);
  if btCancel = nil then btCancel:=TButton.Create(self);

  btSave.OnClick:=SaveAction;
  btCancel.OnClick:=CancelAction;
  btSave.Parent:=self;
  btSave.Caption:='Зберегти';
  btSave.Default:=true;
  btCancel.Caption:='Відмінити';
  btCancel.Cancel:=true;
  btCancel.Parent:=self;
  btSave.Width:=75;
  btSave.Height:=25;
  btSave.Top:=edName.Top + edName.Height + lbName.Height + 8;

  btCancel.Width:=75;
  btCancel.Height:=25;
  btCancel.Top:=btSave.Top;

  btSave.Left:=trunc((Self.ClientWidth - btSave.Width - btCancel.Width - 12)/2);
  btCancel.Left:=btSave.Left + btSave.Width + 8;
  self.ClientHeight:=btSave.Top + btSave.Height + 12;
  self.Position:=poScreenCenter;

  if Owner = frmDictMinistry then
  begin
    if frmDictMinistry.ActiveControl = frmDictMinistry.btAdd then
      edName.Text:=''
    else
      if (frmDictMinistry.ActiveControl = frmDictMinistry.btEdit) or
         (frmDictMinistry.ActiveControl = frmDictMinistry.btDelete) or
         (frmDictMinistry.ActiveControl = frmDictMinistry.btSelect)
      then
        edName.Text:=frmDictMinistry.dbg.DataSource.DataSet.FieldByName('MINISTRY').AsString;
  end;
end;

destructor TDictionariesEdit.Destroy;
begin
  inherited Destroy;
end;

procedure TDictionariesEdit.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caFree;

  Self:=nil;
end;

procedure TDictionariesEdit.SaveAction(Sender: TObject);
var
  qDictEdit: TIBQuery;
begin
  if length(trim(edName.Text))=0 then
  begin
    if lbError=nil then lbError:=TLabel.Create(self);
    with lbError do
    begin
      Parent:=self;
      Caption:='Повинно бути не пусте';
      Font.Style:=Font.Style+[fsBold];
      Font.Color:=clRed;
      AutoSize:=true;
      Left:=edName.Left;
      Top:=edName.Top+edName.Height;
      exit;
    end;
  end;
  
  try
    qDictEdit:=TIBQuery.Create(self);
    qDictEdit.Database:=frmMain.dbAzz;

    if Owner = frmDictMinistry then
    begin
      if  frmDictMinistry.ActiveControl = frmDictMinistry.btAdd then
      begin
        with qDictEdit do
        begin
          Close;
          SQL.Clear;
          SQL.Text:='insert into MINISTRY (MINISTRY) values (:MINISTRY)';
          ParamByName('MINISTRY').AsString:=Trim(edName.Text);
          ExecSQL;
        end;
        frmMain.trAzz.Commit;
      end
      else
      begin
        if  frmDictMinistry.ActiveControl = frmDictMinistry.btEdit then
        begin
          with qDictEdit do
          begin
            Close;
            SQL.Clear;
            SQL.Text:='update MINISTRY set MINISTRY=:MINISTRY where KOD=:KOD';
            ParamByName('MINISTRY').AsString:=Trim(edName.Text);
            ParamByName('KOD').AsInteger:=frmDictMinistry.dbg.DataSource.DataSet.FieldByName('KOD').AsInteger;
            ExecSQL;
          end;
          frmMain.trAzz.Commit;
        end
        else
        begin
          if  frmDictMinistry.ActiveControl = frmDictMinistry.btDelete then
          begin
            with qDictEdit do
            begin
              Close;
              SQL.Clear;
              SQL.Text:='delete from MINISTRY where KOD=:KOD';
              ParamByName('KOD').AsInteger:=frmDictMinistry.dbg.DataSource.DataSet.FieldByName('KOD').AsInteger;
              ExecSQL;
            end;
            frmMain.trAzz.Commit;
          end
          else
          begin
            if  frmDictMinistry.ActiveControl = frmDictMinistry.btSelect then
            begin
            end;
          end;
        end;
      end;
      CancelAction(self);
      frmDictMinistry.UpdateAction(self);
    end;
  finally
    qDictEdit.Free;
    qDictEdit:=nil;
  end;
end;

procedure TDictionariesEdit.CancelAction(Sender: TObject);
begin
  Self.Close;
  Self:=nil;
end;

procedure TDictionariesEdit.EditChanged(Sender: TObject);
begin
  if lbError <> nil then
  begin
    lbError.Free;
    lbError:=nil;
  end;
end;

end.
