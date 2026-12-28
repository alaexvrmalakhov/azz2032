unit uRajoniMigration;

interface

uses
  SysUtils, Classes, DB, IBDatabase, IBQuery;

type
  TRajoniMigration = class
  private
    class function ObjectExists(
      Q: TIBQuery;
      const ASQL: string): Boolean;

    class function FieldExists(
      Q: TIBQuery;
      const AFieldName: string): Boolean;

    class procedure EnsureTable(Q: TIBQuery);
    class procedure EnsureGenerator(Q: TIBQuery);
    class procedure EnsureTrigger(Q: TIBQuery);

    class procedure EnsureIndex(
      Q: TIBQuery;
      const AIndexName, AFieldName: string);

    class procedure SynchronizeGenerator(Q: TIBQuery);

    class procedure ExecuteSQL(
      Q: TIBQuery;
      const ASQL: string);

  public
    class procedure Execute(
      const ADatabaseName: string;
      const AUserName: string;
      const APassword: string
    );
  end;

implementation

{ виконання SQL-команди }

class procedure TRajoniMigration.ExecuteSQL(
  Q: TIBQuery;
  const ASQL: string);
begin
  Q.Close;
  Q.SQL.Text := ASQL;
  Q.ExecSQL;
end;

{ Перевірка існування об'єкта }

class function TRajoniMigration.ObjectExists(
  Q: TIBQuery;
  const ASQL: string): Boolean;
begin
  Q.Close;
  Q.SQL.Text := ASQL;
  Q.Open;

  Result := Q.Fields[0].AsInteger > 0;

  Q.Close;
end;

{ Перевірка поля таблиці }

class function TRajoniMigration.FieldExists(
  Q: TIBQuery;
  const AFieldName: string): Boolean;
begin
  Q.Close;
  Q.SQL.Text :=
    'SELECT COUNT(*) ' +
    'FROM RDB$RELATION_FIELDS ' +
    'WHERE TRIM(RDB$RELATION_NAME) = ''RAJONI'' ' +
    'AND TRIM(RDB$FIELD_NAME) = :FIELD_NAME';

  Q.ParamByName('FIELD_NAME').AsString := AFieldName;
  Q.Open;

  Result := Q.Fields[0].AsInteger > 0;

  Q.Close;
end;

{ Створення таблиці }

class procedure TRajoniMigration.EnsureTable(Q: TIBQuery);
begin
  if not ObjectExists(Q,
    'SELECT COUNT(*) FROM RDB$RELATIONS ' +
    'WHERE TRIM(RDB$RELATION_NAME) = ''RAJONI'' ' +
    'AND COALESCE(RDB$SYSTEM_FLAG, 0) = 0') then
  begin
    ExecuteSQL(Q,
      'CREATE TABLE RAJONI (' +
      'KOD INTEGER NOT NULL, ' +
      'MINISTRY INTEGER, ' +
      'TERITORY INTEGER, ' +
      'RAJON VARCHAR(75) CHARACTER SET NONE COLLATE NONE' +
      ')');
  end;

  if not FieldExists(Q, 'KOD') then
    raise Exception.Create('RAJONI: відсутнє поле KOD');

  if not FieldExists(Q, 'MINISTRY') then
    raise Exception.Create('RAJONI: відсутнє поле MINISTRY');

  if not FieldExists(Q, 'TERITORY') then
    raise Exception.Create('RAJONI: відсутнє поле TERITORY');

  if not FieldExists(Q, 'RAJON') then
    raise Exception.Create('RAJONI: відсутнє поле RAJON');
end;

{ Створення генератора }

class procedure TRajoniMigration.EnsureGenerator(Q: TIBQuery);
begin
  if not ObjectExists(Q,
    'SELECT COUNT(*) FROM RDB$GENERATORS ' +
    'WHERE TRIM(RDB$GENERATOR_NAME) = ''GEN_RAJONI_KOD'' ' +
    'AND COALESCE(RDB$SYSTEM_FLAG, 0) = 0') then
  begin
    ExecuteSQL(Q, 'CREATE GENERATOR GEN_RAJONI_KOD');
  end;
end;

{ Створення тригера }

class procedure TRajoniMigration.EnsureTrigger(Q: TIBQuery);
begin
  if not ObjectExists(Q,
    'SELECT COUNT(*) FROM RDB$TRIGGERS ' +
    'WHERE TRIM(RDB$TRIGGER_NAME) = ''BI_RAJONI_KOD''') then
  begin
    ExecuteSQL(Q,
      'CREATE TRIGGER BI_RAJONI_KOD FOR RAJONI ' +
      'ACTIVE BEFORE INSERT POSITION 0 ' +
      'AS BEGIN ' +
      'IF (NEW.KOD IS NULL OR NEW.KOD = 0) THEN ' +
      'NEW.KOD = GEN_ID(GEN_RAJONI_KOD, 1); ' +
      'END');
  end;
end;

{ Перевірка та створення індексу }

class procedure TRajoniMigration.EnsureIndex(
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
    'AND TRIM(I.RDB$RELATION_NAME) = ''RAJONI''';

  Q.ParamByName('INDEX_NAME').AsString := AIndexName;
  Q.Open;

  SegmentCount := Q.FieldByName('SEGMENT_COUNT').AsInteger;
  ExistingField := Trim(Q.FieldByName('FIELD_NAME').AsString);

  Q.Close;

  if SegmentCount = 0 then
  begin
    ExecuteSQL(Q,
      'CREATE INDEX ' + AIndexName +
      ' ON RAJONI (' + AFieldName + ')');
  end
  else
  begin
    if (SegmentCount <> 1) or
       (ExistingField <> AFieldName) then
      raise Exception.Create(
        'Неправильна структура індексу ' + AIndexName);
  end;
end;

{ Синхронізація генератора з максимальним KOD }

class procedure TRajoniMigration.SynchronizeGenerator(Q: TIBQuery);
var
  MaxKod: Int64;
  GeneratorValue: Int64;
begin
  Q.Close;
  Q.SQL.Text :=
    'SELECT COALESCE(MAX(KOD), 0) AS MAX_KOD FROM RAJONI';
  Q.Open;

  MaxKod := Q.FieldByName('MAX_KOD').AsInteger;
  Q.Close;

  Q.SQL.Text :=
    'SELECT GEN_ID(GEN_RAJONI_KOD, 0) AS GEN_VALUE ' +
    'FROM RDB$DATABASE';
  Q.Open;

  GeneratorValue := Q.FieldByName('GEN_VALUE').AsInteger;
  Q.Close;

  if GeneratorValue < MaxKod then
    ExecuteSQL(Q,
      'SET GENERATOR GEN_RAJONI_KOD TO ' + IntToStr(MaxKod));
end;

{ Основна процедура міграції }

class procedure TRajoniMigration.Execute(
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
    { Налаштування підключення }

    DB.DatabaseName := ADatabaseName;
    DB.LoginPrompt := False;

    DB.Params.Values['user_name'] := AUserName;
    DB.Params.Values['password'] := APassword;
    DB.Params.Values['lc_ctype'] := 'WIN1251';

    { Налаштування транзакції }

    Trans.DefaultDatabase := DB;
    Trans.Params.Clear;
    Trans.Params.Add('read_committed');
    Trans.Params.Add('rec_version');
    Trans.Params.Add('wait');

    { Налаштування запиту }

    Q.Database := DB;
    Q.Transaction := Trans;

    { Підключення до БД }

    DB.Open;

    try
      { Початок транзакції }

      Trans.StartTransaction;

      { Перевірка та створення таблиці }

      EnsureTable(Q);

      { Генератор }

      EnsureGenerator(Q);

      { Тригер }

      EnsureTrigger(Q);

      { Індекси }

      EnsureIndex(Q,
        'IDX_RAJONI_MINISTRY', 'MINISTRY');

      EnsureIndex(Q,
        'IDX_RAJONI_TERITORY', 'TERITORY');

      EnsureIndex(Q,
        'IDX_RAJONI_RAJON', 'RAJON');

      { Синхронізація генератора }

      SynchronizeGenerator(Q);

      { Завершення транзакції }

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
