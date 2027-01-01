unit uDictionaries;

interface

uses
  Forms, ExtCtrls, StdCtrls, DBGrids, Controls, Classes, DB, IBQuery, IBDatabase,
  uDictionariesEdit;

type
  TDictionaries = class (TForm)
    cbDropDwn1: TComboBox;
    cbDropDwn2: TComboBox;
    cbDropDwn3: TComboBox;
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
    procedure UpdateDictRajoniMinistryChange(Sender: TObject);
    procedure UpdateDictViddilennyMinistryChange(Sender: TObject);
    procedure UpdateDictPosadyMinistryChange(Sender: TObject);
    procedure UpdateDictViddilennyTeritoryChange(Sender: TObject);
    procedure UpdateDictPosadyTeritoryChange(Sender: TObject);
  private
    FTableName: String;

    procedure CreateMinistryForm;
    procedure CreateTeritoryForm;
    procedure CreateRajoniForm;
    procedure CreateViddilennyForm;
    procedure CreatePosadiForm;
    procedure CreateSpivrobitnikyForm;
    procedure CreateRivniSESForm;
    procedure UpdateMinistryAction;
    procedure UpdateTeritoryAction;
    procedure UpdateRajoniAction;
    procedure UpdateViddilennyAction;
    procedure UpdatePosadyAction;
    procedure UpdateRivniSESAction;
    procedure UpdateTeritoryDropDownAction;
    procedure UpdateRajoniDropDownAction;
    procedure UpdateViddilennyDropDownAction;
    procedure UpdatePosadyDropDownAction;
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

  if cbDropDwn1 = nil then cbDropDwn1:=TComboBox.Create(self);
  if btUpdtDropDwn = nil then btUpdtDropDwn:=TButton.Create(self);

  cbDropDwn1.OnChange:=UpdateAction;
  btUpdtDropDwn.OnClick:=UpdateDictDropDownAction;

  with cbDropDwn1 do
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
  Self.cbDropDwn1.Text:=frmMain.Teritory_Ministry;

  Self.UpdateAction(self);
end;

procedure TDictionaries.CreateRajoniForm;
begin
  Self.Caption:='Довідник районів';

  if cbDropDwn1 = nil then cbDropDwn1:=TComboBox.Create(self);
  if cbDropDwn2 = nil then cbDropDwn2:=TComboBox.Create(self);
  if btUpdtDropDwn = nil then btUpdtDropDwn:=TButton.Create(self);

  cbDropDwn1.OnChange:=UpdateDictRajoniMinistryChange;
  cbDropDwn2.OnChange:=UpdateAction;
  btUpdtDropDwn.OnClick:=UpdateDictDropDownAction;

  with cbDropDwn1 do
  begin
    Parent:=self;
    Style:=csDropDown;
  end;
  with cbDropDwn2 do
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
  cbDropDwn1.Text:=frmMain.Teritory_Ministry;
  cbDropDwn1.ItemIndex:=cbDropDwn1.Items.IndexOf(cbDropDwn1.Text);
  Self.UpdateAction(self);
end;

procedure TDictionaries.CreateViddilennyForm;
begin
  Self.Caption:='Довідник відділень';

  if cbDropDwn1 = nil then cbDropDwn1:=TComboBox.Create(self);
  if cbDropDwn2 = nil then cbDropDwn2:=TComboBox.Create(self);
  if cbDropDwn3 = nil then cbDropDwn3:=TComboBox.Create(self);
  if btUpdtDropDwn = nil then btUpdtDropDwn:=TButton.Create(self);

  cbDropDwn1.OnChange:=UpdateDictViddilennyMinistryChange;
  cbDropDwn2.OnChange:=UpdateDictViddilennyTeritoryChange;
  cbDropDwn3.OnChange:=UpdateAction;
  btUpdtDropDwn.OnClick:=UpdateDictDropDownAction;

  with cbDropDwn1 do
  begin
    Parent:=self;
    Style:=csDropDown;
    text:='dd1';
  end;
  with cbDropDwn2 do
  begin
    Parent:=self;
    Style:=csDropDown;
    text:='dd2';
  end;
  with cbDropDwn3 do
  begin
    Parent:=self;
    Style:=csDropDown;
    text:='dd3';
  end;
  with btUpdtDropDwn do
  begin
    Parent:=self;
    Caption:='...';
  end;

  Self.UpdateDictDropDownAction(self);
  cbDropDwn1.Text:=frmMain.Teritory_Ministry;
  cbDropDwn1.ItemIndex:=cbDropDwn1.Items.IndexOf(cbDropDwn1.Text);
  cbDropDwn2.Text:=frmMain.Teritory_Teritory;
  cbDropDwn2.ItemIndex:=cbDropDwn2.Items.IndexOf(cbDropDwn2.Text);
  cbDropDwn3.Text:=frmMain.Teritory_District;
  cbDropDwn3.ItemIndex:=cbDropDwn3.Items.IndexOf(cbDropDwn3.Text);
  Self.UpdateAction(self);
end;

procedure TDictionaries.CreatePosadiForm;
begin
  Self.Caption:='Довідник посад';

  if cbDropDwn1 = nil then cbDropDwn1:=TComboBox.Create(self);
  if cbDropDwn2 = nil then cbDropDwn2:=TComboBox.Create(self);
  if cbDropDwn3 = nil then cbDropDwn3:=TComboBox.Create(self);
  if btUpdtDropDwn = nil then btUpdtDropDwn:=TButton.Create(self);

  cbDropDwn1.OnChange:=UpdateDictPosadyMinistryChange;
  cbDropDwn2.OnChange:=UpdateDictPosadyTeritoryChange;
  cbDropDwn3.OnChange:=UpdateAction;
  btUpdtDropDwn.OnClick:=UpdateDictDropDownAction;

  with cbDropDwn1 do
  begin
    Parent:=self;
    Style:=csDropDown;
    text:='dd1';
  end;
  with cbDropDwn2 do
  begin
    Parent:=self;
    Style:=csDropDown;
    text:='dd2';
  end;
  with cbDropDwn3 do
  begin
    Parent:=self;
    Style:=csDropDown;
    text:='dd3';
  end;
  with btUpdtDropDwn do
  begin
    Parent:=self;
    Caption:='...';
  end;

  Self.UpdateDictDropDownAction(self);
  cbDropDwn1.Text:=frmMain.Teritory_Ministry;
  cbDropDwn1.ItemIndex:=cbDropDwn1.Items.IndexOf(cbDropDwn1.Text);
  cbDropDwn2.Text:=frmMain.Teritory_Teritory;
  cbDropDwn2.ItemIndex:=cbDropDwn2.Items.IndexOf(cbDropDwn2.Text);
  cbDropDwn3.Text:=frmMain.Teritory_District;
  cbDropDwn3.ItemIndex:=cbDropDwn3.Items.IndexOf(cbDropDwn3.Text);
  Self.UpdateAction(self);
end;

procedure TDictionaries.CreateSpivrobitnikyForm;
begin
  Self.Caption:='Довідник співробітників';

{
  if cbDropDwn1 = nil then cbDropDwn1:=TComboBox.Create(self);
  if cbDropDwn2 = nil then cbDropDwn2:=TComboBox.Create(self);
  if cbDropDwn3 = nil then cbDropDwn3:=TComboBox.Create(self);
  if btUpdtDropDwn = nil then btUpdtDropDwn:=TButton.Create(self);

  cbDropDwn1.OnChange:=UpdateDictPosadyMinistryChange;
  cbDropDwn2.OnChange:=UpdateDictPosadyTeritoryChange;
  cbDropDwn3.OnChange:=UpdateAction;
  btUpdtDropDwn.OnClick:=UpdateDictDropDownAction;

  with cbDropDwn1 do
  begin
    Parent:=self;
    Style:=csDropDown;
    text:='dd1';
  end;
  with cbDropDwn2 do
  begin
    Parent:=self;
    Style:=csDropDown;
    text:='dd2';
  end;
  with cbDropDwn3 do
  begin
    Parent:=self;
    Style:=csDropDown;
    text:='dd3';
  end;
  with btUpdtDropDwn do
  begin
    Parent:=self;
    Caption:='...';
  end;

  Self.UpdateDictDropDownAction(self);
  cbDropDwn1.Text:=frmMain.Teritory_Ministry;
  cbDropDwn1.ItemIndex:=cbDropDwn1.Items.IndexOf(cbDropDwn1.Text);
  cbDropDwn2.Text:=frmMain.Teritory_Teritory;
  cbDropDwn2.ItemIndex:=cbDropDwn2.Items.IndexOf(cbDropDwn2.Text);
  cbDropDwn3.Text:=frmMain.Teritory_District;
  cbDropDwn3.ItemIndex:=cbDropDwn3.Items.IndexOf(cbDropDwn3.Text);
  Self.UpdateAction(self);
}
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
    SQL.Text:=SQL.Text + '  t.KOD, t.MINISTRY as KOD_MINISTRY, t.TERITORY, m.MINISTRY as MINISTRY';
    SQL.Text:=SQL.Text + 'from';
    SQL.Text:=SQL.Text + '  TERITORY t';
    SQL.Text:=SQL.Text + 'left join MINISTRY m on m.KOD = t.MINISTRY';
    SQL.Text:=SQL.Text + 'where';
    SQL.Text:=SQL.Text + '  t.MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY)';
    SQL.Text:=SQL.Text + 'order by';
    SQL.Text:=SQL.Text + '  t.TERITORY';
    ParamByName('MINISTRY').AsString:=cbDropDwn1.Text;
    Open;
  end;
end;

procedure TDictionaries.UpdateRajoniAction;
begin
  if qDict.Active then qDict.Active:=false;
  with dbg do
  begin
    Columns.Clear;
    Columns.Add;
    Columns[0].FieldName:='KOD';
    Columns[0].Title.Caption:='Код';
    Columns.Add;
    Columns[1].FieldName:='RAJON';
    Columns[1].Title.Caption:='Район';
  end;

  with qDict do
  begin
    SQL.Clear;
    SQL.Text:='';
    SQL.Text:=SQL.Text + 'select';
    SQL.Text:=SQL.Text + '  r.KOD, r.MINISTRY as KOD_MINISTRY, r.TERITORY as KOR_TERITORY, r.RAJON as RAJON, ';
    SQL.Text:=SQL.Text + '  m.MINISTRY as MINISTRY, ';
    SQL.Text:=SQL.Text + '  t.TERITORY as TERITORY';
    SQL.Text:=SQL.Text + 'from ';
    SQL.Text:=SQL.Text + '  RAJONI r';
    SQL.Text:=SQL.Text + 'left join MINISTRY m on m.KOD = r.MINISTRY';
    SQL.Text:=SQL.Text + 'left join TERITORY t on t.KOD = r.TERITORY';
    SQL.Text:=SQL.Text + 'where';
    SQL.Text:=SQL.Text + '  r.MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY)';
    SQL.Text:=SQL.Text + '  and r.TERITORY = (select KOD from TERITORY where TERITORY = :TERITORY)';
    SQL.Text:=SQL.Text + 'order by';
    SQL.Text:=SQL.Text + '  r.RAJON';
    ParamByName('MINISTRY').AsString:=cbDropDwn1.Text;
    ParamByName('TERITORY').AsString:=cbDropDwn2.Text;
    Open;
  end;
end;

procedure TDictionaries.UpdateViddilennyAction;
begin
  if qDict.Active then qDict.Active:=false;
  with dbg do
  begin
    Columns.Clear;
    Columns.Add;
    Columns[0].FieldName:='KOD';
    Columns[0].Title.Caption:='Код';
    Columns.Add;
    Columns[1].FieldName:='NAZVAVIDDILENNY';
    Columns[1].Title.Caption:='Назва відділення';
  end;

  with qDict do
  begin
    SQL.Clear;
    SQL.Text:='';
    SQL.Text:=SQL.Text + 'select';
    SQL.Text:=SQL.Text + '  v.KOD as KOD, v.MINISTRY as KOD_MINISTRY, v.TERITORY as KOD_TERITORY, v.RAJON as KOD_RAJON,';
    SQL.Text:=SQL.Text + '  v.NAZVAVIDDILENNY as NAZVAVIDDILENNY, v.NAZVAVIDDILENNY_RV as NAZVAVIDDILENNY_RV, v.NAZVAVIDDILENNY_TV as NAZVAVIDDILENNY_TV, ';
    SQL.Text:=SQL.Text + '  m.MINISTRY as MINISTRY, t.TERITORY, r.RAJON';
    SQL.Text:=SQL.Text + 'from';
    SQL.Text:=SQL.Text + '  VIDDILENNY v';
    SQL.Text:=SQL.Text + 'left join MINISTRY m on m.KOD = v.MINISTRY';
    SQL.Text:=SQL.Text + 'left join TERITORY t on t.KOD = v.TERITORY';
    SQL.Text:=SQL.Text + 'left join RAJONI r on r.KOD = v.RAJON';
    SQL.Text:=SQL.Text + 'where';
    SQL.Text:=SQL.Text + '  v.MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY)';
    SQL.Text:=SQL.Text + '  and v.TERITORY = (select KOD from TERITORY where TERITORY = :TERITORY)';
    SQL.Text:=SQL.Text + '  and v.RAJON = (select KOD from RAJONI where RAJON = :RAJON)';
    SQL.Text:=SQL.Text + 'order by';
    SQL.Text:=SQL.Text + '  v.NAZVAVIDDILENNY';
    ParamByName('MINISTRY').AsString := cbDropDwn1.Text;
    ParamByName('TERITORY').AsString := cbDropDwn2.Text;
    ParamByName('RAJON').AsString := cbDropDwn3.Text;
    Open;
  end;
end;

procedure TDictionaries.UpdatePosadyAction;
begin
  if qDict.Active then qDict.Active:=false;
  with dbg do
  begin
    Columns.Clear;
    Columns.Add;
    Columns[0].FieldName:='KOD';
    Columns[0].Title.Caption:='Код';
    Columns.Add;
    Columns[1].FieldName:='NAZVAPOSADI';
    Columns[1].Title.Caption:='Назва посади';
  end;

  with qDict do
  begin
    SQL.Clear;
    SQL.Text:='';
    SQL.Text:=SQL.Text + 'select';
    SQL.Text:=SQL.Text + '  p.KOD as KOD, p.MINISTRY as KOD_MINISTRY, p.TERITORY as KOD_TERITORY, p.RAJON as KOD_RAJON,';
    SQL.Text:=SQL.Text + '  p.NAZVAPOSADI as NAZVAPOSADI, p.NAZVAPOSADI_RV as NAZVAPOSADI_RV, p.NAZVAPOSADI_TV as NAZVAPOSADI_TV, ';
    SQL.Text:=SQL.Text + '  m.MINISTRY as MINISTRY, t.TERITORY, r.RAJON';
    SQL.Text:=SQL.Text + 'from';
    SQL.Text:=SQL.Text + '  POSADI p';
    SQL.Text:=SQL.Text + 'left join MINISTRY m on m.KOD = p.MINISTRY';
    SQL.Text:=SQL.Text + 'left join TERITORY t on t.KOD = p.TERITORY';
    SQL.Text:=SQL.Text + 'left join RAJONI r on r.KOD = p.RAJON';
    SQL.Text:=SQL.Text + 'where';
    SQL.Text:=SQL.Text + '  p.MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY)';
    SQL.Text:=SQL.Text + '  and p.TERITORY = (select KOD from TERITORY where TERITORY = :TERITORY)';
    SQL.Text:=SQL.Text + '  and p.RAJON = (select KOD from RAJONI where RAJON = :RAJON)';
    SQL.Text:=SQL.Text + 'order by';
    SQL.Text:=SQL.Text + '  p.NAZVAPOSADI';
    ParamByName('MINISTRY').AsString := cbDropDwn1.Text;
    ParamByName('TERITORY').AsString := cbDropDwn2.Text;
    ParamByName('RAJON').AsString := cbDropDwn3.Text;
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
  if cbDropDwn1 <> nil then
  begin
    try
      q:=TIBQuery.Create(Application);
      q.Database:=frmMain.dbAzz;
      q.SQL.Clear;
      q.SQL.Text:='select MINISTRY from MINISTRY order by MINISTRY';
      q.Open;
      q.First;
      cbDropDwn1.Items.Clear;
      cbDropDwn1.Text:='';
      cbDropDwn1.ItemIndex:=-1;
      while not q.Eof do
      begin
        cbDropDwn1.Items.Add(q.FieldByName('MINISTRY').AsString);
        q.Next;
      end;
    finally
      q.Free;
    end;
    UpdateAction(self);
  end;
end;

procedure TDictionaries.UpdateRajoniDropDownAction;
var
  q: TIBQuery;
begin
  if cbDropDwn1 <> nil then
  begin
    try
      q:=TIBQuery.Create(Application);
      q.Database:=frmMain.dbAzz;
      q.SQL.Clear;
      q.SQL.Text:='select KOD, MINISTRY from MINISTRY order by MINISTRY';
      q.Open;
      q.First;
      cbDropDwn1.Items.Clear;
      cbDropDwn1.Text:='';
      cbDropDwn1.ItemIndex:=-1;
      while not q.Eof do
      begin
        cbDropDwn1.Items.Add(q.FieldByName('MINISTRY').AsString);
        q.Next;
      end;

      cbDropDwn1.Text:=frmMain.Teritory_Ministry;
      cbDropDwn1.ItemIndex:=cbDropDwn1.Items.IndexOf(cbDropDwn1.Text);
      if cbDropDwn1.ItemIndex = -1 then cbDropDwn1.Text:='';
    finally
      q.Free;
    end;
    UpdateDictRajoniMinistryChange(self);
  end;
end;

procedure TDictionaries.UpdateViddilennyDropDownAction;
var
  q: TIBQuery;
begin
  if cbDropDwn1 <> nil then
  begin
    try
      q:=TIBQuery.Create(Application);
      q.Database:=frmMain.dbAzz;
      q.SQL.Clear;
      q.SQL.Text:='select KOD, MINISTRY from MINISTRY order by MINISTRY';
      q.Open;
      q.First;
      cbDropDwn1.Items.Clear;
      cbDropDwn1.Text:='';
      cbDropDwn1.ItemIndex:=-1;
      while not q.Eof do
      begin
        cbDropDwn1.Items.Add(q.FieldByName('MINISTRY').AsString);
        q.Next;
      end;

      cbDropDwn1.Text:=frmMain.Teritory_Ministry;
      cbDropDwn1.ItemIndex:=cbDropDwn1.Items.IndexOf(cbDropDwn1.Text);
      if cbDropDwn1.ItemIndex = -1 then cbDropDwn1.Text:='';
    finally
      q.Free;
    end;
    UpdateDictViddilennyMinistryChange(self);
  end;
end;

procedure TDictionaries.UpdatePosadyDropDownAction;
var
  q: TIBQuery;
begin
  if cbDropDwn1 <> nil then
  begin
    try
      q:=TIBQuery.Create(Application);
      q.Database:=frmMain.dbAzz;
      q.SQL.Clear;
      q.SQL.Text:='select KOD, MINISTRY from MINISTRY order by MINISTRY';
      q.Open;
      q.First;
      cbDropDwn1.Items.Clear;
      cbDropDwn1.Text:='';
      cbDropDwn1.ItemIndex:=-1;
      while not q.Eof do
      begin
        cbDropDwn1.Items.Add(q.FieldByName('MINISTRY').AsString);
        q.Next;
      end;

      cbDropDwn1.Text:=frmMain.Teritory_Ministry;
      cbDropDwn1.ItemIndex:=cbDropDwn1.Items.IndexOf(cbDropDwn1.Text);
      if cbDropDwn1.ItemIndex = -1 then cbDropDwn1.Text:='';
    finally
      q.Free;
    end;
    UpdateDictPosadyMinistryChange(self);
  end;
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
        if Self.TableName = 'RAJONI' then CreateRajoniForm
        else
          if Self.TableName = 'VIDDILENNY' then CreateViddilennyForm
          else
            if Self.TableName = 'POSADI' then CreatePosadiForm
            else
              if Self.TableName = 'SPIVROBITNIKI' then CreateSpivrobitnikyForm;
  Self.FormResize(self);

  FormStyle:=fsMDIChild;
end;

destructor TDictionaries.Destroy;
begin
  cbDropDwn1 := nil;
  cbDropDwn2 := nil;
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
  if Sender = frmDictMinistry then frmDictMinistry:=nil;
  if Sender = frmDictTeritory then frmDictTeritory:=nil;
  if Sender = frmDictRivniSES then frmDictRivniSES:=nil;
  if Sender = frmDictRajoni then frmDictRajoni:=nil;

  Action := caFree;
end;

procedure TDictionaries.FormResize(Sender: TObject);
begin
  if Self.TableName = 'MINISTRY' then
  begin
    if btAdd <> nil then
      with btAdd do
      begin
        Width:=101;
        Height:=25;
        Left:=self.ClientWidth - Width - 4;
        Top:=4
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
        Top:=self.ClientHeight - Height - 4
      end;

    if dbg<>nil then
      with dbg do
      begin
        Left:=4;
        Width:=btAdd.Left - 8;
        Top:=4;
        Height:=self.ClientHeight-8;
        if Columns.Count > 0 then
          Columns[1].Width:=Width - Columns[0].Width - 8;
      end;
  end;

  if Self.TableName = 'RIVEN_SES' then
  begin
    if btAdd <> nil then
      with btAdd do
      begin
        Width:=101;
        Height:=25;
        Left:=self.ClientWidth - Width - 4;
        Top:=4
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
        Top:=self.ClientHeight - Height - 4
      end;

    if dbg<>nil then
      with dbg do
      begin
        Left:=4;
        Width:=btAdd.Left - 8;
        Top:=4;
        Height:=self.ClientHeight-8;
        if Columns.Count > 0 then
        begin
          Columns[1].Width:=trunc((Width - Columns[0].Width)/3);
          Columns[2].Width:=trunc((Width - Columns[0].Width)*2/3)-8;
        end;
      end;
  end;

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

    if cbDropDwn1 <> nil then
      with cbDropDwn1 do
      begin
        Left:=4;
        Top:=4;
        Width:=self.ClientWidth - btUpdtDropDwn.Width - 8;
        Height:=21;
      end;

    if btAdd <> nil then
      with btAdd do
      begin
        Width:=101;
        Height:=25;
        Left:=self.ClientWidth - Width - 4;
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
        Top:=Self.ClientHeight - 29;
      end;

    if dbg<>nil then
      with dbg do
      begin
        Left:=4;
        Width:=btAdd.Left - 8;
        Top:=cbDropDwn1.Top + cbDropDwn1.Height + 4;
        Height:=self.ClientHeight - cbDropDwn1.Height - 12;
        if (qDict <> nil) and (qDict.Active) then
          if Columns.Count > 0 then
            Columns[1].Width:=Width - Columns[0].Width - 8;
      end;
  end;

  if Self.TableName = 'RAJONI' then
  begin
    if btUpdtDropDwn <> nil then
      with btUpdtDropDwn do
      begin
        Width:=21;
        Height:=21;
        Left:=self.ClientWidth - Width - 4;
        Top:=4;
      end;

    if cbDropDwn1 <> nil then
      with cbDropDwn1 do
      begin
        Left:=4;
        Top:=4;
        Width:=trunc((self.ClientWidth - btUpdtDropDwn.Width)/2) - 8;
        Height:=21;
      end;

    if cbDropDwn2 <> nil then
      with cbDropDwn2 do
      begin
        Left:=cbDropDwn1.Left + cbDropDwn1.Width + 4;
        Top:=4;
        Width:=trunc((self.ClientWidth - btUpdtDropDwn.Width)/2) - 8;
        Height:=21;
      end;

    if btAdd <> nil then
      with btAdd do
      begin
        Width:=101;
        Height:=25;
        Left:=self.ClientWidth - Width - 4;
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
        Top:=Self.ClientHeight - 29;
      end;

    if dbg<>nil then
      with dbg do
      begin
        Left:=4;
        Width:=btAdd.Left - 8;
        Top:=cbDropDwn1.Top + cbDropDwn1.Height + 4;
        Height:=self.ClientHeight - cbDropDwn1.Height - 12;
        if (qDict <> nil) and (qDict.Active) then
          if Columns.Count > 0 then
            Columns[1].Width:=Width - Columns[0].Width - 8;
      end;
  end;

  if Self.TableName = 'VIDDILENNY' then
  begin
    if btUpdtDropDwn <> nil then
      with btUpdtDropDwn do
      begin
        Width:=21;
        Height:=21;
        Left:=self.ClientWidth - Width - 4;
        Top:=4;
      end;

    if cbDropDwn1 <> nil then
      with cbDropDwn1 do
      begin
        Left:=4;
        Top:=4;
        Width:=trunc((self.ClientWidth - btUpdtDropDwn.Width)/3) - 8;
        Height:=21;
      end;

    if cbDropDwn2 <> nil then
      with cbDropDwn2 do
      begin
        Left:=cbDropDwn1.Left + cbDropDwn1.Width + 4;
        Top:=4;
        Width:=trunc((self.ClientWidth - btUpdtDropDwn.Width)/3) - 8;
        Height:=21;
      end;

    if cbDropDwn3 <> nil then
      with cbDropDwn3 do
      begin
        Left:=cbDropDwn2.Left + cbDropDwn2.Width + 4;
        Top:=4;
        Width:=trunc((self.ClientWidth - btUpdtDropDwn.Width)/3) - 8;
        Height:=21;
      end;

    if btAdd <> nil then
      with btAdd do
      begin
        Width:=101;
        Height:=25;
        Left:=self.ClientWidth - Width - 4;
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
        Top:=Self.ClientHeight - 29;
      end;

    if dbg<>nil then
      with dbg do
      begin
        Left:=4;
        Width:=btAdd.Left - 8;
        Top:=cbDropDwn1.Top + cbDropDwn1.Height + 4;
        Height:=self.ClientHeight - cbDropDwn1.Height - 12;
        if (qDict <> nil) and (qDict.Active) then
          if Columns.Count > 0 then
            Columns[1].Width:=Width - Columns[0].Width - 8;
      end;
  end;

  if Self.TableName = 'POSADI' then
  begin
    if btUpdtDropDwn <> nil then
      with btUpdtDropDwn do
      begin
        Width:=21;
        Height:=21;
        Left:=self.ClientWidth - Width - 4;
        Top:=4;
      end;

    if cbDropDwn1 <> nil then
      with cbDropDwn1 do
      begin
        Left:=4;
        Top:=4;
        Width:=trunc((self.ClientWidth - btUpdtDropDwn.Width)/3) - 8;
        Height:=21;
      end;

    if cbDropDwn2 <> nil then
      with cbDropDwn2 do
      begin
        Left:=cbDropDwn1.Left + cbDropDwn1.Width + 4;
        Top:=4;
        Width:=trunc((self.ClientWidth - btUpdtDropDwn.Width)/3) - 8;
        Height:=21;
      end;

    if cbDropDwn3 <> nil then
      with cbDropDwn3 do
      begin
        Left:=cbDropDwn2.Left + cbDropDwn2.Width + 4;
        Top:=4;
        Width:=trunc((self.ClientWidth - btUpdtDropDwn.Width)/3) - 8;
        Height:=21;
      end;

    if btAdd <> nil then
      with btAdd do
      begin
        Width:=101;
        Height:=25;
        Left:=self.ClientWidth - Width - 4;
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
        Top:=Self.ClientHeight - 29;
      end;

    if dbg<>nil then
      with dbg do
      begin
        Left:=4;
        Width:=btAdd.Left - 8;
        Top:=cbDropDwn1.Top + cbDropDwn1.Height + 4;
        Height:=self.ClientHeight - cbDropDwn1.Height - 12;
        if (qDict <> nil) and (qDict.Active) then
          if Columns.Count > 0 then
            Columns[1].Width:=Width - Columns[0].Width - 8;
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
      end
      else
        if TableName = 'RAJONI' then
        begin
          if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
          if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, true);
          frmDictionariesEdit.TableName:=TableName;
          frmDictionariesEdit.ShowModal;
          exit;
        end
        else
          if TableName = 'VIDDILENNY' then
          begin
            if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
            if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, true);
            frmDictionariesEdit.TableName:=TableName;
            frmDictionariesEdit.ShowModal;
            exit;
          end
          else
            if TableName = 'POSADI' then
            begin
              if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
              if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, true);
              frmDictionariesEdit.TableName:=TableName;
              frmDictionariesEdit.ShowModal;
              exit;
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
      end
      else
        if TableName = 'RAJONI' then
        begin
          if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
          if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, true);
          frmDictionariesEdit.TableName:=TableName;
          frmDictionariesEdit.ShowModal;
          exit;
        end
        else
          if TableName = 'VIDDILENNY' then
          begin
            if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
            if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, true);
            frmDictionariesEdit.TableName:=TableName;
            frmDictionariesEdit.ShowModal;
            exit;
          end
          else
            if TableName = 'POSADI' then
            begin
              if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
              if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, true);
              frmDictionariesEdit.TableName:=TableName;
              frmDictionariesEdit.ShowModal;
              exit;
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
      end
      else
        if TableName = 'RAJONI' then
        begin
          if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
          if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, false);
          frmDictionariesEdit.TableName:=TableName;
          frmDictionariesEdit.ShowModal;
          exit;
        end
        else
          if TableName = 'VIDDILENNY' then
          begin
            if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
            if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, false);
            frmDictionariesEdit.TableName:=TableName;
            frmDictionariesEdit.ShowModal;
            exit;
          end
          else
            if TableName = 'POSADI' then
            begin
              if frmDictionariesEdit <> nil then frmDictionariesEdit:=nil;
              if frmDictionariesEdit = nil then frmDictionariesEdit:=TDictionariesEdit.Create(self, Self.TableName, false);
              frmDictionariesEdit.TableName:=TableName;
              frmDictionariesEdit.ShowModal;
              exit;
            end;
end;

procedure TDictionaries.UpdateAction(Sender: TObject);
begin
  if TableName = 'MINISTRY' then UpdateMinistryAction
  else
    if TableName = 'TERITORY' then UpdateTeritoryAction
    else
      if TableName = 'RIVEN_SES' then UpdateRivniSESAction
      else
        if TableName = 'RAJONI' then UpdateRajoniAction
        else
          if TableName = 'VIDDILENNY' then UpdateViddilennyAction
          else
            if TableName = 'POSADI' then UpdatePosadyAction;
  FormResize(self);
end;

procedure TDictionaries.UpdateDictDropDownAction(Sender: TObject);
begin
  if Self.TableName = 'TERITORY' then UpdateTeritoryDropDownAction
  else
    if Self.TableName = 'RAJONI' then UpdateRajoniDropDownAction
    else
      if Self.TableName = 'VIDDILENNY' then UpdateViddilennyDropDownAction
      else
        if Self.TableName = 'POSADI' then UpdatePosadyDropDownAction
end;

procedure TDictionaries.UpdateDictRajoniMinistryChange(Sender: TObject);
var
  q: TIBQuery;
begin
  if cbDropDwn2 <> nil then
  begin
    try
      q:=TIBQuery.Create(Application);
      q.Database:=frmMain.dbAzz;

      q.SQL.Clear;
      q.SQL.Text:='select TERITORY from TERITORY where MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY) order by TERITORY';
      q.ParamByName('MINISTRY').AsString:=cbDropDwn1.Text;
      q.Open;
      cbDropDwn2.Items.Clear;
      cbDropDwn2.ItemIndex:=-1;
      cbDropDwn2.Text:='';
      while not q.Eof do
      begin
        cbDropDwn2.Items.Add(q.FieldByName('TERITORY').AsString);
        q.Next;
      end;
    finally
      q.Free;
    end;
  end;
  cbDropDwn2.Text:=frmMain.Teritory_Teritory;
  cbDropDwn2.ItemIndex:=cbDropDwn2.Items.IndexOf(cbDropDwn2.Text);
  if cbDropDwn2.ItemIndex = -1 then cbDropDwn2.Text:='';

  UpdateAction(self);
end;

procedure TDictionaries.UpdateDictViddilennyMinistryChange(Sender: TObject);
var
  q: TIBQuery;
begin
  if cbDropDwn2 <> nil then
  begin
    try
      q:=TIBQuery.Create(Application);
      q.Database:=frmMain.dbAzz;

      q.SQL.Clear;
      q.SQL.Text:='select TERITORY from TERITORY where MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY) order by TERITORY';
      q.ParamByName('MINISTRY').AsString:=cbDropDwn1.Text;
      q.Open;
      cbDropDwn2.Items.Clear;
      cbDropDwn2.ItemIndex:=-1;
      cbDropDwn2.Text:='';
      while not q.Eof do
      begin
        cbDropDwn2.Items.Add(q.FieldByName('TERITORY').AsString);
        q.Next;
      end;
    finally
      q.Free;
    end;
  end;
  cbDropDwn2.Text:=frmMain.Teritory_Teritory;
  cbDropDwn2.ItemIndex:=cbDropDwn2.Items.IndexOf(cbDropDwn2.Text);
  if cbDropDwn2.ItemIndex = -1 then cbDropDwn2.Text:='';

  UpdateDictViddilennyTeritoryChange(self);
end;

procedure TDictionaries.UpdateDictPosadyMinistryChange(Sender: TObject);
var
  q: TIBQuery;
begin
  if cbDropDwn2 <> nil then
  begin
    try
      q:=TIBQuery.Create(Application);
      q.Database:=frmMain.dbAzz;

      q.SQL.Clear;
      q.SQL.Text:='select TERITORY from TERITORY where MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY) order by TERITORY';
      q.ParamByName('MINISTRY').AsString:=cbDropDwn1.Text;
      q.Open;
      cbDropDwn2.Items.Clear;
      cbDropDwn2.ItemIndex:=-1;
      cbDropDwn2.Text:='';
      while not q.Eof do
      begin
        cbDropDwn2.Items.Add(q.FieldByName('TERITORY').AsString);
        q.Next;
      end;
    finally
      q.Free;
    end;
  end;

  cbDropDwn2.Text:=frmMain.Teritory_Teritory;
  cbDropDwn2.ItemIndex:=cbDropDwn2.Items.IndexOf(cbDropDwn2.Text);
  if cbDropDwn2.ItemIndex = -1 then cbDropDwn2.Text:='';

  UpdateDictPosadyTeritoryChange(self);
end;

procedure TDictionaries.UpdateDictViddilennyTeritoryChange(Sender: TObject);
var
  q: TIBQuery;
begin
  if cbDropDwn3 <> nil then
  begin
    try
      q:=TIBQuery.Create(Application);
      q.Database:=frmMain.dbAzz;

      q.SQL.Clear;
      q.SQL.Text:='select RAJON from RAJONI where TERITORY = (select KOD from TERITORY where TERITORY = :TERITORY) order by RAJON';
      q.ParamByName('TERITORY').AsString:=cbDropDwn2.Text;
      q.Open;
      cbDropDwn3.Items.Clear;
      cbDropDwn3.ItemIndex:=-1;
      cbDropDwn3.Text:='';
      while not q.Eof do
      begin
        cbDropDwn3.Items.Add(q.FieldByName('RAJON').AsString);
        q.Next;
      end;
    finally
      q.Free;
    end;
  end;
  cbDropDwn3.Text:=frmMain.Teritory_District;
  cbDropDwn3.ItemIndex:=cbDropDwn3.Items.IndexOf(cbDropDwn3.Text);
  if cbDropDwn3.ItemIndex = -1 then cbDropDwn3.Text:='';

  UpdateAction(self);
end;

procedure TDictionaries.UpdateDictPosadyTeritoryChange(Sender: TObject);
var
  q: TIBQuery;
begin
  if cbDropDwn3 <> nil then
  begin
    try
      q:=TIBQuery.Create(Application);
      q.Database:=frmMain.dbAzz;

      q.SQL.Clear;
      q.SQL.Text:='select RAJON from RAJONI where TERITORY = (select KOD from TERITORY where TERITORY = :TERITORY) order by RAJON';
      q.ParamByName('TERITORY').AsString:=cbDropDwn2.Text;
      q.Open;
      cbDropDwn3.Items.Clear;
      cbDropDwn3.ItemIndex:=-1;
      cbDropDwn3.Text:='';
      while not q.Eof do
      begin
        cbDropDwn3.Items.Add(q.FieldByName('RAJON').AsString);
        q.Next;
      end;
    finally
      q.Free;
    end;
  end;
  cbDropDwn3.Text:=frmMain.Teritory_District;
  cbDropDwn3.ItemIndex:=cbDropDwn3.Items.IndexOf(cbDropDwn3.Text);
  if cbDropDwn3.ItemIndex = -1 then cbDropDwn3.Text:='';

  UpdateAction(self);
end;

end.
