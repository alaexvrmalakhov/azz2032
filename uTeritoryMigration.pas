unit uTeritoryMigration;

interface

uses
  SysUtils, Classes, IBQuery, IBDatabase;

type
  TTeritoryMigration = class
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
  CTableName = 'TERITORY';

  CGeneratorName = 'GEN_TERITORY_KOD';
  CTriggerName = 'BI_TERITORY_KOD';

  CIndexKodName = 'IDX_TERITORY_KOD';
  CIndexMinistryName = 'IDX_TERITORY_MINISTRY';
  CIndexTeritoryName = 'IDX_TERITORY_NAME';

{ ------------------------------------------------------- }
{ Допоміжні методи                                        }
{ ------------------------------------------------------- }

class function TTeritoryMigration.GetIntValue(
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

class procedure TTeritoryMigration.ExecuteSQL(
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

class function TTeritoryMigration.TableExists(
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

class function TTeritoryMigration.FieldExists(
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

class procedure TTeritoryMigration.CheckFields(
  AQuery: TIBQuery
);
begin
  if not FieldExists(AQuery, 'KOD') then
    raise Exception.Create(
      'У таблиці TERITORY відсутнє поле KOD.'
    );

  if not FieldExists(AQuery, 'MINISTRY') then
    raise Exception.Create(
      'У таблиці TERITORY відсутнє поле MINISTRY.'
    );

  if not FieldExists(AQuery, 'TERITORY') then
    raise Exception.Create(
      'У таблиці TERITORY відсутнє поле TERITORY.'
    );
end;

{ ------------------------------------------------------- }
{ Перевірка генератора                                    }
{ ------------------------------------------------------- }

class function TTeritoryMigration.GeneratorExists(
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

class procedure TTeritoryMigration.CreateGenerator(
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

class procedure TTeritoryMigration.SynchronizeGenerator(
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
    'SELECT COALESCE(MAX(KOD), 0) FROM TERITORY'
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

class function TTeritoryMigration.TriggerExists(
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

class function TTeritoryMigration.TriggerIsActive(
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

class procedure TTeritoryMigration.CreateTrigger(
  AQuery: TIBQuery
);
begin
  if TriggerExists(AQuery) then
  begin
    if not TriggerIsActive(AQuery) then
      raise Exception.Create(
        'Тригер BI_TERITORY_KOD існує, ' +
        'але не активний.'
      );

    Exit;
  end;

  ExecuteSQL(
    AQuery,
    'CREATE TRIGGER ' + CTriggerName +
    ' FOR TERITORY ' +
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

class function TTeritoryMigration.IndexExists(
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

class function TTeritoryMigration.IndexIsCorrect(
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

class procedure TTeritoryMigration.CreateIndexes(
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
        'Індекс IDX_TERITORY_KOD існує, ' +
        'але має неправильну структуру.'
      );
  end
  else
    ExecuteSQL(
      AQuery,
      'CREATE INDEX ' + CIndexKodName +
      ' ON TERITORY (KOD)'
    );

  { Індекс MINISTRY }

  if IndexExists(AQuery, CIndexMinistryName) then
  begin
    if not IndexIsCorrect(
      AQuery, CIndexMinistryName, 'MINISTRY'
    ) then
      raise Exception.Create(
        'Індекс IDX_TERITORY_MINISTRY існує, ' +
        'але має неправильну структуру.'
      );
  end
  else
    ExecuteSQL(
      AQuery,
      'CREATE INDEX ' + CIndexMinistryName +
      ' ON TERITORY (MINISTRY)'
    );

  { Індекс TERITORY }

  if IndexExists(AQuery, CIndexTeritoryName) then
  begin
    if not IndexIsCorrect(
      AQuery, CIndexTeritoryName, 'TERITORY'
    ) then
      raise Exception.Create(
        'Індекс IDX_TERITORY_NAME існує, ' +
        'але має неправильну структуру.'
      );
  end
  else
    ExecuteSQL(
      AQuery,
      'CREATE INDEX ' + CIndexTeritoryName +
      ' ON TERITORY (TERITORY)'
    );
end;

{ ------------------------------------------------------- }
{ Виконання міграції                                      }
{ ------------------------------------------------------- }

class procedure TTeritoryMigration.ExecuteMigration(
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
        'CREATE TABLE TERITORY (' +
        'KOD INTEGER NOT NULL, ' +
        'MINISTRY INTEGER, ' +
        'TERITORY VARCHAR(100) CHARACTER SET NONE COLLATE NONE)'
      );

    { 2. Перевірка полів }

    CheckFields(AQuery);

    { 3. Створення індексів }

    CreateIndexes(AQuery);

    { 4. Створення генератора }

    CreateGenerator(AQuery);

    { 5. Синхронізація генератора }

    SynchronizeGenerator(AQuery);

    { 6. Створення тригера }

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

class procedure TTeritoryMigration.Execute(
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
