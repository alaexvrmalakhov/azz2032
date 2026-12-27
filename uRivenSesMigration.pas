unit uRivenSesMigration;

interface

uses
  SysUtils, Classes, IBQuery, IBDatabase;

type
  TRivenSesMigration = class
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

    class function TriggerIsActive(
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

    class procedure RemoveRecordID(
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
  CTableName = 'RIVEN_SES';

  CGeneratorName = 'GEN_RIVEN_SES_KOD';
  CTriggerName = 'BI_RIVEN_SES_KOD';

  CIndexKodName = 'IDX_RIVEN_SES_KOD';
  CIndexRivenName = 'IDX_RIVEN_SES_RIVEN';

{ ------------------------------------------------------- }
{ Допоміжні методи                                        }
{ ------------------------------------------------------- }

class function TRivenSesMigration.GetIntValue(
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

class procedure TRivenSesMigration.ExecuteSQL(
  AQuery: TIBQuery;
  const ASQL: string
);
begin
  AQuery.Close;
  AQuery.SQL.Text := ASQL;
  AQuery.ExecSQL;
end;

{ ------------------------------------------------------- }
{ Перевірка таблиці                                       }
{ ------------------------------------------------------- }

class function TRivenSesMigration.TableExists(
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
{ Перевірка полів                                         }
{ ------------------------------------------------------- }

class function TRivenSesMigration.FieldExists(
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

class procedure TRivenSesMigration.CheckFields(
  AQuery: TIBQuery
);
begin
  if not FieldExists(AQuery, 'KOD') then
    raise Exception.Create(
      'У таблиці RIVEN_SES відсутнє поле KOD.'
    );

  if not FieldExists(AQuery, 'RIVEN') then
    raise Exception.Create(
      'У таблиці RIVEN_SES відсутнє поле RIVEN.'
    );

  if not FieldExists(AQuery, 'DESCRIPTION') then
    raise Exception.Create(
      'У таблиці RIVEN_SES відсутнє поле DESCRIPTION.'
    );
end;

{ ------------------------------------------------------- }
{ Видалення RECORD_ID                                     }
{ ------------------------------------------------------- }

class procedure TRivenSesMigration.RemoveRecordID(
  AQuery: TIBQuery
);
begin
  if FieldExists(AQuery, 'RECORD_ID') then
    ExecuteSQL(
      AQuery,
      'ALTER TABLE RIVEN_SES DROP RECORD_ID'
    );
end;

{ ------------------------------------------------------- }
{ Перевірка генератора                                    }
{ ------------------------------------------------------- }

class function TRivenSesMigration.GeneratorExists(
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

class procedure TRivenSesMigration.CreateGenerator(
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
{ Синхронізація генератора                                }
{ ------------------------------------------------------- }

class procedure TRivenSesMigration.SynchronizeGenerator(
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
    'SELECT COALESCE(MAX(KOD), 0) FROM RIVEN_SES'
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
{ Перевірка тригера                                       }
{ ------------------------------------------------------- }

class function TRivenSesMigration.TriggerExists(
  AQuery: TIBQuery
): Boolean;
begin
  AQuery.Close;
  AQuery.SQL.Text :=
    'SELECT COUNT(*) ' +
    'FROM RDB$TRIGGERS ' +
    'WHERE TRIM(RDB$TRIGGER_NAME) = :NAME ' +
    'AND TRIM(RDB$RELATION_NAME) = :TABLE_NAME ' +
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

class function TRivenSesMigration.TriggerIsActive(
  AQuery: TIBQuery
): Boolean;
begin
  AQuery.Close;
  AQuery.SQL.Text :=
    'SELECT COUNT(*) ' +
    'FROM RDB$TRIGGERS ' +
    'WHERE TRIM(RDB$TRIGGER_NAME) = :NAME ' +
    'AND TRIM(RDB$RELATION_NAME) = :TABLE_NAME ' +
    'AND COALESCE(RDB$TRIGGER_INACTIVE, 0) = 0';

  AQuery.ParamByName('NAME').AsString := CTriggerName;
  AQuery.ParamByName('TABLE_NAME').AsString := CTableName;

  try
    AQuery.Open;
    Result := AQuery.Fields[0].AsInteger > 0;
  finally
    AQuery.Close;
  end;
end;

class procedure TRivenSesMigration.CreateTrigger(
  AQuery: TIBQuery
);
begin
  if TriggerExists(AQuery) then
  begin
    if not TriggerIsActive(AQuery) then
      raise Exception.Create(
        'Тригер BI_RIVEN_SES_KOD існує, ' +
        'але не активний.'
      );

    Exit;
  end;

  ExecuteSQL(
    AQuery,
    'CREATE TRIGGER ' + CTriggerName +
    ' FOR RIVEN_SES ' +
    'ACTIVE BEFORE INSERT POSITION 0 ' +
    'AS ' +
    'BEGIN ' +
    '  IF (NEW.KOD IS NULL OR NEW.KOD = 0) THEN ' +
    '    NEW.KOD = GEN_ID(' + CGeneratorName + ', 1); ' +
    'END'
  );
end;

{ ------------------------------------------------------- }
{ Перевірка індексів                                      }
{ ------------------------------------------------------- }

class function TRivenSesMigration.IndexExists(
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

class function TRivenSesMigration.IndexIsCorrect(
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

class procedure TRivenSesMigration.CreateIndexes(
  AQuery: TIBQuery
);
begin
  { Індекс KOD }

  if IndexExists(AQuery, CIndexKodName) then
  begin
    if not IndexIsCorrect(
      AQuery, CIndexKodName, 'KOD'
    ) then
      raise Exception.Create(
        'Індекс IDX_RIVEN_SES_KOD існує, ' +
        'але має неправильну структуру.'
      );
  end
  else
    ExecuteSQL(
      AQuery,
      'CREATE INDEX ' + CIndexKodName +
      ' ON RIVEN_SES (KOD)'
    );

  { Індекс RIVEN }

  if IndexExists(AQuery, CIndexRivenName) then
  begin
    if not IndexIsCorrect(
      AQuery, CIndexRivenName, 'RIVEN'
    ) then
      raise Exception.Create(
        'Індекс IDX_RIVEN_SES_RIVEN існує, ' +
        'але має неправильну структуру.'
      );
  end
  else
    ExecuteSQL(
      AQuery,
      'CREATE INDEX ' + CIndexRivenName +
      ' ON RIVEN_SES (RIVEN)'
    );
end;

{ ------------------------------------------------------- }
{ Виконання міграції                                      }
{ ------------------------------------------------------- }

class procedure TRivenSesMigration.ExecuteMigration(
  AQuery: TIBQuery;
  ATransaction: TIBTransaction
);
begin
  ATransaction.StartTransaction;

  try
    { 1. Перевірка та створення таблиці }

    if not TableExists(AQuery) then
      ExecuteSQL(
        AQuery,
        'CREATE TABLE RIVEN_SES (' +
        'KOD INTEGER, ' +
        'RIVEN VARCHAR(50) CHARACTER SET NONE COLLATE NONE, ' +
        'DESCRIPTION VARCHAR(200) CHARACTER SET NONE COLLATE NONE)'
      );

    { 2. Видалення застарілого поля }

    RemoveRecordID(AQuery);

    { 3. Перевірка обов''язкових полів }

    CheckFields(AQuery);

    { 4. Створення індексів }

    CreateIndexes(AQuery);

    { 5. Створення генератора }

    CreateGenerator(AQuery);

    { 6. Синхронізація генератора }

    SynchronizeGenerator(AQuery);

    { 7. Створення тригера }

    CreateTrigger(AQuery);

    ATransaction.Commit;
  except
    if ATransaction.Active then
      ATransaction.Rollback;

    raise;
  end;
end;

{ ------------------------------------------------------- }
{ Публічний метод                                         }
{ ------------------------------------------------------- }

class procedure TRivenSesMigration.Execute(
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
    DB.DatabaseName := ADatabaseName;
    DB.LoginPrompt := False;

    DB.Params.Clear;
    DB.Params.Add('user_name=' + AUserName);
    DB.Params.Add('password=' + APassword);

    Transaction.DefaultDatabase := DB;

    Transaction.Params.Clear;
    Transaction.Params.Add('read_committed');
    Transaction.Params.Add('rec_version');
    Transaction.Params.Add('wait');

    Query.Database := DB;
    Query.Transaction := Transaction;

    DB.Connected := True;

    ExecuteMigration(Query, Transaction);

  finally
    Query.Free;
    Transaction.Free;
    DB.Free;
  end;
end;

end.
