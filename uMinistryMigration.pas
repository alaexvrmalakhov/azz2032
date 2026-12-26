
unit uMinistryMigration;

interface

uses
  SysUtils, Classes,
  IBQuery, IBDatabase;

type
  TMinistryMigration = class
  private
    class function GetIntValue(
      AQuery: TIBQuery;
      const ASQL: string
    ): Integer;

    class function TableExists(
      AQuery: TIBQuery
    ): Boolean;

    class function FieldExists(
      AQuery: TIBQuery;
      const AFieldName: string
    ): Boolean;

    class function GeneratorExists(
      AQuery: TIBQuery
    ): Boolean;

    class function TriggerExists(
      AQuery: TIBQuery
    ): Boolean;

    class function IndexExists(
      AQuery: TIBQuery;
      const AIndexName: string
    ): Boolean;

    class function IndexIsCorrect(
      AQuery: TIBQuery;
      const AIndexName, AFieldName: string
    ): Boolean;

    class procedure ExecuteSQL(
      AQuery: TIBQuery;
      const ASQL: string
    );

    class procedure CheckFields(
      AQuery: TIBQuery
    );

    class procedure CreateIndexes(
      AQuery: TIBQuery
    );

    class procedure CreateGenerator(
      AQuery: TIBQuery
    );

    class procedure SynchronizeGenerator(
      AQuery: TIBQuery
    );

    class procedure CreateTrigger(
      AQuery: TIBQuery
    );

  private
    class procedure ExecuteMigration(
      AQuery: TIBQuery;
      ATransaction: TIBTransaction
    );
  public
    class procedure Execute(
      const ADatabaseName: string;
      const AUserName: string;
      const APassword: string
    );
  end;

implementation

const
  CTableName = 'MINISTRY';

  CGeneratorName = 'GEN_MINISTRY_KOD';
  CTriggerName = 'BI_MINISTRY_KOD';

  CIndexKodName = 'IDX_MINISTRY_KOD';
  CIndexNameName = 'IDX_MINISTRY_NAME';

{ ------------------------------------------------------- }
{ Допоміжні методи                                        }
{ ------------------------------------------------------- }

class function TMinistryMigration.GetIntValue(
  AQuery: TIBQuery;
  const ASQL: string
): Integer;
begin
  AQuery.Close;
  AQuery.SQL.Text := ASQL;

  try
    AQuery.Open;
    Result := AQuery.Fields[0].AsInteger;
  finally
    AQuery.Close;
  end;
end;

class procedure TMinistryMigration.ExecuteSQL(
  AQuery: TIBQuery;
  const ASQL: string
);
begin
  AQuery.Close;
  AQuery.SQL.Text := ASQL;
  AQuery.ExecSQL;
end;

{ ------------------------------------------------------- }
{ перевірка таблиці                                       }
{ ------------------------------------------------------- }

class function TMinistryMigration.TableExists(
  AQuery: TIBQuery
): Boolean;
begin
  AQuery.Close;
  AQuery.SQL.Text :=
    'SELECT COUNT(*) ' +
    'FROM RDB$RELATIONS ' +
    'WHERE TRIM(RDB$RELATION_NAME) = :NAME ' +
    'AND COALESCE(RDB$SYSTEM_FLAG, 0) = 0';

  AQuery.ParamByName('NAME').AsString := CTableName;

  try
    AQuery.Open;
    Result := AQuery.Fields[0].AsInteger > 0;
  finally
    AQuery.Close;
  end;
end;

{ ------------------------------------------------------- }
{ перевірка полів                                         }
{ ------------------------------------------------------- }

class function TMinistryMigration.FieldExists(
  AQuery: TIBQuery;
  const AFieldName: string
): Boolean;
begin
  AQuery.Close;
  AQuery.SQL.Text :=
    'SELECT COUNT(*) ' +
    'FROM RDB$RELATION_FIELDS ' +
    'WHERE TRIM(RDB$RELATION_NAME) = :TABLE_NAME ' +
    'AND TRIM(RDB$FIELD_NAME) = :FIELD_NAME';

  AQuery.ParamByName('TABLE_NAME').AsString := CTableName;
  AQuery.ParamByName('FIELD_NAME').AsString := AFieldName;

  try
    AQuery.Open;
    Result := AQuery.Fields[0].AsInteger > 0;
  finally
    AQuery.Close;
  end;
end;

class procedure TMinistryMigration.CheckFields(
  AQuery: TIBQuery
);
begin
  if not FieldExists(AQuery, 'KOD') then
    raise Exception.Create(
      'У таблиці MINISTRY відсутнє поле KOD.'
    );

  if not FieldExists(AQuery, 'MINISTRY') then
    raise Exception.Create(
      'У таблиці MINISTRY відсутнє поле MINISTRY.'
    );
end;

{ ------------------------------------------------------- }
{ перевірка генератора                                    }
{ ------------------------------------------------------- }

class function TMinistryMigration.GeneratorExists(
  AQuery: TIBQuery
): Boolean;
begin
  AQuery.Close;
  AQuery.SQL.Text :=
    'SELECT COUNT(*) ' +
    'FROM RDB$GENERATORS ' +
    'WHERE TRIM(RDB$GENERATOR_NAME) = :NAME ' +
    'AND COALESCE(RDB$SYSTEM_FLAG, 0) = 0';

  AQuery.ParamByName('NAME').AsString := CGeneratorName;

  try
    AQuery.Open;
    Result := AQuery.Fields[0].AsInteger > 0;
  finally
    AQuery.Close;
  end;
end;

class procedure TMinistryMigration.CreateGenerator(
  AQuery: TIBQuery
);
begin
  if not GeneratorExists(AQuery) then
    ExecuteSQL(
      AQuery,
      'CREATE GENERATOR ' + CGeneratorName
    );
end;

{ ------------------------------------------------------- }
{ синхронізація генератора з даними таблиці               }
{ ------------------------------------------------------- }

class procedure TMinistryMigration.SynchronizeGenerator(
  AQuery: TIBQuery
);
var
  MaxKod: Integer;
  CurrentValue: Integer;
  Difference: Integer;
  SQLText: string;
begin
  MaxKod := GetIntValue(
    AQuery,
    'SELECT COALESCE(MAX(KOD), 0) FROM MINISTRY'
  );

  SQLText :=
    'SELECT GEN_ID(' + CGeneratorName +
    ', 0) FROM RDB$DATABASE';

  CurrentValue := GetIntValue(AQuery, SQLText);

  if CurrentValue < MaxKod then
  begin
    Difference := MaxKod - CurrentValue;

    SQLText :=
      'SELECT GEN_ID(' + CGeneratorName +
      ', ' + IntToStr(Difference) +
      ') FROM RDB$DATABASE';

    GetIntValue(AQuery, SQLText);
  end;
end;

{ ------------------------------------------------------- }
{ перевірка тригера                                       }
{ ------------------------------------------------------- }

class function TMinistryMigration.TriggerExists(
  AQuery: TIBQuery
): Boolean;
begin
  AQuery.Close;
  AQuery.SQL.Text :=
    'SELECT COUNT(*) ' +
    'FROM RDB$TRIGGERS ' +
    'WHERE TRIM(RDB$TRIGGER_NAME) = :NAME ' +
    'AND TRIM(RDB$RELATION_NAME) = :TABLE_NAME ' +
    'AND COALESCE(RDB$TRIGGER_INACTIVE, 0) = 0 ' +
    'AND COALESCE(RDB$SYSTEM_FLAG, 0) = 0';

  AQuery.ParamByName('NAME').AsString := CTriggerName;
  AQuery.ParamByName('TABLE_NAME').AsString := CTableName;

  try
    AQuery.Open;
    Result := AQuery.Fields[0].AsInteger > 0;
  finally
    AQuery.Close;
  end;
end;

class procedure TMinistryMigration.CreateTrigger(
  AQuery: TIBQuery
);
begin
  if not TriggerExists(AQuery) then
    ExecuteSQL(
      AQuery,
      'CREATE TRIGGER ' + CTriggerName +
      ' FOR MINISTRY ' +
      'ACTIVE BEFORE INSERT POSITION 0 ' +
      'AS ' +
      'BEGIN ' +
      '  IF (NEW.KOD IS NULL OR NEW.KOD = 0) THEN ' +
      '    NEW.KOD = GEN_ID(' + CGeneratorName + ', 1); ' +
      'END'
    );
end;

{ ------------------------------------------------------- }
{ перевірка індексів                                      }
{ ------------------------------------------------------- }

class function TMinistryMigration.IndexExists(
  AQuery: TIBQuery;
  const AIndexName: string
): Boolean;
begin
  AQuery.Close;
  AQuery.SQL.Text :=
    'SELECT COUNT(*) ' +
    'FROM RDB$INDICES ' +
    'WHERE TRIM(RDB$INDEX_NAME) = :NAME ' +
    'AND TRIM(RDB$RELATION_NAME) = :TABLE_NAME ' +
    'AND COALESCE(RDB$SYSTEM_FLAG, 0) = 0';

  AQuery.ParamByName('NAME').AsString := AIndexName;
  AQuery.ParamByName('TABLE_NAME').AsString := CTableName;

  try
    AQuery.Open;
    Result := AQuery.Fields[0].AsInteger > 0;
  finally
    AQuery.Close;
  end;
end;

class function TMinistryMigration.IndexIsCorrect(
  AQuery: TIBQuery;
  const AIndexName, AFieldName: string
): Boolean;
begin
  AQuery.Close;
  AQuery.SQL.Text :=
    'SELECT COUNT(*) ' +
    'FROM RDB$INDICES I ' +
    'JOIN RDB$INDEX_SEGMENTS S ' +
    'ON S.RDB$INDEX_NAME = I.RDB$INDEX_NAME ' +
    'WHERE TRIM(I.RDB$INDEX_NAME) = :INDEX_NAME ' +
    'AND TRIM(I.RDB$RELATION_NAME) = :TABLE_NAME ' +
    'AND COALESCE(I.RDB$INDEX_INACTIVE, 0) = 0 ' +
    'AND I.RDB$SEGMENT_COUNT = 1 ' +
    'AND TRIM(S.RDB$FIELD_NAME) = :FIELD_NAME';

  AQuery.ParamByName('INDEX_NAME').AsString := AIndexName;
  AQuery.ParamByName('TABLE_NAME').AsString := CTableName;
  AQuery.ParamByName('FIELD_NAME').AsString := AFieldName;

  try
    AQuery.Open;
    Result := AQuery.Fields[0].AsInteger > 0;
  finally
    AQuery.Close;
  end;
end;

class procedure TMinistryMigration.CreateIndexes(
  AQuery: TIBQuery
);
begin
  { індекс для  KOD }

  if IndexExists(AQuery, CIndexKodName) then
  begin
    if not IndexIsCorrect(
      AQuery, CIndexKodName, 'KOD'
    ) then
      raise Exception.Create(
        'Індекс IDX_MINISTRY_KOD існує, ' +
        'але має не правильну структуру.'
      );
  end
  else
    ExecuteSQL(
      AQuery,
      'CREATE INDEX ' + CIndexKodName +
      ' ON MINISTRY (KOD)'
    );

  { індекс для MINISTRY }

  if IndexExists(AQuery, CIndexNameName) then
  begin
    if not IndexIsCorrect(
      AQuery, CIndexNameName, 'MINISTRY'
    ) then
      raise Exception.Create(
        'Індекс IDX_MINISTRY_NAME існує, ' +
        'але має не правильну структуру.'
      );
  end
  else
    ExecuteSQL(
      AQuery,
      'CREATE INDEX ' + CIndexNameName +
      ' ON MINISTRY (MINISTRY)'
    );
end;

class procedure TMinistryMigration.ExecuteMigration(
  AQuery: TIBQuery;
  ATransaction: TIBTransaction
);
begin
  ATransaction.StartTransaction;

  try
    { 1. перевірка створення таблиці }

    if not TableExists(AQuery) then
      ExecuteSQL(
        AQuery,
        'CREATE TABLE MINISTRY (' +
        'KOD INTEGER NOT NULL, ' +
        'MINISTRY VARCHAR(100) CHARACTER SET NONE ' +
        'COLLATE NONE)'
      );

    { 2. перевірка полів }

    CheckFields(AQuery);

    { 3. індекси }

    CreateIndexes(AQuery);

    { 4. генератор }

    CreateGenerator(AQuery);

    { 5. синхронізація генератора }

    SynchronizeGenerator(AQuery);

    { 6. тригер }

    CreateTrigger(AQuery);

    ATransaction.Commit;
  except
    if ATransaction.Active then
      ATransaction.Rollback;

    raise;
  end;
end;

{ ------------------------------------------------------- }
{ Головна процедура міграції                              }
{ ------------------------------------------------------- }

class procedure TMinistryMigration.Execute(
  const ADatabaseName: string;
  const AUserName: string;
  const APassword: string
);
var
  DB: TIBDatabase;
  Transaction: TIBTransaction;
  Query: TIBQuery;
begin
  if Trim(ADatabaseName) = '' then
    raise Exception.Create(
      'Не вказано шлях до бази даних.'
    );

  if Trim(AUserName) = '' then
    raise Exception.Create(
      'Не вказано ім''я користувача БД.'
    );

  DB := TIBDatabase.Create(nil);
  Transaction := TIBTransaction.Create(nil);
  Query := TIBQuery.Create(nil);

  try
    { Налаштування підключення }

    DB.DatabaseName := ADatabaseName;
    DB.LoginPrompt := False;

    DB.Params.Clear;
    DB.Params.Add('user_name=' + AUserName);
    DB.Params.Add('password=' + APassword);
    DB.Params.Add('lc_ctype=WIN1251');

    { Налаштування транзакції }

    Transaction.DefaultDatabase := DB;

    Transaction.Params.Clear;
    Transaction.Params.Add('read_committed');
    Transaction.Params.Add('rec_version');
    Transaction.Params.Add('wait');

    { Налаштування запиту }

    Query.Database := DB;
    Query.Transaction := Transaction;

    { Підключення }

    DB.Connected := True;

    { Запуск міграції }

    ExecuteMigration(Query, Transaction);

  finally
    Query.Free;
    Transaction.Free;
    DB.Free;
  end;
end;

end.

