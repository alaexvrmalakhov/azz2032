unit uPosadiMigration;

interface

uses
  SysUtils, Classes, DB, IBDatabase, IBQuery;

type
  TPosadiMigration = class
  private
    class function ObjectExists(
      Q: TIBQuery;
      const ASQL: string): Boolean;

    class function FieldExists(
      Q: TIBQuery;
      const AFieldName: string): Boolean;

    class procedure ExecuteSQL(
      Q: TIBQuery;
      const ASQL: string);

    class procedure EnsureTable(Q: TIBQuery);
    class procedure RenameKodField(Q: TIBQuery);
    class procedure EnsureGenerator(Q: TIBQuery);
    class procedure EnsureTrigger(Q: TIBQuery);

    class procedure EnsureIndex(
      Q: TIBQuery;
      const AIndexName, AFieldName: string);

    class procedure SynchronizeGenerator(Q: TIBQuery);

  public
    class procedure Execute(
      const ADatabaseName: string;
      const AUserName: string;
      const APassword: string
    );
  end;

implementation

class procedure TPosadiMigration.ExecuteSQL(
  Q: TIBQuery;
  const ASQL: string);
begin
  Q.Close;
  Q.SQL.Text := ASQL;
  Q.ExecSQL;
end;

class function TPosadiMigration.ObjectExists(
  Q: TIBQuery;
  const ASQL: string): Boolean;
begin
  Q.Close;
  Q.SQL.Text := ASQL;
  Q.Open;
  Result := Q.Fields[0].AsInteger > 0;
  Q.Close;
end;

class function TPosadiMigration.FieldExists(
  Q: TIBQuery;
  const AFieldName: string): Boolean;
begin
  Q.Close;
  Q.SQL.Text :=
    'SELECT COUNT(*) FROM RDB$RELATION_FIELDS ' +
    'WHERE TRIM(RDB$RELATION_NAME) = ''POSADI'' ' +
    'AND TRIM(RDB$FIELD_NAME) = :FIELD_NAME';

  Q.ParamByName('FIELD_NAME').AsString := AFieldName;
  Q.Open;

  Result := Q.Fields[0].AsInteger > 0;
  Q.Close;
end;

class procedure TPosadiMigration.EnsureTable(Q: TIBQuery);
begin
  if not ObjectExists(Q,
    'SELECT COUNT(*) FROM RDB$RELATIONS ' +
    'WHERE TRIM(RDB$RELATION_NAME) = ''POSADI'' ' +
    'AND COALESCE(RDB$SYSTEM_FLAG, 0) = 0') then
    raise Exception.Create('Таблиця POSADI не існує');
end;

class procedure TPosadiMigration.RenameKodField(Q: TIBQuery);
var
  OldExists: Boolean;
  NewExists: Boolean;
begin
  OldExists := FieldExists(Q, 'KODPOSADI');
  NewExists := FieldExists(Q, 'KOD');

  if OldExists and NewExists then
    raise Exception.Create(
      'POSADI: одночасно існують поля KODPOSADI та KOD');

  if not OldExists and not NewExists then
    raise Exception.Create(
      'POSADI: не знайдено поле KODPOSADI або KOD');

  if OldExists then
    ExecuteSQL(Q,
      'ALTER TABLE POSADI ALTER KODPOSADI TO KOD');
end;

class procedure TPosadiMigration.EnsureGenerator(Q: TIBQuery);
begin
  if not ObjectExists(Q,
    'SELECT COUNT(*) FROM RDB$GENERATORS ' +
    'WHERE TRIM(RDB$GENERATOR_NAME) = ''GEN_POSADI_KOD'' ' +
    'AND COALESCE(RDB$SYSTEM_FLAG, 0) = 0') then
    ExecuteSQL(Q, 'CREATE GENERATOR GEN_POSADI_KOD');
end;

class procedure TPosadiMigration.EnsureTrigger(Q: TIBQuery);
begin
  if not ObjectExists(Q,
    'SELECT COUNT(*) FROM RDB$TRIGGERS ' +
    'WHERE TRIM(RDB$TRIGGER_NAME) = ''BI_POSADI_KOD''') then
    ExecuteSQL(Q,
      'CREATE TRIGGER BI_POSADI_KOD FOR POSADI ' +
      'ACTIVE BEFORE INSERT POSITION 0 AS BEGIN ' +
      'IF (NEW.KOD IS NULL OR NEW.KOD = 0) THEN ' +
      'NEW.KOD = GEN_ID(GEN_POSADI_KOD, 1); END');
end;

class procedure TPosadiMigration.EnsureIndex(
  Q: TIBQuery;
  const AIndexName, AFieldName: string);
var
  SegmentCount: Integer;
  ExistingField: string;
begin
  Q.Close;
  Q.SQL.Text :=
    'SELECT COUNT(S.RDB$FIELD_NAME) AS SEGMENT_COUNT, ' +
    'MIN(TRIM(S.RDB$FIELD_NAME)) AS FIELD_NAME ' +
    'FROM RDB$INDICES I ' +
    'LEFT JOIN RDB$INDEX_SEGMENTS S ' +
    'ON S.RDB$INDEX_NAME = I.RDB$INDEX_NAME ' +
    'WHERE TRIM(I.RDB$INDEX_NAME) = :INDEX_NAME ' +
    'AND TRIM(I.RDB$RELATION_NAME) = ''POSADI''';

  Q.ParamByName('INDEX_NAME').AsString := AIndexName;
  Q.Open;

  SegmentCount := Q.FieldByName('SEGMENT_COUNT').AsInteger;
  ExistingField := Trim(Q.FieldByName('FIELD_NAME').AsString);

  Q.Close;

  if SegmentCount = 0 then
    ExecuteSQL(Q,
      'CREATE INDEX ' + AIndexName +
      ' ON POSADI (' + AFieldName + ')')
  else if (SegmentCount <> 1) or
          (ExistingField <> AFieldName) then
    raise Exception.Create(
      'Неправильна структура індексу ' + AIndexName);
end;

class procedure TPosadiMigration.SynchronizeGenerator(Q: TIBQuery);
var
  MaxKod: Integer;
  GeneratorValue: Integer;
begin
  Q.Close;
  Q.SQL.Text :=
    'SELECT COALESCE(MAX(KOD), 0) AS MAX_KOD FROM POSADI';
  Q.Open;

  MaxKod := Q.FieldByName('MAX_KOD').AsInteger;
  Q.Close;

  Q.SQL.Text :=
    'SELECT GEN_ID(GEN_POSADI_KOD, 0) AS GEN_VALUE ' +
    'FROM RDB$DATABASE';
  Q.Open;

  GeneratorValue := Q.FieldByName('GEN_VALUE').AsInteger;
  Q.Close;

  if GeneratorValue < MaxKod then
    ExecuteSQL(Q,
      'SET GENERATOR GEN_POSADI_KOD TO ' + IntToStr(MaxKod));
end;

class procedure TPosadiMigration.Execute(
  const ADatabaseName: string;
  const AUserName: string;
  const APassword: string
);
var
  DB: TIBDatabase;
  Trans: TIBTransaction;
  Q: TIBQuery;
begin
  DB := TIBDatabase.Create(nil);
  Trans := TIBTransaction.Create(nil);
  Q := TIBQuery.Create(nil);

  try
    DB.DatabaseName := ADatabaseName;
    DB.LoginPrompt := False;
    DB.Params.Values['user_name'] := AUserName;
    DB.Params.Values['password'] := APassword;
    DB.Params.Values['lc_ctype'] := 'WIN1251';

    Trans.DefaultDatabase := DB;
    Trans.Params.Clear;
    Trans.Params.Add('read_committed');
    Trans.Params.Add('rec_version');
    Trans.Params.Add('wait');

    Q.Database := DB;
    Q.Transaction := Trans;

    DB.Open;

    try
      Trans.StartTransaction;

      EnsureTable(Q);

      RenameKodField(Q);

      if not FieldExists(Q, 'KOD') then
        raise Exception.Create(
          'POSADI: поле KOD не створено');

      EnsureGenerator(Q);
      SynchronizeGenerator(Q);
      EnsureTrigger(Q);

      EnsureIndex(Q, 'IDX_POSADI_KOD', 'KOD');
      EnsureIndex(Q, 'IDX_POSADI_MINISTRY', 'MINISTRY');
      EnsureIndex(Q, 'IDX_POSADI_TERITORY', 'TERITORY');
      EnsureIndex(Q, 'IDX_POSADI_RAJON', 'RAJON');
      EnsureIndex(Q, 'IDX_POSADI_NAZVA', 'NAZVAPOSADI');

      Trans.Commit;

    except
      if Trans.Active then
        Trans.Rollback;

      raise;
    end;

  finally
    Q.Free;
    Trans.Free;
    DB.Free;
  end;
end;

end.
