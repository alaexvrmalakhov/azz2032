unit uDict1DropDownFilter;

interface

uses
  Forms, ExtCtrls, StdCtrls, DBGrids, Controls, Classes, DB, IBQuery; //,
//  uDictionariesEdit, uDictEdit2EdtFlds;

type
  TDictDropDownFilter = class (TForm)
    cbDropDwn: TComboBox;
    btUpdtDropDwn: TButton;
    pnl: TPanel;
    btAdd: TButton;
    btEdit: TButton;
    btDelete: TButton;
    btSelect: TButton;
    btUpdate: TButton;
    btClose: TButton;
    dbg: TDBGrid;
    dsDict: TDataSource;
    qDict: TIBQuery;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormResize(Sender: TObject);
    procedure FormCloseAction(Sender: TObject);
    procedure AddAction(Sender: TObject);
    procedure EditAction(Sender: TObject);
    procedure DeleteAction(Sender: TObject);
    procedure UpdateAction(Sender: TObject);
    procedure UpdateDictDropDownAction(Sender: TObject);
  private
    FTableName: String;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property TableName: string read FTableName write FTableName;
  end;

//var
//  frmDictionariesEdit: TDictionariesEdit;
//  frmDictionary2EditFlds: TDictionaryEdit2EditFields;

implementation

uses
  Main, IBCustomDataSet;

constructor TDictDropDownFilter.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);

  TableName:='';

  OnClose:=FormClose;
  OnResize:=FormResize;

  FormStyle:=fsMDIChild;

  if cbDropDwn = nil then cbDropDwn:=TComboBox.Create(self);
  if btUpdtDropDwn = nil then btUpdtDropDwn:=TButton.Create(self);
  if pnl = nil then pnl:=TPanel.Create(self);
  if btAdd = nil then btAdd:=TButton.Create(self);
  if btEdit = nil then btEdit:=TButton.Create(self);
  if btDelete = nil then btDelete:=TButton.Create(self);
  if btSelect = nil then btSelect:=TButton.Create(self);
  if btUpdate = nil then btUpdate:=TButton.Create(self);
  if btClose = nil then btClose:=TButton.Create(self);
  if dbg = nil then dbg:=TDBGrid.Create(self);

  cbDropDwn.OnChange:=UpdateAction;
  btUpdtDropDwn.OnClick:=UpdateDictDropDownAction;
  btAdd.OnClick:=AddAction;
  btEdit.OnClick:=EditAction;
  btDelete.OnClick:=DeleteAction;
  btUpdate.OnClick:=UpdateAction;
  btClose.OnClick:=FormCloseAction;

  pnl.Parent:=self;

  with cbDropDwn do
  begin
    Parent:=self;
    Style:=csDropDown;
  end;
  with btUpdtDropDwn do
  begin
    Parent:=self;
    Caption:='...';
  end;
  with btAdd do
  begin
    Parent:=pnl;
    Caption:='Додати';
  end;
  with btEdit do
  begin
    Parent:=pnl;
    Caption:='Змінити';
  end;
  with btDelete do
  begin
    Parent:=pnl;
    Caption:='Видалити';
  end;
  with btSelect do
  begin
    Parent:=pnl;
    Caption:='Вибрати';
  end;
  with btUpdate do
  begin
    Parent:=pnl;
    Caption:='Поновити';
  end;
  with btClose do
  begin
    Parent:=pnl;
    Caption:='Закрити';
  end;

  if dsDict=nil then dsDict:=TDataSource.Create(self);
  if qDict=nil then qDict:=TIBQuery.Create(self);
  dsDict.DataSet:=qDict;
  qDict.Database:=frmMain.dbAzz;
  dbg.DataSource:=dsDict;

  dbg.Parent:=self;
  dbg.Options:=dbg.Options+[dgRowSelect, dgAlwaysShowSelection];

  Self.UpdateDictDropDownAction(self);
  Self.cbDropDwn.Text:=frmMain.Teritory_Ministry;

  Self.UpdateAction(self);
  Self.FormResize(self);
end;

destructor TDictDropDownFilter.Destroy;
begin
  cbDropDwn := nil;
  btUpdtDropDwn := nil;
  pnl:= nil;
  btAdd := nil;
  btEdit := nil;
  btDelete := nil;
  btSelect := nil;
  btUpdate := nil;
  btClose := nil;
  dbg := nil;
  dsDict:=nil;
  qDict:=nil;

  inherited Destroy;
end;

procedure TDictDropDownFilter.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  if Sender = frmDictTeritory then
    frmDictTeritory := nil;

  Action := caFree;
end;

procedure TDictDropDownFilter.FormResize(Sender: TObject);
begin
  if btUpdtDropDwn <> nil then
    with btUpdtDropDwn do
    begin
      Width:=21;
      Height:=21;
      Left:=self.ClientWidth - Width - 4;
      Top:=4;
    end;

  if cbDropDwn <> nil then
    with cbDropDwn do
    begin
      Left:=4;
      Top:=4;
      Width:=self.ClientWidth - btUpdtDropDwn.Width - 8;
      Height:=21;
    end;

  if pnl<> nil then
    with pnl do
    begin
      Left:=Self.ClientWidth - 109;
      Top:=cbDropDwn.Top + cbDropDwn.Height + 4;
      Width:=109;
      Height:=Self.ClientHeight - pnl.Top - 4;
    end;

  if btAdd <> nil then
    with btAdd do
    begin
      Left:=4;
      Top:=4;
      Width:=101;
      Height:=25;
    end;

  if btEdit <> nil then
    with btEdit do
    begin
      Left:=4;
      Top:=btAdd.Top + btAdd.Height + 4;
      Width:=101;
      Height:=25;
    end;

  if btDelete<>nil then
    with btDelete do
    begin
      Left:=4;
      Top:=btEdit.Top + btEdit.Height + 4;
      Width:=101;
      Height:=25;
    end;

  if btDelete<>nil then
    with btDelete do
    begin
      Left:=4;
      Top:=btEdit.Top + btEdit.Height + 4;
      Width:=101;
      Height:=25;
    end;

  if btSelect<>nil then
    with btSelect do
    begin
      Left:=4;
      Top:=btDelete.Top + btDelete.Height + 4;
      Width:=101;
      Height:=25;
    end;

  if btUpdate<>nil then
    with btUpdate do
    begin
      Left:=4;
      Top:=btSelect.Top + btSelect.Height + 4;
      Width:=101;
      Height:=25;
    end;

  if btClose<>nil then
    with btClose do
    begin
      Left:=4;
      Top:=pnl.Height - 29;
      Width:=101;
      Height:=25;
    end;

  if dbg<>nil then
    with dbg do
    begin
      Left:=4;
      Top:=cbDropDwn.Top + cbDropDwn.Height + 4;
      Width:=pnl.Left - 8;
      Height:=self.ClientHeight - cbDropDwn.Height - 12;
    end;
end;

procedure TDictDropDownFilter.FormCloseAction(Sender: TObject);
begin
  self.Close;
end;

procedure TDictDropDownFilter.AddAction(Sender: TObject);
begin
{
  if TableName = 'MINISTRY' then
  begin
    if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
    if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self);
    frmDictionariesEdit.ShowModal;
    exit;
  end
  else
    if TableName = 'RIVEN_SES' then
    begin
      if frmDictionary2EditFlds <> nil then frmDictionary2EditFlds:=nil;
      if frmDictionary2EditFlds = nil then frmDictionary2EditFlds:=TDictionaryEdit2EditFields.Create(self);
      frmDictionary2EditFlds.ShowModal;
      exit;
    end;
}
end;

procedure TDictDropDownFilter.EditAction(Sender: TObject);
begin
{
  if TableName = 'MINISTRY' then
  begin
    if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
    if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self);
    frmDictionariesEdit.ShowModal;
    exit;
  end
  else
    if TableName = 'RIVEN_SES' then
    begin
      if frmDictionary2EditFlds <> nil then frmDictionary2EditFlds:=nil;
      if frmDictionary2EditFlds = nil then frmDictionary2EditFlds:=TDictionaryEdit2EditFields.Create(self);
      frmDictionary2EditFlds.ShowModal;
      exit;
    end;
}
end;

procedure TDictDropDownFilter.DeleteAction(Sender: TObject);
begin
{
  if TableName = 'MINISTRY' then
  begin
    if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
    if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self);
    frmDictionariesEdit.ShowModal;
    exit;
  end
  else
    if TableName = 'RIVEN_SES' then
    begin
      if frmDictionary2EditFlds <> nil then frmDictionary2EditFlds:=nil;
      if frmDictionary2EditFlds = nil then frmDictionary2EditFlds:=TDictionaryEdit2EditFields.Create(self);
      frmDictionary2EditFlds.ShowModal;
      exit;
    end;
}
end;

procedure TDictDropDownFilter.UpdateAction(Sender: TObject);
begin
  if TableName = 'TERITORY' then
  begin
//    UpdateDictDropDownAction(self);
    
    if qDict.Active then qDict.Active:=false;
    with dbg do
    begin
      Columns.Clear;
      Columns.Add;
      Columns[0].FieldName:='KOD';
      Columns[0].Title.Caption:='Код';
      Columns.Add;
      Columns[1].FieldName:='TERITORY';
      Columns[1].Title.Caption:='Територія';
    end;

    with qDict do
    begin
      SQL.Clear;
      SQL.Text:='';
      SQL.Text:=SQL.Text + 'select';
      SQL.Text:=SQL.Text + '  t.KOD, t.MINISTRY, m.MINISTRY, t.TERITORY';
      SQL.Text:=SQL.Text + 'from';
      SQL.Text:=SQL.Text + '  TERITORY t';
      SQL.Text:=SQL.Text + 'right join MINISTRY m on m.KOD = t.MINISTRY';
      SQL.Text:=SQL.Text + 'where';
      SQL.Text:=SQL.Text + '  m.MINISTRY=:MINISTRY';
      SQL.Text:=SQL.Text + 'order by';
      SQL.Text:=SQL.Text + '  t.TERITORY';
//        'select KOD, MINISTRY, TERITORY from TERITORY where MINISTRY=:MINISTRY order by TERITORY';
      ParamByName('MINISTRY').AsString:=cbDropDwn.Text;
      Open;
    end;
  end;
{
  if TableName = 'MINISTRY' then
  begin
    if qDict.Active then qDict.Active:=false;
    with dbg do
    begin
      Columns.Clear;
      Columns.Add;
      Columns[0].FieldName:='KOD';
      Columns[0].Title.Caption:='Код';
      Columns.Add;
      Columns[1].FieldName:='MINISTRY';
      Columns[1].Title.Caption:='Міністерство';
    end;

    with qDict do
    begin
      SQL.Clear;
      SQL.Text:='select KOD, MINISTRY from MINISTRY order by MINISTRY';
      Open;
    end;
  end
  else
  begin
    if TableName = 'RIVEN_SES' then
    begin
      if qDict.Active then qDict.Active:=false;
      with dbg do
      begin
        Columns.Clear;
        Columns.Add;
        Columns[0].FieldName:='KOD';
        Columns[0].Title.Caption:='Код';
        Columns.Add;
        Columns[1].FieldName:='RIVEN';
        Columns[1].Title.Caption:='Рівень СЕС';
        Columns.Add;
        Columns[2].FieldName:='DESCRIPTION';
        Columns[2].Title.Caption:='Докладно';
      end;

      with qDict do
      begin
        SQL.Clear;
        SQL.Text:='select KOD, RIVEN, DESCRIPTION from RIVEN_SES order by RIVEN';
        Open;
      end;
    end
  end;
}
end;

procedure TDictDropDownFilter.UpdateDictDropDownAction(Sender: TObject);
var
  q: TIBQuery;
begin
  if TableName = 'TERITORY' then
  begin
    try
      q:=TIBQuery.Create(Application);
      q.Database:=frmMain.dbAzz;
      q.SQL.Clear;
      q.SQL.Text:='select MINISTRY from MINISTRY order by MINISTRY';
      q.Open;
      q.First;
      cbDropDwn.Items.Clear;
      cbDropDwn.Text:='';
      cbDropDwn.ItemIndex:=-1;
      while not q.Eof do
      begin
        cbDropDwn.Items.Add(q.FieldByName('MINISTRY').AsString);
        q.Next;
      end;
//      cbDropDwn.Text:=frmMain.Teritory_Ministry;
    finally
      q.Free;
    end;
    UpdateAction(self);
  end;
end;

end.
