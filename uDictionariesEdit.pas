unit uDictionariesEdit;

interface

uses
  Forms, Classes, StdCtrls, IBQuery, SysUtils, Graphics, Controls, DB, DBGrids;

type
  TValidationItem = record
    Control: TWinControl;
    ErrorLabel: TLabel;
  end;

type
  TDictionariesEdit = class(TForm)
    lbName1: TLabel;
    edName1: TEdit;
    cbName1: TComboBox;
    lbName2: TLabel;
    edName2: TEdit;
    cbName2: TComboBox;
    lbName3: TLabel;
    edName3: TEdit;
    cbName3: TComboBox;
    lbName4: TLabel;
    edName4: TEdit;
    lbName5: TLabel;
    edName5: TEdit;
    lbName6: TLabel;
    edName6: TEdit;
    btSave: TButton;
    btCancel: TButton;
  protected
    procedure FormCloseAction(Sender: TObject; var Action: TCloseAction);
    procedure SaveAction(Sender: TObject);
    procedure CancelAction(Sender: TObject);
    procedure EditChanged(Sender: TObject);
    procedure SelectDropDownValue(Sender: TObject);
  private
    FTableName: string;
    FIsEditAction: boolean;

    FValidationItems: array of TValidationItem;
    procedure RegisterValidation(AControl: TWinControl);
    function ValidateControls: Boolean;

    procedure CreateMinistryEditForm;
    procedure CreateTeritoryEditForm;
    procedure CreateRivniSESEditForm;
    procedure CreateRajoniEditForm;
    procedure CreateViddilennyEditForm;
    procedure CreatePosadyEditForm;
    procedure UpdateMinistryAction;
    procedure UpdateTeritoryAction;
    procedure UpdateRivenSESAction;
    procedure UpdateRajoniAction;
    procedure UpdateViddilennyAction;
    procedure UpdatePosadyAction;
  public
    constructor Create(AOwner: TComponent; ATableName: string; AIsEditAction: boolean);
    Destructor Destroy; override;

    property TableName: string read FTableName write FTableName;
    property IsEditAction: boolean read FIsEditAction write FIsEditAction;
  end;

implementation

uses
  Main, uDictionaries;

constructor TDictionariesEdit.Create(AOwner: TComponent; ATableName: string; AIsEditAction: boolean);
var
  q: TIBQuery;
begin
  inherited CreateNew(AOwner);

  Self.TableName:=ATableName;
  Self.IsEditAction:=AIsEditAction;

  self.BorderStyle:=bsDialog;
  Self.Width:=trunc(Screen.Width/3);
  Self.OnClose:=FormCloseAction;

  if btSave = nil then btSave:=TButton.Create(self);
  btSave.OnClick:=SaveAction;
  btSave.Parent:=self;
  btSave.Caption:='Зберегти';
  btSave.Default:=true;
  btSave.Width:=75;
  btSave.Height:=25;

  if btCancel = nil then btCancel:=TButton.Create(self);
  btCancel.OnClick:=CancelAction;
  btCancel.Parent:=self;
  btCancel.Caption:='Відмінити';
  btCancel.Cancel:=true;
  btCancel.Width:=75;
  btCancel.Height:=25;

  if Self.TableName = 'MINISTRY' then CreateMinistryEditForm
  else
    if Self.TableName = 'TERITORY' then CreateTeritoryEditForm
    else
      if Self.TableName = 'RIVEN_SES' then CreateRivniSESEditForm
      else
        if Self.TableName = 'RAJONI' then CreateRajoniEditForm
        else
          if Self.TableName = 'VIDDILENNY' then CreateViddilennyEditForm
          else
            if Self.TableName = 'POSADI' then CreatePosadyEditForm;

  self.Position:=poScreenCenter;
end;

destructor TDictionariesEdit.Destroy;
begin
  inherited Destroy;
end;

procedure TDictionariesEdit.CreateMinistryEditForm;
begin
  Self.Caption:='Редагування міністерства';

  if lbName1 = nil then lbName1:=TLabel.Create(self);
  lbName1.Parent:=Self;
  lbName1.Caption:='Міністерство';
  lbName1.Left:=4;
  lbName1.Top:=12;
  lbName1.AutoSize:=true;

  if edName1 = nil then edName1:=TEdit.Create(self);
  edName1.Parent:=Self;
  edName1.OnChange:=EditChanged;
  edName1.ReadOnly:=not IsEditAction;
  edName1.Left:=lbName1.Left + lbName1.Width + 4;
  edName1.Top:=lbName1.Top;
  edName1.Width:= Self.ClientWidth - edName1.Left - 4;
  edName1.Height:=21;
  edName1.Text:='';
  RegisterValidation(edName1);

  btSave.Left:=trunc((Self.ClientWidth - btSave.Width - btCancel.Width - 12)/2);
  btSave.Top:=edName1.Top + edName1.Height + lbName1.Height + 8;

  btCancel.Left:=btSave.Left + btSave.Width + 8;
  btCancel.Top:=btSave.Top;
  self.ClientHeight:=btSave.Top + btSave.Height + 12;

  if frmDictMinistry.ActiveControl = frmDictMinistry.btAdd then
    edName1.Text:=''
  else
    if (frmDictMinistry.ActiveControl = frmDictMinistry.btEdit) or
       (frmDictMinistry.ActiveControl = frmDictMinistry.btDelete) or
       (frmDictMinistry.ActiveControl = frmDictMinistry.btSelect)
    then
      edName1.Text:=frmDictMinistry.dbg.DataSource.DataSet.FieldByName('MINISTRY').AsString;
end;

procedure TDictionariesEdit.CreateTeritoryEditForm;
var
  q: TIBQuery;
begin
  Self.Caption:='Редагування території';

  if lbName1 = nil then lbName1:=TLabel.Create(self);
  lbName1.Parent:=self;
  lbName1.Left:=4;
  lbName1.Top:=12;
  lbName1.Caption:='Міністерство';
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

  cbName1.Text:=frmDictTeritory.cbDropDwn1.Text;
  cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);
  cbName1.Style:=csDropDown;
  if not Self.IsEditAction then
  begin
    cbName1.ItemIndex:=cbName1.Items.IndexOf(frmDictTeritory.cbDropDwn1.Text);
    cbName1.Style:=csDropDownList;
  end;
  RegisterValidation(cbName1);

  if lbName2 = nil then lbName2:=TLabel.Create(self);
  lbName2.Parent:=self;
  lbName2.Left:=4;
  lbName2.Top:=cbName1.Top + cbName1.Height + lbName1.Height + 8;
  lbName2.Caption:='Територія';
  lbName2.AutoSize:=true;

  if edName2 = nil then edName2:=TEdit.Create(self);
  edName2.Parent:=self;
  edName2.Left:=lbName2.Left + lbName2.Width + 4;
  edName2.Top:=lbName2.Top;
  edName2.Width:=self.ClientWidth - edName2.Left - 4;
  edName2.Height:=21;
  edName2.Text:='';
  edName2.ReadOnly:=not Self.IsEditAction;
  RegisterValidation(edName2);

  btSave.Top:=edName2.Top + edName2.Height + lbName2.Height + 8;
  btSave.Left:=trunc((Self.ClientWidth - btSave.Width - btCancel.Width - 12)/2);

  btCancel.Top:=btSave.Top;
  btCancel.Left:=btSave.Left + btSave.Width + 8;

  self.ClientHeight:=btSave.Top + btSave.Height + 12;
  self.Position:=poScreenCenter;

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

procedure TDictionariesEdit.CreateRivniSESEditForm;
begin
  Self.Caption:='Редагування рівня СЕС';

  if lbName1 = nil then lbName1:=TLabel.Create(self);
  lbName1.Parent:=self;
  lbName1.Left:=4;
  lbName1.Top:=12;
  lbName1.Caption:='Рівень СЕС';
  lbName1.AutoSize:=true;

  if edName1 = nil then edName1:=TEdit.Create(self);
  edName1.Parent:=self;
  edName1.OnChange:=EditChanged;
  edName1.Left:=lbName1.Left + lbName1.Width + 4;
  edName1.Top:=lbName1.Top;
  edName1.Width:=self.ClientWidth - edName1.Left - 4;
  edName1.Height:=21;
  edName1.Text:='';
  edName1.ReadOnly:=not IsEditAction;
  RegisterValidation(edName1);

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
  edName2.ReadOnly:=not IsEditAction;
  RegisterValidation(edName2);

  btSave.Top:=edName2.Top + edName2.Height + lbName2.Height + 8;
  btSave.Left:=trunc((Self.ClientWidth - btSave.Width - btCancel.Width - 12)/2);

  btCancel.Top:=btSave.Top;
  btCancel.Left:=btSave.Left + btSave.Width + 8;

  self.ClientHeight:=btSave.Top + btSave.Height + 12;
  self.Position:=poScreenCenter;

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

procedure TDictionariesEdit.CreateRajoniEditForm;
var
  q: TIBQuery;
begin
  Self.Caption:='Редагування району';

  if lbName1 = nil then lbName1:=TLabel.Create(self);
  lbName1.Parent:=self;
  lbName1.Left:=4;
  lbName1.Top:=12;
  lbName1.Caption:='Міністерство';
  lbName1.AutoSize:=true;

  if cbName1 = nil then cbName1:=TComboBox.Create(self);
  cbName1.Parent:=self;
  cbName1.OnChange:=EditChanged;
  cbName1.OnSelect:=SelectDropDownValue;
  cbName1.Left:=lbName1.Left + lbName1.Width + 4;
  cbName1.Top:=lbName1.Top;
  cbName1.Width:=self.ClientWidth - cbName1.Left - 4;
  cbName1.Height:=21;
  cbName1.Text:='';
  cbName1.ItemIndex:=-1;
  cbName1.Items.Clear;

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
  cbName1.Text:=frmDictRajoni.cbDropDwn1.Text;
  cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);
  cbName1.Style:=csDropDown;
  if not Self.IsEditAction then
  begin
    cbName1.ItemIndex:=cbName1.Items.IndexOf(frmDictRajoni.cbDropDwn1.Text);
    cbName1.Style:=csDropDownList;
  end;
  RegisterValidation(cbName1);

  if lbName2 = nil then lbName2:=TLabel.Create(self);
  lbName2.Parent:=self;
  lbName2.Left:=4;
  lbName2.Top:=cbName1.Top + cbName1.Height + lbName1.Height + 8;
  lbName2.Caption:='Територія';
  lbName2.AutoSize:=true;

  if cbName2 = nil then cbName2:=TComboBox.Create(self);
  cbName2.Parent:=self;
  cbName2.OnChange:=EditChanged;
  cbName2.Left:=lbName2.Left + lbName2.Width + 4;
  cbName2.Top:=lbName2.Top;
  cbName2.Width:=self.ClientWidth - cbName2.Left - 4;
  cbName2.Height:=21;
  cbName2.Text:='';
  cbName2.ItemIndex:=-1;
  cbName2.Items.Clear;

  try
    q:=TIBQuery.Create(self);
    q.Database:=frmMain.dbAzz;
    q.SQL.Text:='select TERITORY from TERITORY where MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY) order by MINISTRY';
    q.ParamByName('MINISTRY').AsString:=cbName1.Text;
    q.Open;
    while not q.Eof do
    begin
      cbName2.Items.Add(q.FieldByName('TERITORY').AsString);
      q.Next;
    end;
  finally
    q.Free;
    q:=nil;
  end;
  if not Self.IsEditAction then
  begin
    cbName2.ItemIndex:=cbName2.Items.IndexOf(frmDictRajoni.cbDropDwn2.Text);
    cbName2.Style:=csDropDownList;
  end;
  RegisterValidation(cbName2);

  if lbName3 = nil then lbName3:=TLabel.Create(self);
  lbName3.Parent:=self;
  lbName3.Left:=4;
  lbName3.Top:=cbName2.Top + cbName2.Height + lbName2.Height + 8;
  lbName3.Caption:='Район';
  lbName3.AutoSize:=true;

  if edName3 = nil then edName3:=TEdit.Create(self);
  edName3.Parent:=self;
  edName3.OnChange:=EditChanged;
  edName3.Left:=lbName3.Left + lbName3.Width + 4;
  edName3.Top:=lbName3.Top;
  edName3.Width:=self.ClientWidth - edName3.Left - 4;
  edName3.Height:=21;
  edName3.Text:='';
  edName3.ReadOnly:=not Self.IsEditAction;
  RegisterValidation(edName3);

  btSave.Top:=edName3.Top + edName3.Height + lbName3.Height + 8;
  btSave.Left:=trunc((Self.ClientWidth - btSave.Width - btCancel.Width - 12)/2);

  btCancel.Top:=btSave.Top;
  btCancel.Left:=btSave.Left + btSave.Width + 8;

  self.ClientHeight:=btSave.Top + btSave.Height + 12;
  self.Position:=poScreenCenter;

  if frmDictRajoni.ActiveControl = frmDictRajoni.btAdd then
  begin
    cbName1.Text:=frmMain.Teritory_Ministry;
    cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);
    cbName2.Text:=frmMain.Teritory_Teritory;
    cbName2.ItemIndex:=cbName2.Items.IndexOf(cbName2.Text);
    edName3.Text:='';
  end
  else
    if (frmDictRajoni.ActiveControl = frmDictRajoni.btEdit) or
       (frmDictRajoni.ActiveControl = frmDictRajoni.btDelete) or
       (frmDictRajoni.ActiveControl = frmDictRajoni.btSelect)
    then
    begin
      cbName1.Text:=frmDictRajoni.qDict.FieldByName('MINISTRY').AsString;
      cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);
      cbName2.Text:=frmDictRajoni.qDict.FieldByName('TERITORY').AsString;
      cbName2.ItemIndex:=cbName2.Items.IndexOf(cbName2.Text);
      edName3.Text:=frmDictRajoni.qDict.FieldByName('RAJON').AsString;
    end;
end;

procedure TDictionariesEdit.CreateViddilennyEditForm;
var
  q: TIBQuery;
begin
  Self.Caption:='Редагування відділення';

  if lbName1 = nil then lbName1:=TLabel.Create(self);
  lbName1.Parent:=self;
  lbName1.Left:=4;
  lbName1.Top:=12;
  lbName1.Caption:='Міністерство';
  lbName1.AutoSize:=true;

  if cbName1 = nil then cbName1:=TComboBox.Create(self);
  cbName1.Parent:=self;
  cbName1.OnChange:=EditChanged;
  cbName1.OnSelect:=SelectDropDownValue;
  cbName1.Left:=lbName1.Left + lbName1.Width + 4;
  cbName1.Top:=lbName1.Top;
  cbName1.Width:=self.ClientWidth - cbName1.Left - 4;
  cbName1.Height:=21;
  cbName1.Text:='';
  cbName1.ItemIndex:=-1;
  cbName1.Items.Clear;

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
  cbName1.Text:=frmDictViddilenny.cbDropDwn1.Text;
  cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);
  cbName1.Style:=csDropDown;
  if not Self.IsEditAction then
  begin
    cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);
    cbName1.Style:=csDropDownList;
  end;
  RegisterValidation(cbName1);

  if lbName2 = nil then lbName2:=TLabel.Create(self);
  lbName2.Parent:=self;
  lbName2.Left:=4;
  lbName2.Top:=cbName1.Top + cbName1.Height + lbName1.Height + 8;
  lbName2.Caption:='Територія';
  lbName2.AutoSize:=true;

  if cbName2 = nil then cbName2:=TComboBox.Create(self);
  cbName2.Parent:=self;
  cbName2.OnChange:=EditChanged;
  cbName2.OnSelect:=SelectDropDownValue;
  cbName2.Left:=lbName2.Left + lbName2.Width + 4;
  cbName2.Top:=lbName2.Top;
  cbName2.Width:=self.ClientWidth - cbName2.Left - 4;
  cbName2.Height:=21;
  cbName2.Text:='';
  cbName2.ItemIndex:=-1;
  cbName2.Items.Clear;

  try
    q:=TIBQuery.Create(self);
    q.Database:=frmMain.dbAzz;
    q.SQL.Text:='select TERITORY from TERITORY where MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY) order by MINISTRY';
    q.ParamByName('MINISTRY').AsString:=cbName1.Text;
    q.Open;
    while not q.Eof do
    begin
      cbName2.Items.Add(q.FieldByName('TERITORY').AsString);
      q.Next;
    end;
  finally
    q.Free;
    q:=nil;
  end;
  cbName2.Text:=frmDictViddilenny.cbDropDwn2.Text;
  cbName2.ItemIndex:=cbName2.Items.IndexOf(cbName2.Text);
  cbName2.Style:=csDropDown;
  if not Self.IsEditAction then
  begin
    cbName2.ItemIndex:=cbName2.Items.IndexOf(cbName2.Text);
    cbName2.Style:=csDropDownList;
  end;
  RegisterValidation(cbName2);

  if lbName3 = nil then lbName3:=TLabel.Create(self);
  lbName3.Parent:=self;
  lbName3.Left:=4;
  lbName3.Top:=cbName2.Top + cbName2.Height + lbName2.Height + 8;
  lbName3.Caption:='Район';
  lbName3.AutoSize:=true;

  if cbName3 = nil then cbName3:=TComboBox.Create(self);
  cbName3.Parent:=self;
  cbName3.OnChange:=EditChanged;
  cbName3.Left:=lbName3.Left + lbName3.Width + 4;
  cbName3.Top:=lbName3.Top;
  cbName3.Width:=self.ClientWidth - cbName3.Left - 4;
  cbName3.Height:=21;
  cbName3.Text:='';
  cbName3.ItemIndex:=-1;
  cbName3.Items.Clear;

  try
    q:=TIBQuery.Create(self);
    q.Database:=frmMain.dbAzz;
    q.SQL.Text:='';
    q.SQL.Text:=q.SQL.Text + 'select ';
    q.SQL.Text:=q.SQL.Text + '  RAJON';
    q.SQL.Text:=q.SQL.Text + 'from';
    q.SQL.Text:=q.SQL.Text + '  RAJONI';
    q.SQL.Text:=q.SQL.Text + 'where';
    q.SQL.Text:=q.SQL.Text + '  MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY)';
    q.SQL.Text:=q.SQL.Text + '  and TERITORY = (select KOD from TERITORY where TERITORY = :TERITORY)';
    q.SQL.Text:=q.SQL.Text + 'order by';
    q.SQL.Text:=q.SQL.Text + '  MINISTRY';
    q.ParamByName('MINISTRY').AsString:=cbName1.Text;
    q.ParamByName('TERITORY').AsString:=cbName2.Text;
    q.Open;
    while not q.Eof do
    begin
      cbName3.Items.Add(q.FieldByName('RAJON').AsString);
      q.Next;
    end;
  finally
    q.Free;
    q:=nil;
  end;
  cbName3.Text:=frmDictViddilenny.cbDropDwn3.Text;
  cbName3.ItemIndex:=cbName3.Items.IndexOf(cbName3.Text);
  cbName3.Style:=csDropDown;
  if not Self.IsEditAction then
  begin
    cbName3.ItemIndex:=cbName3.Items.IndexOf(cbName3.Text);
    cbName3.Style:=csDropDownList;
  end;
  RegisterValidation(cbName3);

  if lbName4 = nil then lbName4:=TLabel.Create(self);
  lbName4.Parent:=self;
  lbName4.Left:=4;
  lbName4.Top:=cbName3.Top + cbName3.Height + lbName3.Height + 8;
  lbName4.Caption:='Назва відділення';
  lbName4.AutoSize:=true;

  if edName4 = nil then edName4:=TEdit.Create(self);
  edName4.Parent:=self;
  edName4.OnChange:=EditChanged;
  edName4.Left:=lbName4.Left + lbName4.Width + 4;
  edName4.Top:=lbName4.Top;
  edName4.Width:=self.ClientWidth - edName4.Left - 4;
  edName4.Height:=21;
  edName4.Text:='';
  edName4.ReadOnly:=not Self.IsEditAction;
  RegisterValidation(edName4);

  if lbName5 = nil then lbName5:=TLabel.Create(self);
  lbName5.Parent:=self;
  lbName5.Left:=4;
  lbName5.Top:=edName4.Top + edName4.Height + lbName4.Height + 8;
  lbName5.Caption:='у родовому відмінку';
  lbName5.AutoSize:=true;

  if edName5 = nil then edName5:=TEdit.Create(self);
  edName5.Parent:=self;
  edName5.OnChange:=EditChanged;
  edName5.Left:=lbName5.Left + lbName5.Width + 4;
  edName5.Top:=lbName5.Top;
  edName5.Width:=self.ClientWidth - edName5.Left - 4;
  edName5.Height:=21;
  edName5.Text:='';
  edName5.ReadOnly:=not Self.IsEditAction;
  RegisterValidation(edName5);

  if lbName6 = nil then lbName6:=TLabel.Create(self);
  lbName6.Parent:=self;
  lbName6.Left:=4;
  lbName6.Top:=edName5.Top + edName5.Height + lbName5.Height + 8;
  lbName6.Caption:='у орудному відмінку';
  lbName6.AutoSize:=true;

  if edName6 = nil then edName6:=TEdit.Create(self);
  edName6.Parent:=self;
  edName6.OnChange:=EditChanged;
  edName6.Left:=lbName6.Left + lbName6.Width + 4;
  edName6.Top:=lbName6.Top;
  edName6.Width:=self.ClientWidth - edName6.Left - 4;
  edName6.Height:=21;
  edName6.Text:='';
  edName6.ReadOnly:=not Self.IsEditAction;
  RegisterValidation(edName6);

  btSave.Top:=edName6.Top + edName6.Height + lbName6.Height + 8;
  btSave.Left:=trunc((Self.ClientWidth - btSave.Width - btCancel.Width - 12)/2);

  btCancel.Top:=btSave.Top;
  btCancel.Left:=btSave.Left + btSave.Width + 8;

  self.ClientHeight:=btSave.Top + btSave.Height + 12;
  self.Position:=poScreenCenter;

  if frmDictViddilenny.ActiveControl = frmDictViddilenny.btAdd then
  begin
    cbName1.Text:=frmMain.Teritory_Ministry;
    cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);
    cbName2.Text:=frmMain.Teritory_Teritory;
    cbName2.ItemIndex:=cbName2.Items.IndexOf(cbName2.Text);
    cbName3.Text:=frmMain.Teritory_District;
    cbName3.ItemIndex:=cbName3.Items.IndexOf(cbName3.Text);
    edName4.Text:='';
    edName5.Text:='';
    edName6.Text:='';
  end
  else
    if (frmDictViddilenny.ActiveControl = frmDictViddilenny.btEdit) or
       (frmDictViddilenny.ActiveControl = frmDictViddilenny.btDelete) or
       (frmDictViddilenny.ActiveControl = frmDictViddilenny.btSelect)
    then
    begin
      cbName1.Text:=frmDictViddilenny.qDict.FieldByName('MINISTRY').AsString;
      cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);
      cbName2.Text:=frmDictViddilenny.qDict.FieldByName('TERITORY').AsString;
      cbName2.ItemIndex:=cbName2.Items.IndexOf(cbName2.Text);
      cbName3.Text:=frmDictViddilenny.qDict.FieldByName('RAJON').AsString;
      cbName3.ItemIndex:=cbName3.Items.IndexOf(cbName3.Text);

      edName4.Text:=frmDictViddilenny.qDict.FieldByName('NAZVAVIDDILENNY').AsString;
      edName5.Text:=frmDictViddilenny.qDict.FieldByName('NAZVAVIDDILENNY_RV').AsString;
      edName6.Text:=frmDictViddilenny.qDict.FieldByName('NAZVAVIDDILENNY_TV').AsString;
    end;
end;

procedure TDictionariesEdit.CreatePosadyEditForm;
var
  q: TIBQuery;
begin
  Self.Caption:='Редагування посади';

  if lbName1 = nil then lbName1:=TLabel.Create(self);
  lbName1.Parent:=self;
  lbName1.Left:=4;
  lbName1.Top:=12;
  lbName1.Caption:='Міністерство';
  lbName1.AutoSize:=true;

  if cbName1 = nil then cbName1:=TComboBox.Create(self);
  cbName1.Parent:=self;
  cbName1.OnChange:=EditChanged;
  cbName1.OnSelect:=SelectDropDownValue;
  cbName1.Left:=lbName1.Left + lbName1.Width + 4;
  cbName1.Top:=lbName1.Top;
  cbName1.Width:=self.ClientWidth - cbName1.Left - 4;
  cbName1.Height:=21;
  cbName1.Text:='';
  cbName1.ItemIndex:=-1;
  cbName1.Items.Clear;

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
  cbName1.Text:=frmDictPosady.cbDropDwn1.Text;
  cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);
  cbName1.Style:=csDropDown;
  if not Self.IsEditAction then
  begin
    cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);
    cbName1.Style:=csDropDownList;
  end;
  RegisterValidation(cbName1);

  if lbName2 = nil then lbName2:=TLabel.Create(self);
  lbName2.Parent:=self;
  lbName2.Left:=4;
  lbName2.Top:=cbName1.Top + cbName1.Height + lbName1.Height + 8;
  lbName2.Caption:='Територія';
  lbName2.AutoSize:=true;

  if cbName2 = nil then cbName2:=TComboBox.Create(self);
  cbName2.Parent:=self;
  cbName2.OnChange:=EditChanged;
  cbName2.OnSelect:=SelectDropDownValue;
  cbName2.Left:=lbName2.Left + lbName2.Width + 4;
  cbName2.Top:=lbName2.Top;
  cbName2.Width:=self.ClientWidth - cbName2.Left - 4;
  cbName2.Height:=21;
  cbName2.Text:='';
  cbName2.ItemIndex:=-1;
  cbName2.Items.Clear;

  try
    q:=TIBQuery.Create(self);
    q.Database:=frmMain.dbAzz;
    q.SQL.Text:='select TERITORY from TERITORY where MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY) order by MINISTRY';
    q.ParamByName('MINISTRY').AsString:=cbName1.Text;
    q.Open;
    while not q.Eof do
    begin
      cbName2.Items.Add(q.FieldByName('TERITORY').AsString);
      q.Next;
    end;
  finally
    q.Free;
    q:=nil;
  end;
  cbName2.Text:=frmDictPosady.cbDropDwn2.Text;
  cbName2.ItemIndex:=cbName2.Items.IndexOf(cbName2.Text);
  cbName2.Style:=csDropDown;
  if not Self.IsEditAction then
  begin
    cbName2.ItemIndex:=cbName2.Items.IndexOf(cbName2.Text);
    cbName2.Style:=csDropDownList;
  end;
  RegisterValidation(cbName2);

  if lbName3 = nil then lbName3:=TLabel.Create(self);
  lbName3.Parent:=self;
  lbName3.Left:=4;
  lbName3.Top:=cbName2.Top + cbName2.Height + lbName2.Height + 8;
  lbName3.Caption:='Район';
  lbName3.AutoSize:=true;

  if cbName3 = nil then cbName3:=TComboBox.Create(self);
  cbName3.Parent:=self;
  cbName3.OnChange:=EditChanged;
  cbName3.Left:=lbName3.Left + lbName3.Width + 4;
  cbName3.Top:=lbName3.Top;
  cbName3.Width:=self.ClientWidth - cbName3.Left - 4;
  cbName3.Height:=21;
  cbName3.Text:='';
  cbName3.ItemIndex:=-1;
  cbName3.Items.Clear;

  try
    q:=TIBQuery.Create(self);
    q.Database:=frmMain.dbAzz;
    q.SQL.Text:='';
    q.SQL.Text:=q.SQL.Text + 'select ';
    q.SQL.Text:=q.SQL.Text + '  RAJON';
    q.SQL.Text:=q.SQL.Text + 'from';
    q.SQL.Text:=q.SQL.Text + '  RAJONI';
    q.SQL.Text:=q.SQL.Text + 'where';
    q.SQL.Text:=q.SQL.Text + '  MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY)';
    q.SQL.Text:=q.SQL.Text + '  and TERITORY = (select KOD from TERITORY where TERITORY = :TERITORY)';
    q.SQL.Text:=q.SQL.Text + 'order by';
    q.SQL.Text:=q.SQL.Text + '  MINISTRY';
    q.ParamByName('MINISTRY').AsString:=cbName1.Text;
    q.ParamByName('TERITORY').AsString:=cbName2.Text;
    q.Open;
    while not q.Eof do
    begin
      cbName3.Items.Add(q.FieldByName('RAJON').AsString);
      q.Next;
    end;
  finally
    q.Free;
    q:=nil;
  end;
  cbName3.Text:=frmDictPosady.cbDropDwn3.Text;
  cbName3.ItemIndex:=cbName3.Items.IndexOf(cbName3.Text);
  cbName3.Style:=csDropDown;
  if not Self.IsEditAction then
  begin
    cbName3.ItemIndex:=cbName3.Items.IndexOf(cbName3.Text);
    cbName3.Style:=csDropDownList;
  end;
  RegisterValidation(cbName3);

  if lbName4 = nil then lbName4:=TLabel.Create(self);
  lbName4.Parent:=self;
  lbName4.Left:=4;
  lbName4.Top:=cbName3.Top + cbName3.Height + lbName3.Height + 8;
  lbName4.Caption:='Назва посади';
  lbName4.AutoSize:=true;

  if edName4 = nil then edName4:=TEdit.Create(self);
  edName4.Parent:=self;
  edName4.OnChange:=EditChanged;
  edName4.Left:=lbName4.Left + lbName4.Width + 4;
  edName4.Top:=lbName4.Top;
  edName4.Width:=self.ClientWidth - edName4.Left - 4;
  edName4.Height:=21;
  edName4.Text:='';
  edName4.ReadOnly:=not Self.IsEditAction;
  RegisterValidation(edName4);

  if lbName5 = nil then lbName5:=TLabel.Create(self);
  lbName5.Parent:=self;
  lbName5.Left:=4;
  lbName5.Top:=edName4.Top + edName4.Height + lbName4.Height + 8;
  lbName5.Caption:='у родовому відмінку';
  lbName5.AutoSize:=true;

  if edName5 = nil then edName5:=TEdit.Create(self);
  edName5.Parent:=self;
  edName5.OnChange:=EditChanged;
  edName5.Left:=lbName5.Left + lbName5.Width + 4;
  edName5.Top:=lbName5.Top;
  edName5.Width:=self.ClientWidth - edName5.Left - 4;
  edName5.Height:=21;
  edName5.Text:='';
  edName5.ReadOnly:=not Self.IsEditAction;
  RegisterValidation(edName5);

  if lbName6 = nil then lbName6:=TLabel.Create(self);
  lbName6.Parent:=self;
  lbName6.Left:=4;
  lbName6.Top:=edName5.Top + edName5.Height + lbName5.Height + 8;
  lbName6.Caption:='у орудному відмінку';
  lbName6.AutoSize:=true;

  if edName6 = nil then edName6:=TEdit.Create(self);
  edName6.Parent:=self;
  edName6.OnChange:=EditChanged;
  edName6.Left:=lbName6.Left + lbName6.Width + 4;
  edName6.Top:=lbName6.Top;
  edName6.Width:=self.ClientWidth - edName6.Left - 4;
  edName6.Height:=21;
  edName6.Text:='';
  edName6.ReadOnly:=not Self.IsEditAction;
  RegisterValidation(edName6);

  btSave.Top:=edName6.Top + edName6.Height + lbName6.Height + 8;
  btSave.Left:=trunc((Self.ClientWidth - btSave.Width - btCancel.Width - 12)/2);

  btCancel.Top:=btSave.Top;
  btCancel.Left:=btSave.Left + btSave.Width + 8;

  self.ClientHeight:=btSave.Top + btSave.Height + 12;
  self.Position:=poScreenCenter;

  if frmDictPosady.ActiveControl = frmDictPosady.btAdd then
  begin
    cbName1.Text:=frmMain.Teritory_Ministry;
    cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);
    cbName2.Text:=frmMain.Teritory_Teritory;
    cbName2.ItemIndex:=cbName2.Items.IndexOf(cbName2.Text);
    cbName3.Text:=frmMain.Teritory_District;
    cbName3.ItemIndex:=cbName3.Items.IndexOf(cbName3.Text);
    edName4.Text:='';
    edName5.Text:='';
    edName6.Text:='';
  end
  else
    if (frmDictPosady.ActiveControl = frmDictPosady.btEdit) or
       (frmDictPosady.ActiveControl = frmDictPosady.btDelete) or
       (frmDictPosady.ActiveControl = frmDictPosady.btSelect)
    then
    begin
      cbName1.Text:=frmDictPosady.qDict.FieldByName('MINISTRY').AsString;
      cbName1.ItemIndex:=cbName1.Items.IndexOf(cbName1.Text);
      cbName2.Text:=frmDictPosady.qDict.FieldByName('TERITORY').AsString;
      cbName2.ItemIndex:=cbName2.Items.IndexOf(cbName2.Text);
      cbName3.Text:=frmDictPosady.qDict.FieldByName('RAJON').AsString;
      cbName3.ItemIndex:=cbName3.Items.IndexOf(cbName3.Text);

      edName4.Text:=frmDictPosady.qDict.FieldByName('NAZVAPOSADI').AsString;
      edName5.Text:=frmDictPosady.qDict.FieldByName('NAZVAPOSADI_RV').AsString;
      edName6.Text:=frmDictPosady.qDict.FieldByName('NAZVAPOSADI_TV').AsString;
    end;
end;

procedure TDictionariesEdit.UpdateMinistryAction;
var
  q: TIBQuery;
begin
  try
    q:=TIBQuery.Create(self);
    q.Database:=frmMain.dbAzz;

    if  frmDictMinistry.ActiveControl = frmDictMinistry.btAdd then
    begin
      with q do
      begin
        Close;
        SQL.Clear;
        SQL.Text:='insert into MINISTRY (MINISTRY) values (:MINISTRY)';
        ParamByName('MINISTRY').AsString:=Trim(edName1.Text);
        ExecSQL;
      end;
    end
    else
    begin
      if  frmDictMinistry.ActiveControl = frmDictMinistry.btEdit then
      begin
        with q do
        begin
          Close;
          SQL.Clear;
          SQL.Text:='update MINISTRY set MINISTRY=:MINISTRY where KOD=:KOD';
          ParamByName('MINISTRY').AsString:=Trim(edName1.Text);
          ParamByName('KOD').AsInteger:=frmDictMinistry.dbg.DataSource.DataSet.FieldByName('KOD').AsInteger;
          ExecSQL;
        end;
      end
      else
      begin
        if  frmDictMinistry.ActiveControl = frmDictMinistry.btDelete then
        begin
          with q do
          begin
            Close;
            SQL.Clear;
            SQL.Text:='delete from MINISTRY where KOD=:KOD';
            ParamByName('KOD').AsInteger:=frmDictMinistry.dbg.DataSource.DataSet.FieldByName('KOD').AsInteger;
            ExecSQL;
          end;
        end
        else
        begin
          if  frmDictMinistry.ActiveControl = frmDictMinistry.btSelect then
          begin
          end;
        end;
      end;
    end;
  finally
    frmMain.trAzz.Commit;
    CancelAction(self);
    frmDictMinistry.UpdateAction(self);
    q.Free;
    q:=nil;
  end;
end;

procedure TDictionariesEdit.UpdateTeritoryAction;
var
  q: TIBQuery;
begin
  try
    if q = nil then q:=TIBQuery.Create(self);
    q.Database:=frmMain.dbAzz;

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
  finally
    frmMain.trAzz.Commit;
    CancelAction(self);
    frmDictTeritory.UpdateAction(self);
    q.Free;
    q:=nil;
  end;
end;

procedure TDictionariesEdit.UpdateRivenSESAction;
var
  q: TIBQuery;
begin
  try
    q:=TIBQuery.Create(self);
    q.Database:=frmMain.dbAzz;

    if  frmDictRivniSES.ActiveControl = frmDictRivniSES.btAdd then
    begin
      with q do
      begin
        Close;
        SQL.Clear;
        SQL.Text:='insert into RIVEN_SES (RIVEN, DESCRIPTION) values (:RIVEN, :DESCRIPTION)';
        ParamByName('RIVEN').AsString:=trim(edName1.Text);
        ParamByName('DESCRIPTION').AsString:=trim(edName2.Text);
        ExecSQL;
      end;
    end
    else
      if  frmDictRivniSES.ActiveControl = frmDictRivniSES.btEdit then
      begin
        with q do
        begin
          Close;
          SQL.Clear;
          SQL.Text:='update RIVEN_SES set RIVEN=:RIVEN, DESCRIPTION=:DESCRIPTION where KOD=:KOD';
          ParamByName('RIVEN').AsString:=trim(edName1.Text);
          ParamByName('DESCRIPTION').AsString:=trim(edName2.Text);
          ParamByName('KOD').AsInteger:=frmDictRivniSES.dbg.DataSource.DataSet.FieldByName('KOD').AsInteger;
          ExecSQL;
        end;
      end
      else
        if frmDictRivniSES.ActiveControl = frmDictRivniSES.btDelete then
        begin
          with q do
          begin
            Close;
            SQL.Clear;
            SQL.Text:='delete from RIVEN_SES where KOD=:KOD';
            ParamByName('KOD').AsInteger:=frmDictRivniSES.dbg.DataSource.DataSet.FieldByName('KOD').AsInteger;
            ExecSQL;
          end;
        end
        else
          if  frmDictRivniSES.ActiveControl = frmDictRivniSES.btSelect then
          begin
          end;
  finally
    frmMain.trAzz.Commit;

    CancelAction(self);
    frmDictRivniSES.UpdateAction(self);

    q.Free;
    q:=nil;
  end;
end;

procedure TDictionariesEdit.UpdateRajoniAction;
var
  q: TIBQuery;
begin
  try
    if q = nil then q:=TIBQuery.Create(self);
    q.Database:=frmMain.dbAzz;

    if frmDictRajoni.ActiveControl = frmDictRajoni.btAdd then
      with q do
      begin
        Close;
        SQL.Text:='';
        SQL.Text:=SQL.Text + 'insert into RAJONI';
        SQL.Text:=SQL.Text + '  (MINISTRY, TERITORY, RAJON)';
        SQL.Text:=SQL.Text + 'values';
        SQL.Text:=SQL.Text + '  ((select KOD from MINISTRY where MINISTRY = :MINISTRY),';
        SQL.Text:=SQL.Text + '             (select KOD from TERITORY where TERITORY = :TERITORY),';
        SQL.Text:=SQL.Text + '                       :RAJON';
        SQL.Text:=SQL.Text + '  )';
        ParamByName('MINISTRY').AsString:=cbName1.Text;
        ParamByName('TERITORY').AsString:=cbName2.Text;
        ParamByName('RAJON').AsString:=trim(edName3.Text);
        ExecSQL;
      end
    else
      if frmDictRajoni.ActiveControl = frmDictRajoni.btEdit then
        with q do
        begin
          Close;
          SQL.Text:='';
          SQL.Text:=SQL.Text + 'update';
          SQL.Text:=SQL.Text + '  RAJONI';
          SQL.Text:=SQL.Text + 'set';
          SQL.Text:=SQL.Text + '  MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY), ';
          SQL.Text:=SQL.Text + '  TERITORY = (select KOD from TERITORY where TERITORY = :TERITORY),';
          SQL.Text:=SQL.Text + '  RAJON = :RAJON';
          SQL.Text:=SQL.Text + 'where';
          SQL.Text:=SQL.Text + '  KOD = :KOD';
          SQL.Text:=SQL.Text + '';
          ParamByName('MINISTRY').AsString:=cbName1.Text;
          ParamByName('TERITORY').AsString:=cbName2.Text;
          ParamByName('RAJON').AsString:=trim(edName3.Text);
          ParamByName('KOD').AsInteger:=frmDictRajoni.qDict.FieldByName('KOD').AsInteger;
          ExecSQL;
        end
      else
        if frmDictRajoni.ActiveControl = frmDictRajoni.btDelete then
          with q do
          begin
            Close;
            SQL.Text:='';
            SQL.Text:=SQL.Text + 'delete from ';
            SQL.Text:=SQL.Text + '  RAJONI';
            SQL.Text:=SQL.Text + 'where';
            SQL.Text:=SQL.Text + '  KOD = :KOD';
            SQL.Text:=SQL.Text + '';
            ParamByName('KOD').AsInteger:=frmDictRajoni.qDict.FieldByName('KOD').AsInteger;
            ExecSQL;
          end;
  finally
    frmMain.trAzz.Commit;
    CancelAction(self);
    frmDictRajoni.UpdateAction(self);
    q.Free;
    q:=nil;
  end;
end;

procedure TDictionariesEdit.UpdateViddilennyAction;
var
  q: TIBQuery;
begin
  try
    if q = nil then q:=TIBQuery.Create(self);
    q.Database:=frmMain.dbAzz;

    if frmDictViddilenny.ActiveControl = frmDictViddilenny.btAdd then
      with q do
      begin
        Close;
        SQL.Text:='';
        SQL.Text:=SQL.Text + 'insert into VIDDILENNY';
        SQL.Text:=SQL.Text + '  (MINISTRY, TERITORY, RAJON, NAZVAVIDDILENNY, NAZVAVIDDILENNY_RV, NAZVAVIDDILENNY_TV)';
        SQL.Text:=SQL.Text + 'values';
        SQL.Text:=SQL.Text + '  ((select KOD from MINISTRY where MINISTRY = :MINISTRY), ';
        SQL.Text:=SQL.Text + '             (select KOD from TERITORY where TERITORY = :TERITORY and MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY)), ';
        SQL.Text:=SQL.Text + '                       (select KOD from RAJONI where TERITORY = (select KOD from TERITORY where TERITORY = :TERITORY) and (RAJON = :RAJON)), ';
        SQL.Text:=SQL.Text + '                              :NAZVAVIDDILENNY,';
        SQL.Text:=SQL.Text + '                                               :NAZVAVIDDILENNY_RV, ';
        SQL.Text:=SQL.Text + '                                                                   :NAZVAVIDDILENNY_TV';
        SQL.Text:=SQL.Text + '  )';
        SQL.Text:=SQL.Text + '';
        ParamByName('MINISTRY').AsString:=cbName1.Text;
        ParamByName('TERITORY').AsString:=cbName2.Text;
        ParamByName('RAJON').AsString:=cbName3.Text;
        ParamByName('NAZVAVIDDILENNY').AsString:=trim(edName4.Text);
        ParamByName('NAZVAVIDDILENNY_RV').AsString:=trim(edName5.Text);
        ParamByName('NAZVAVIDDILENNY_TV').AsString:=trim(edName6.Text);
        ExecSQL;
      end
    else
      if frmDictViddilenny.ActiveControl = frmDictViddilenny.btEdit then
        with q do
        begin
          Close;
          SQL.Text:='';
          SQL.Text:=SQL.Text + 'update';
          SQL.Text:=SQL.Text + '  VIDDILENNY';
          SQL.Text:=SQL.Text + 'set';
          SQL.Text:=SQL.Text + '  MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY) ';
          SQL.Text:=SQL.Text + '  , TERITORY = (select KOD from TERITORY where TERITORY = :TERITORY) ';
          SQL.Text:=SQL.Text + '  , RAJON = (select KOD from RAJONI where RAJON = :RAJON) ';
          SQL.Text:=SQL.Text + '  , NAZVAVIDDILENNY = :NAZVAVIDDILENNY ';
          SQL.Text:=SQL.Text + '  , NAZVAVIDDILENNY_RV = :NAZVAVIDDILENNY_RV ';
          SQL.Text:=SQL.Text + '  , NAZVAVIDDILENNY_TV = :NAZVAVIDDILENNY_TV';
          SQL.Text:=SQL.Text + 'where';
          SQL.Text:=SQL.Text + '  KOD = :KOD';
          SQL.Text:=SQL.Text + '';
          ParamByName('MINISTRY').AsString:=cbName1.Text;
          ParamByName('TERITORY').AsString:=cbName2.Text;
          ParamByName('RAJON').AsString:=cbName3.Text;
          ParamByName('NAZVAVIDDILENNY').AsString:=trim(edName4.Text);
          ParamByName('NAZVAVIDDILENNY_RV').AsString:=trim(edName5.Text);
          ParamByName('NAZVAVIDDILENNY_TV').AsString:=trim(edName6.Text);
          ParamByName('KOD').AsInteger:=frmDictViddilenny.qDict.FieldByName('KOD').AsInteger;
          ExecSQL;
        end
      else
        if frmDictViddilenny.ActiveControl = frmDictViddilenny.btDelete then
          with q do
          begin
            Close;
            SQL.Text:='';
            SQL.Text:=SQL.Text + 'delete from ';
            SQL.Text:=SQL.Text + '  VIDDILENNY';
            SQL.Text:=SQL.Text + 'where ';
            SQL.Text:=SQL.Text + '  KOD = :KOD';
            SQL.Text:=SQL.Text + '';
            ParamByName('KOD').AsInteger:=frmDictViddilenny.qDict.FieldByName('KOD').AsInteger;
            ExecSQL;
          end;
  finally
    frmMain.trAzz.Commit;
    CancelAction(self);
    frmDictViddilenny.UpdateAction(self);
    q.Free;
    q:=nil;
  end;
end;

procedure TDictionariesEdit.UpdatePosadyAction;
var
  q: TIBQuery;
begin
  try
    if q = nil then q:=TIBQuery.Create(self);
    q.Database:=frmMain.dbAzz;

    if frmDictPosady.ActiveControl = frmDictPosady.btAdd then
      with q do
      begin
        Close;
        SQL.Text:='';
        SQL.Text:=SQL.Text + 'insert into POSADI';
        SQL.Text:=SQL.Text + '  (MINISTRY, TERITORY, RAJON, NAZVAPOSADI, NAZVAPOSADI_RV, NAZVAPOSADI_TV)';
        SQL.Text:=SQL.Text + 'values';
        SQL.Text:=SQL.Text + '  ((select KOD from MINISTRY where MINISTRY = :MINISTRY), ';
        SQL.Text:=SQL.Text + '             (select KOD from TERITORY where TERITORY = :TERITORY and MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY)), ';
        SQL.Text:=SQL.Text + '                       (select KOD from RAJONI where TERITORY = (select KOD from TERITORY where TERITORY = :TERITORY) and (RAJON = :RAJON)), ';
        SQL.Text:=SQL.Text + '                              :NAZVAPOSADI,';
        SQL.Text:=SQL.Text + '                                               :NAZVAPOSADI_RV, ';
        SQL.Text:=SQL.Text + '                                                                   :NAZVAPOSADI_TV';
        SQL.Text:=SQL.Text + '  )';
        SQL.Text:=SQL.Text + '';
        ParamByName('MINISTRY').AsString:=cbName1.Text;
        ParamByName('TERITORY').AsString:=cbName2.Text;
        ParamByName('RAJON').AsString:=cbName3.Text;
        ParamByName('NAZVAPOSADI').AsString:=trim(edName4.Text);
        ParamByName('NAZVAPOSADI_RV').AsString:=trim(edName5.Text);
        ParamByName('NAZVAPOSADI_TV').AsString:=trim(edName6.Text);
        ExecSQL;
      end
    else
      if frmDictPosady.ActiveControl = frmDictPosady.btEdit then
        with q do
        begin
          Close;
          SQL.Text:='';
          SQL.Text:=SQL.Text + 'update';
          SQL.Text:=SQL.Text + '  POSADI';
          SQL.Text:=SQL.Text + 'set';
          SQL.Text:=SQL.Text + '  MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY) ';
          SQL.Text:=SQL.Text + '  , TERITORY = (select KOD from TERITORY where TERITORY = :TERITORY) ';
          SQL.Text:=SQL.Text + '  , RAJON = (select KOD from RAJONI where RAJON = :RAJON) ';
          SQL.Text:=SQL.Text + '  , NAZVAPOSADI = :NAZVAPOSADI ';
          SQL.Text:=SQL.Text + '  , NAZVAPOSADI_RV = :NAZVAPOSADI_RV ';
          SQL.Text:=SQL.Text + '  , NAZVAPOSADI_TV = :NAZVAPOSADI_TV';
          SQL.Text:=SQL.Text + 'where';
          SQL.Text:=SQL.Text + '  KOD = :KOD';
          SQL.Text:=SQL.Text + '';
          ParamByName('MINISTRY').AsString:=cbName1.Text;
          ParamByName('TERITORY').AsString:=cbName2.Text;
          ParamByName('RAJON').AsString:=cbName3.Text;
          ParamByName('NAZVAPOSADI').AsString:=trim(edName4.Text);
          ParamByName('NAZVAPOSADI_RV').AsString:=trim(edName5.Text);
          ParamByName('NAZVAPOSADI_TV').AsString:=trim(edName6.Text);
          ParamByName('KOD').AsInteger:=frmDictPosady.qDict.FieldByName('KOD').AsInteger;
          ExecSQL;
        end
      else
        if frmDictPosady.ActiveControl = frmDictPosady.btDelete then
          with q do
          begin
            Close;
            SQL.Text:='';
            SQL.Text:=SQL.Text + 'delete from ';
            SQL.Text:=SQL.Text + '  POSADI';
            SQL.Text:=SQL.Text + 'where ';
            SQL.Text:=SQL.Text + '  KOD = :KOD';
            SQL.Text:=SQL.Text + '';
            ParamByName('KOD').AsInteger:=frmDictPosady.qDict.FieldByName('KOD').AsInteger;
            ExecSQL;
          end;
  finally
    frmMain.trAzz.Commit;
    CancelAction(self);
    frmDictPosady.UpdateAction(self);
    q.Free;
    q:=nil;
  end;
end;

procedure TDictionariesEdit.FormCloseAction(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caFree;

  Self:=nil;
end;

procedure TDictionariesEdit.SaveAction(Sender: TObject);
begin
  if not ValidateControls then Exit;

  if Self.TableName = 'MINISTRY' then UpdateMinistryAction
  else
    if Self.TableName = 'TERITORY' then UpdateTeritoryAction
    else
      if Self.TableName = 'RIVEN_SES' then UpdateRivenSESAction
      else
        if Self.TableName = 'RAJONI' then UpdateRajoniAction
        else
          if Self.TableName = 'VIDDILENNY' then UpdateViddilennyAction
          else
            if Self.TableName = 'POSADI' then UpdatePosadyAction;
end;

procedure TDictionariesEdit.CancelAction(Sender: TObject);
begin
  Self.Close;
  Self:=nil;
end;

procedure TDictionariesEdit.EditChanged(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to Length(FValidationItems) - 1 do
    if FValidationItems[i].Control = Sender then
    begin
      FValidationItems[i].ErrorLabel.Visible := False;
      Break;
    end;

    if TableName = 'TERITORY' then
    begin
      if not Self.IsEditAction then
      begin
        cbName1.ItemIndex:=cbName1.Items.IndexOf(frmDictTeritory.cbDropDwn1.Text);
        cbName1.Style:=csDropDownList;
      end;
    end
    else
    begin
      if TableName = 'RAJONI' then
      begin
          if not IsEditAction then
          begin
            cbName1.ItemIndex:=cbName1.Items.IndexOf(frmDictRajoni.cbDropDwn1.Text);
            cbName1.Style:=csDropDownList;
            cbName2.ItemIndex:=cbName2.Items.IndexOf(frmDictRajoni.cbDropDwn2.Text);
            cbName2.Style:=csDropDownList;
          end;
      end
      else
      begin
        if TableName = 'VIDDILENNY' then
        begin
            if not IsEditAction then
            begin
              cbName1.ItemIndex:=cbName1.Items.IndexOf(frmDictViddilenny.cbDropDwn1.Text);
              cbName1.Style:=csDropDownList;
              cbName2.ItemIndex:=cbName2.Items.IndexOf(frmDictViddilenny.cbDropDwn2.Text);
              cbName2.Style:=csDropDownList;
              cbName3.ItemIndex:=cbName3.Items.IndexOf(frmDictViddilenny.cbDropDwn3.Text);
              cbName3.Style:=csDropDownList;
            end;
        end
        else
        begin
          if TableName = 'POSADI' then
          begin
              if not IsEditAction then
              begin
                cbName1.ItemIndex:=cbName1.Items.IndexOf(frmDictPosady.cbDropDwn1.Text);
                cbName1.Style:=csDropDownList;
                cbName2.ItemIndex:=cbName2.Items.IndexOf(frmDictPosady.cbDropDwn2.Text);
                cbName2.Style:=csDropDownList;
                cbName3.ItemIndex:=cbName3.Items.IndexOf(frmDictPosady.cbDropDwn3.Text);
                cbName3.Style:=csDropDownList;
              end;
          end;
        end;
      end;
    end;
end;

procedure TDictionariesEdit.SelectDropDownValue(Sender: TObject);
var
  q: TIBQuery;
  i: Integer;
begin
  for i := 0 to Length(FValidationItems) - 1 do
    if FValidationItems[i].Control = Sender then
    begin
      FValidationItems[i].ErrorLabel.Visible := False;
      Break;
    end;

  if TableName = 'RAJONI' then
  begin
    if not IsEditAction then
    begin
      cbName1.ItemIndex:=cbName1.Items.IndexOf(frmDictRajoni.cbDropDwn1.Text);
      cbName1.Style:=csDropDownList;
      cbName2.ItemIndex:=cbName2.Items.IndexOf(frmDictRajoni.cbDropDwn2.Text);
      cbName2.Style:=csDropDownList;
      exit;
    end;

    try
      q:=TIBQuery.Create(self);
      q.Database:=frmMain.dbAzz;

      q.SQL.Text:='select TERITORY from TERITORY where MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY) order by TERITORY';
      q.ParamByName('MINISTRY').AsString:=frmDictionariesEdit.cbName1.Text;
      q.Open;
      q.First;
      cbName2.Items.Clear;
      cbName2.ItemIndex:=-1;
      cbName2.Text:='';
      while not q.Eof do
      begin
        cbName2.Items.Add(q.FieldByName('TERITORY').AsString);
        q.Next;
      end;
    finally
      q.Free;
      q:=nil;
    end;
  end
  else
  begin
    if TableName = 'VIDDILENNY' then
    begin
      if not IsEditAction then
      begin
        cbName1.ItemIndex:=cbName1.Items.IndexOf(frmDictViddilenny.cbDropDwn1.Text);
        cbName1.Style:=csDropDownList;
        cbName2.ItemIndex:=cbName2.Items.IndexOf(frmDictViddilenny.cbDropDwn2.Text);
        cbName2.Style:=csDropDownList;
        cbName3.ItemIndex:=cbName3.Items.IndexOf(frmDictViddilenny.cbDropDwn3.Text);
        cbName3.Style:=csDropDownList;
        exit;
      end;

      try
        q:=TIBQuery.Create(self);
        q.Database:=frmMain.dbAzz;

        if Sender = cbName1 then
        begin
          cbName2.Items.Clear;
          cbName2.Text:='';
          cbName2.ItemIndex:=-1;
          q.SQL.Text:='select TERITORY from TERITORY where MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY) order by TERITORY';
          q.ParamByName('MINISTRY').AsString:=cbName1.Text;
          q.Open;
          q.First;
          while not q.Eof do
          begin
            cbName2.Items.Add(q.FieldByName('TERITORY').AsString);
            q.Next;
          end;
          cbName3.Items.Clear;
          cbName3.Text:='';
          cbName3.ItemIndex:=-1;
        end
        else
          if Sender = cbName2 then
          begin
            cbName3.Items.Clear;
            cbName3.Text:='';
            cbName3.ItemIndex:=-1;
            q.SQL.Text:='select RAJON from RAJONI where TERITORY = (select KOD from TERITORY where TERITORY = :Teritory) and MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY) order by RAJON';
            q.ParamByName('MINISTRY').AsString:=cbName1.Text;
            q.ParamByName('TERITORY').AsString:=cbName2.Text;
            q.Open;
            q.First;
            while not q.Eof do
            begin
              cbName3.Items.Add(q.FieldByName('RAJON').AsString);
              q.Next;
            end;
          end;
      finally
        q.Free;
        q:=nil;
      end;
    end
    else
    begin
      if TableName = 'POSADI' then
      begin
        if not IsEditAction then
        begin
          cbName1.ItemIndex:=cbName1.Items.IndexOf(frmDictPosady.cbDropDwn1.Text);
          cbName1.Style:=csDropDownList;
          cbName2.ItemIndex:=cbName2.Items.IndexOf(frmDictPosady.cbDropDwn2.Text);
          cbName2.Style:=csDropDownList;
          cbName3.ItemIndex:=cbName3.Items.IndexOf(frmDictPosady.cbDropDwn3.Text);
          cbName3.Style:=csDropDownList;
          exit;
        end;

        try
          q:=TIBQuery.Create(self);
          q.Database:=frmMain.dbAzz;

          if Sender = cbName1 then
          begin
            cbName2.Items.Clear;
            cbName2.Text:='';
            cbName2.ItemIndex:=-1;
            q.SQL.Text:='select TERITORY from TERITORY where MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY) order by TERITORY';
            q.ParamByName('MINISTRY').AsString:=cbName1.Text;
            q.Open;
            q.First;
            while not q.Eof do
            begin
              cbName2.Items.Add(q.FieldByName('TERITORY').AsString);
              q.Next;
            end;
            cbName3.Items.Clear;
            cbName3.Text:='';
            cbName3.ItemIndex:=-1;
          end
          else
            if Sender = cbName2 then
            begin
              cbName3.Items.Clear;
              cbName3.Text:='';
              cbName3.ItemIndex:=-1;
              q.SQL.Text:='select RAJON from RAJONI where TERITORY = (select KOD from TERITORY where TERITORY = :Teritory) and MINISTRY = (select KOD from MINISTRY where MINISTRY = :MINISTRY) order by RAJON';
              q.ParamByName('MINISTRY').AsString:=cbName1.Text;
              q.ParamByName('TERITORY').AsString:=cbName2.Text;
              q.Open;
              q.First;
              while not q.Eof do
              begin
                cbName3.Items.Add(q.FieldByName('RAJON').AsString);
                q.Next;
              end;
            end;
        finally
          q.Free;
          q:=nil;
        end;
      end
    end;
  end;
end;

procedure TDictionariesEdit.RegisterValidation(AControl: TWinControl);
var
  i: Integer;
  Lbl: TLabel;
begin
  Lbl := TLabel.Create(Self);
  Lbl.Parent := AControl.Parent;

  Lbl.Left := AControl.Left;
  Lbl.Top := AControl.Top + AControl.Height + 2;

  Lbl.Font.Color := clRed;
  Lbl.Font.Style := [fsBold];
  Lbl.Caption := '';
  Lbl.Visible := False;
  Lbl.AutoSize := True;

  i := Length(FValidationItems);
  SetLength(FValidationItems, i + 1);

  FValidationItems[i].Control := AControl;
  FValidationItems[i].ErrorLabel := Lbl;
  if AControl is TEdit then
    TEdit(AControl).OnChange := EditChanged
  else
    if AControl is TComboBox then
      TComboBox(AControl).OnChange := EditChanged;
end;

function TDictionariesEdit.ValidateControls: Boolean;
var
  I: Integer;
  FirstError: TWinControl;
  ErrorText: string;
begin
  Result := True;
  FirstError := nil;

  for I := 0 to Length(FValidationItems) - 1 do
  begin
    ErrorText := '';

    if FValidationItems[I].Control is TEdit then
    begin
      if Trim(TEdit(FValidationItems[I].Control).Text) = '' then
        ErrorText := 'Необхідно заповнити поле';
    end
    else
    if FValidationItems[I].Control is TComboBox then
    begin
      if Trim(TComboBox(FValidationItems[I].Control).Text) = '' then
        ErrorText := 'Необхідно вибрати значення';
    end;

    { відображення або приховування помилки }

    FValidationItems[I].ErrorLabel.Caption := ErrorText;

    FValidationItems[I].ErrorLabel.Visible :=
      ErrorText <> '';

    if ErrorText <> '' then
    begin
      Result := False;

      if FirstError = nil then
        FirstError := FValidationItems[I].Control;
    end;
  end;

  { перехід до першого контролу з помилкою }

  if FirstError <> nil then
    FirstError.SetFocus;
end;

end.

