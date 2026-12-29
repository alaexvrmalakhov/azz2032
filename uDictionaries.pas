unit uDictionaries;

interface

uses
  Forms, ExtCtrls, StdCtrls, DBGrids, Controls, Classes, DB, IBQuery, IBDatabase,
  uDictionariesEdit;

type
  TDictionaries = class (TForm)
    cbDropDwn: TComboBox;
    btUpdtDropDwn: TButton;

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

    procedure CreateMinistryForm;
    procedure CreateTeritoryForm;
    procedure CreateRivniSESForm;
    procedure UpdateMinistryAction;
    procedure UpdateTeritoryAction;
    procedure UpdateRivniSESAction;
    procedure UpdateTeritoryDropDownAction;
  public
    constructor Create(AOwner: TComponent; ATableName: String);
    destructor Destroy; override;

    property TableName: string read FTableName write FTableName;
  end;

var
  frmDictionariesEdit: TDictionariesEdit;

implementation

uses
  Main;

procedure TDictionaries.CreateMinistryForm;
begin
  Self.Caption:='Довідник міністерств';
  Self.UpdateAction(self);
end;

procedure TDictionaries.CreateTeritoryForm;
begin
  Self.Caption:='Довідник територій';

  if cbDropDwn = nil then cbDropDwn:=TComboBox.Create(self);
  if btUpdtDropDwn = nil then btUpdtDropDwn:=TButton.Create(self);

  cbDropDwn.OnChange:=UpdateAction;
  btUpdtDropDwn.OnClick:=UpdateDictDropDownAction;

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

  Self.UpdateDictDropDownAction(self);
  Self.cbDropDwn.Text:=frmMain.Teritory_Ministry;

  Self.UpdateAction(self);
end;

procedure TDictionaries.CreateRivniSESForm;
begin
  Self.Caption:='Довідник рівнів СЕС';
  Self.UpdateAction(self);
end;

procedure TDictionaries.UpdateMinistryAction;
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
end;

procedure TDictionaries.UpdateTeritoryAction;
begin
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
    SQL.Text:=SQL.Text + '  t.KOD as KOD, t.MINISTRY as KOD_MINISTRY, m.MINISTRY as MINISTRY, t.TERITORY';
    SQL.Text:=SQL.Text + 'from';
    SQL.Text:=SQL.Text + '  TERITORY t';
    SQL.Text:=SQL.Text + 'right join MINISTRY m on m.KOD = t.MINISTRY';
    SQL.Text:=SQL.Text + 'where';
    SQL.Text:=SQL.Text + '  m.MINISTRY=:MINISTRY';
    SQL.Text:=SQL.Text + 'order by';
    SQL.Text:=SQL.Text + '  t.TERITORY';
    ParamByName('MINISTRY').AsString:=cbDropDwn.Text;
    Open;
  end;
end;

procedure TDictionaries.UpdateRivniSESAction;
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
end;

procedure TDictionaries.UpdateTeritoryDropDownAction;
var
  q: TIBQuery;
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
  finally
    q.Free;
  end;
  UpdateAction(self);
end;

constructor TDictionaries.Create(AOwner: TComponent; ATableName: String);
begin
  inherited CreateNew(AOwner);

  TableName:=ATableName;

  OnClose:=FormClose;
  OnResize:=FormResize;

  if btAdd = nil then btAdd:=TButton.Create(self);
  if btEdit = nil then btEdit:=TButton.Create(self);
  if btDelete = nil then btDelete:=TButton.Create(self);
  if btSelect = nil then btSelect:=TButton.Create(self);
  if btUpdate = nil then btUpdate:=TButton.Create(self);
  if btClose = nil then btClose:=TButton.Create(self);
  if dbg = nil then dbg:=TDBGrid.Create(self);

  btAdd.OnClick:=AddAction;
  btEdit.OnClick:=EditAction;
  btDelete.OnClick:=DeleteAction;
  btUpdate.OnClick:=UpdateAction;
  btClose.OnClick:=FormCloseAction;

  with btAdd do
  begin
    Parent:=self;
    Caption:='Додати';
  end;
  with btEdit do
  begin
    Parent:=self;
    Caption:='Змінити';
  end;
  with btDelete do
  begin
    Parent:=self;
    Caption:='Видалити';
  end;
  with btSelect do
  begin
    Parent:=self;
    Caption:='Вибрати';
  end;
  with btUpdate do
  begin
    Parent:=self;
    Caption:='Поновити';
  end;
  with btClose do
  begin
    Parent:=self;
    Caption:='Закрити';
  end;

  if dsDict=nil then dsDict:=TDataSource.Create(self);
  if qDict=nil then qDict:=TIBQuery.Create(self);
  dsDict.DataSet:=qDict;
  qDict.Database:=frmMain.dbAzz;
  dbg.DataSource:=dsDict;

  dbg.Parent:=self;
  dbg.Options:=dbg.Options+[dgRowSelect, dgAlwaysShowSelection];

  if Self.TableName = 'MINISTRY' then CreateMinistryForm
  else
    if Self.TableName = 'TERITORY' then CreateTeritoryForm
    else
      if Self.TableName = 'RIVEN_SES' then CreateRivniSESForm
      else
        if Self.TableName = 'RAJONI' then
begin
end;

  Self.FormResize(self);

  FormStyle:=fsMDIChild;
end;

destructor TDictionaries.Destroy;
begin
  cbDropDwn := nil;
  btUpdtDropDwn := nil;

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

procedure TDictionaries.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  if Sender = frmDictMinistry then
    frmDictMinistry := nil;

  if Sender = frmDictTeritory then
    frmDictTeritory := nil;

  if Sender = frmDictRivniSES then
    frmDictRivniSES := nil;

  Action := caFree;
end;

procedure TDictionaries.FormResize(Sender: TObject);
begin
  if Self.TableName = 'TERITORY' then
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
  end;

  if btAdd <> nil then
    with btAdd do
    begin
      Width:=101;
      Height:=25;
      Left:=self.ClientWidth - Width - 4;
      if (Self.TableName = 'MINISTRY') or (Self.TableName = 'RIVEN_SES') then
        Top:=4
      else
        if Self.TableName = 'TERITORY' then
          Top:=btUpdtDropDwn.Top + btUpdtDropDwn.Height + 4;
    end;

  if btEdit <> nil then
    with btEdit do
    begin
      Width:=101;
      Height:=25;
      Left:=self.ClientWidth - Width - 4;
      Top:=btAdd.Top + btAdd.Height + 4;
    end;

  if btDelete<>nil then
    with btDelete do
    begin
      Width:=101;
      Height:=25;
      Left:=self.ClientWidth - Width - 4;
      Top:=btEdit.Top + btEdit.Height + 4;
    end;

  if btSelect<>nil then
    with btSelect do
    begin
      Width:=101;
      Height:=25;
      Left:=self.ClientWidth - Width - 4;
      Top:=btDelete.Top + btDelete.Height + 4;
    end;

  if btUpdate<>nil then
    with btUpdate do
    begin
      Width:=101;
      Height:=25;
      Left:=self.ClientWidth - Width - 4;
      Top:=btSelect.Top + btSelect.Height + 4;
    end;

  if btClose<>nil then
    with btClose do
    begin
      Width:=101;
      Height:=25;
      Left:=self.ClientWidth - Width - 4;
      if (Self.TableName = 'MINISTRY') or (Self.TableName = 'RIVEN_SES') then
        Top:=self.ClientHeight - Height - 4
      else
        if Self.TableName = 'TERITORY' then
          Top:=Self.ClientHeight - 29;
    end;

  if dbg<>nil then
    with dbg do
    begin
      Left:=4;
      Width:=btAdd.Left - 8;
      if (Self.TableName = 'MINISTRY') or (Self.TableName = 'RIVEN_SES') then
      begin
        Top:=4;
        Height:=self.ClientHeight-8;
      end
      else
        if Self.TableName = 'TERITORY' then
        begin
          Top:=cbDropDwn.Top + cbDropDwn.Height + 4;
          Height:=self.ClientHeight - cbDropDwn.Height - 12;
        end;
    end;
end;

procedure TDictionaries.FormCloseAction(Sender: TObject);
begin
  self.Close;
end;

procedure TDictionaries.AddAction(Sender: TObject);
begin
  if TableName = 'MINISTRY' then
  begin
    if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
    if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, true);
    frmDictionariesEdit.TableName:=TableName;
    frmDictionariesEdit.ShowModal;
    exit;
  end
  else
    if TableName = 'TERITORY' then
    begin
      if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
      if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, true);
      frmDictionariesEdit.TableName:=TableName;
      frmDictionariesEdit.ShowModal;
      exit;
    end
    else
      if TableName = 'RIVEN_SES' then
      begin
        if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
        if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, true);
        frmDictionariesEdit.TableName:=TableName;
        frmDictionariesEdit.ShowModal;
        exit;
{
        if frmDictionary2EditFlds <> nil then frmDictionary2EditFlds:=nil;
        if frmDictionary2EditFlds = nil then frmDictionary2EditFlds:=TDictionaryEdit2EditFields.Create(self);
        frmDictionary2EditFlds.ShowModal;
        exit;
}
      end;
end;

procedure TDictionaries.EditAction(Sender: TObject);
begin
  if TableName = 'MINISTRY' then
  begin
    if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
    if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, true);
    frmDictionariesEdit.ShowModal;
    exit;
  end
  else
    if TableName = 'TERITORY' then
    begin
      if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
      if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, true);
      frmDictionariesEdit.ShowModal;
      exit;
    end
    else
      if TableName = 'RIVEN_SES' then
      begin
        if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
        if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, true);
        frmDictionariesEdit.ShowModal;
        exit;
{
        if frmDictionary2EditFlds <> nil then frmDictionary2EditFlds:=nil;
        if frmDictionary2EditFlds = nil then frmDictionary2EditFlds:=TDictionaryEdit2EditFields.Create(self);
        frmDictionary2EditFlds.ShowModal;
        exit;
}
      end;
end;

procedure TDictionaries.DeleteAction(Sender: TObject);
begin
  if TableName = 'MINISTRY' then
  begin
    if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
    if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, false);
    frmDictionariesEdit.ShowModal;
    exit;
  end
  else
    if TableName = 'TERITORY' then
    begin
      if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
      if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, false);
      frmDictionariesEdit.ShowModal;
      exit;
    end
    else
      if TableName = 'RIVEN_SES' then
      begin
        if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
        if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, false);
        frmDictionariesEdit.ShowModal;
        exit;
{
        if frmDictionary2EditFlds <> nil then frmDictionary2EditFlds:=nil;
        if frmDictionary2EditFlds = nil then frmDictionary2EditFlds:=TDictionaryEdit2EditFields.Create(self);
        frmDictionary2EditFlds.ShowModal;
        exit;
}
      end;
end;

procedure TDictionaries.UpdateAction(Sender: TObject);
begin
  if TableName = 'MINISTRY' then UpdateMinistryAction
  else
    if TableName = 'TERITORY' then UpdateTeritoryAction
    else
      if TableName = 'RIVEN_SES' then
      begin
        UpdateRivniSESAction;
{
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
}
      end
end;

procedure TDictionaries.UpdateDictDropDownAction(Sender: TObject);
begin
  if Self.TableName = 'TERITORY' then UpdateTeritoryDropDownAction;
end;

end.
