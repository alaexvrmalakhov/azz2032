unit uViddilennyMigration;

interface

uses
  SysUtils, Classes, DB, IBDatabase, IBQuery;

type
  TViddilennyMigration = class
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

{ Виконання SQL }

class procedure TViddilennyMigration.ExecuteSQL(
  Q: TIBQuery;
  const ASQL: string);
begin
  Q.Close;
  Q.SQL.Text := ASQL;
  Q.ExecSQL;
end;

{ Перевірка існування об'єкта }

class function TViddilennyMigration.ObjectExists(
  Q: TIBQuery;
  const ASQL: string): Boolean;
begin
  Q.Close;
  Q.SQL.Text := ASQL;
  Q.Open;

  Result := Q.Fields[0].AsInteger > 0;

  Q.Close;
end;

{ Перевірка існування поля }

class function TViddilennyMigration.FieldExists(
  Q: TIBQuery;
  const AFieldName: string): Boolean;
begin
  Q.Close;
  Q.SQL.Text :=
    'SELECT COUNT(*) ' +
    'FROM RDB$RELATION_FIELDS ' +
    'WHERE TRIM(RDB$RELATION_NAME) = ''VIDDILENNY'' ' +
    'AND TRIM(RDB$FIELD_NAME) = :FIELD_NAME';

  Q.ParamByName('FIELD_NAME').AsString := AFieldName;
  Q.Open;

  Result := Q.Fields[0].AsInteger > 0;

  Q.Close;
end;

{ Перевірка таблиці }

class procedure TViddilennyMigration.EnsureTable(
  Q: TIBQuery);
begin
  if not ObjectExists(Q,
    'SELECT COUNT(*) FROM RDB$RELATIONS ' +
    'WHERE TRIM(RDB$RELATION_NAME) = ''VIDDILENNY'' ' +
    'AND COALESCE(RDB$SYSTEM_FLAG, 0) = 0') then
    raise Exception.Create(
      'Таблиця VIDDILENNY не існує');

end;

{ Перейменування KODVIDDILENNY на KOD }

class procedure TViddilennyMigration.RenameKodField(
  Q: TIBQuery);
var
  OldExists: Boolean;
  NewExists: Boolean;
begin
  OldExists := FieldExists(Q, 'KODVIDDILENNY');
  NewExists := FieldExists(Q, 'KOD');

  if OldExists and NewExists then
    raise Exception.Create(
      'VIDDILENNY: одночасно існують поля ' +
      'KODVIDDILENNY та KOD');

  if not OldExists and not NewExists then
    raise Exception.Create(
      'VIDDILENNY: не знайдено поле KODVIDDILENNY або KOD');

  if OldExists then
  begin
    ExecuteSQL(Q,
      'ALTER TABLE VIDDILENNY ' +
      'ALTER KODVIDDILENNY TO KOD');
  end;
end;

{ Створення генератора }

class procedure TViddilennyMigration.EnsureGenerator(
  Q: TIBQuery);
begin
  if not ObjectExists(Q,
    'SELECT COUNT(*) FROM RDB$GENERATORS ' +
    'WHERE TRIM(RDB$GENERATOR_NAME) = ' +
    '''GEN_VIDDILENNY_KOD'' ' +
    'AND COALESCE(RDB$SYSTEM_FLAG, 0) = 0') then
  begin
    ExecuteSQL(Q,
      'CREATE GENERATOR GEN_VIDDILENNY_KOD');
  end;
end;

{ Створення тригера }

class procedure TViddilennyMigration.EnsureTrigger(
  Q: TIBQuery);
begin
  if not ObjectExists(Q,
    'SELECT COUNT(*) FROM RDB$TRIGGERS ' +
    'WHERE TRIM(RDB$TRIGGER_NAME) = ' +
    '''BI_VIDDILENNY_KOD''') then
  begin
    ExecuteSQL(Q,
      'CREATE TRIGGER BI_VIDDILENNY_KOD ' +
      'FOR VIDDILENNY ' +
      'ACTIVE BEFORE INSERT POSITION 0 ' +
      'AS BEGIN ' +
      'IF (NEW.KOD IS NULL OR NEW.KOD = 0) THEN ' +
      'NEW.KOD = GEN_ID(GEN_VIDDILENNY_KOD, 1); ' +
      'END');
  end;
end;

{ Перевірка та створення індексів }

class procedure TViddilennyMigration.EnsureIndex(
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
    'AND TRIM(I.RDB$RELATION_NAME) = ''VIDDILENNY''';

  Q.ParamByName('INDEX_NAME').AsString := AIndexName;
  Q.Open;

  SegmentCount :=
    Q.FieldByName('SEGMENT_COUNT').AsInteger;

  ExistingField :=
    Trim(Q.FieldByName('FIELD_NAME').AsString);

  Q.Close;

  if SegmentCount = 0 then
  begin
    ExecuteSQL(Q,
      'CREATE INDEX ' + AIndexName +
      ' ON VIDDILENNY (' + AFieldName + ')');
  end
  else
  begin
    if (SegmentCount <> 1) or
       (ExistingField <> AFieldName) then
      raise Exception.Create(
        'Неправильна структура індексу ' +
        AIndexName);
  end;
end;

{ Синхронізація генератора }

class procedure TViddilennyMigration.SynchronizeGenerator(
  Q: TIBQuery);
var
  MaxKod: Integer;
  GeneratorValue: Integer;
begin
  Q.Close;
  Q.SQL.Text :=
    'SELECT COALESCE(MAX(KOD), 0) AS MAX_KOD ' +
    'FROM VIDDILENNY';
  Q.Open;

  MaxKod := Q.FieldByName('MAX_KOD').AsInteger;
  Q.Close;

  Q.SQL.Text :=
    'SELECT GEN_ID(GEN_VIDDILENNY_KOD, 0) AS GEN_VALUE ' +
    'FROM RDB$DATABASE';
  Q.Open;

  GeneratorValue :=
    Q.FieldByName('GEN_VALUE').AsInteger;
  Q.Close;

  if GeneratorValue < MaxKod then
    ExecuteSQL(Q,
      'SET GENERATOR GEN_VIDDILENNY_KOD TO ' +
      IntToStr(MaxKod));
end;

class procedure TViddilennyMigration.Execute(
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
    { Підключення до БД }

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

    DB.Open;

    try
      Trans.StartTransaction;

      { 1. Перевірка таблиці }

      EnsureTable(Q);

      { 2. Перейменування поля }

      RenameKodField(Q);

      { 3. Перевірка наявності нового поля }

      if not FieldExists(Q, 'KOD') then
        raise Exception.Create(
          'VIDDILENNY: поле KOD не створено');

      { 4. Генератор }

      EnsureGenerator(Q);

      { 5. Синхронізація генератора }

      SynchronizeGenerator(Q);

      { 6. Тригер }

      EnsureTrigger(Q);

      { 7. Індекси }

      EnsureIndex(Q,
        'IDX_VIDDILENNY_KOD', 'KOD');

      EnsureIndex(Q,
        'IDX_VIDDILENNY_MINISTRY', 'MINISTRY');

      EnsureIndex(Q,
        'IDX_VIDDILENNY_TERITORY', 'TERITORY');

      EnsureIndex(Q,
        'IDX_VIDDILENNY_RAJON', 'RAJON');

      EnsureIndex(Q,
        'IDX_VIDDILENNY_NAZVA', 'NAZVAVIDDILENNY');

      { Завершення міграції }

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
